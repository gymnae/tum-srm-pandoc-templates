--[[
tum-srm.lua – Pandoc Lua filter for the TUM SRM templates (Zettlr / pandoc CLI)
https://github.com/<github-user>/tum-srm-pandoc-templates · SPDX-License-Identifier: MIT
Requires Pandoc 2.19.1 or newer (tested with 3.1.3; newer LaTeX output simulated in tests).

1. Table column widths from content
   Pandoc normally takes column widths from the dashes in the |---|---| line. That easily
   makes a column narrower than its longest word, which then runs into the next column.
   This filter sizes every column so that its longest word fits and shares the remaining
   width according to how much text each column holds. Short tables stay at natural width.
   Disable for a document with   table-autowidth: false   in the YAML front matter.

2. Manual heading numbers
   The templates number headings automatically. Typed numbers such as "## 1.2 Hypotheses"
   or "# 4. Outline" would give "1.2 1.2 Hypotheses". The filter removes them.
   Disable with   keep-manual-numbers: true .

3. Line breaks in table cells after en dashes and slashes (1951–2024, EUR/m³), LaTeX only.

4. Multilevel list numbering (LaTeX only)
   Nested "1." lists are printed as 1. / 1.1 / 1.1.1 by the template. Pandoc would otherwise
   fix each level to "1." itself, so the filter hands numbering over to the template.
   Disable with   keep-list-numbering: true .

5. Draft notes (questions to the supervisor, comments, to-dos)
     ::: question                      ::: {.question to="Prof. Example"}
     Should we ...?                    ...
     :::                               :::
   Also  ::: comment  and  ::: todo ; inline:  [short question]{.question} , [..]{.todo} .
   Questions are numbered (Q1, Q2 ...). With  question-list: true  they are repeated at the
   end of the document as an agenda, or where a  ::: {#questions} :::  block is placed.
   For the final version set  draft-notes: false : all notes disappear (all output formats).

6. Complete literature list (e.g. as appendix), independent of the cited references
     ::: {#refs-all}
     :::
   lists every entry of the bibliography passed to Pandoc (cited or not), in the same style.
   The normal reference list (::: {#refs}) keeps only the cited sources.
]]

local stringify = pandoc.utils.stringify

local LINE_CHARS = 76      -- approx. characters per text line in table font (\small, 16 cm)
local autowidth = true
local strip_numbers = true
local multilevel_lists = true
local draft_notes = true
local question_list = false
local questions = pandoc.List()

local NOTE = {
  question = { color = 'draftq', label = 'Question', default_to = 'the supervisor', short = 'Q' },
  comment  = { color = 'draftc', label = 'Comment',  default_to = nil,              short = 'Comment' },
  todo     = { color = 'draftt', label = 'To do',    default_to = nil,              short = 'To do' },
}

local function tex_escape(t)
  return (t:gsub('\\', '\\textbackslash{}'):gsub('([%%&#_{}%$])', '\\%1'))
end

local function note_kind(el)
  for _, c in ipairs(el.classes) do if NOTE[c] then return c end end
  return nil
end

local function is_latex() return FORMAT:match('latex') or FORMAT:match('pdf') or FORMAT:match('beamer') end

-- ---------- 1. column widths -------------------------------------------------------
local function cells_of(tbl)
  local rows = {}
  for _, r in ipairs(tbl.head.rows) do rows[#rows + 1] = r end
  for _, b in ipairs(tbl.bodies) do
    for _, r in ipairs(b.head) do rows[#rows + 1] = r end
    for _, r in ipairs(b.body) do rows[#rows + 1] = r end
  end
  for _, r in ipairs(tbl.foot.rows) do rows[#rows + 1] = r end
  return rows
end

local function size_table(tbl)
  local n = #tbl.colspecs
  if n < 2 then return nil end
  local maxword, maxlen, total, count = {}, {}, {}, {}
  for i = 1, n do maxword[i], maxlen[i], total[i], count[i] = 3, 0, 0, 0 end
  for _, row in ipairs(cells_of(tbl)) do
    local col = 1
    for _, cell in ipairs(row.cells) do
      local span = cell.col_span or 1
      if span == 1 and col <= n then
        local txt = stringify(cell.contents)
        local len = utf8.len(txt) or #txt
        maxlen[col] = math.max(maxlen[col], len)
        total[col] = total[col] + len
        count[col] = count[col] + 1
        -- words; en dashes and slashes become break points (see 3.)
        for w in txt:gsub('–', ' '):gsub('/', ' '):gmatch('%S+') do
          maxword[col] = math.max(maxword[col], (utf8.len(w) or #w) + 2)
        end
      end
      col = col + span
    end
  end
  local natural = 0
  for i = 1, n do natural = natural + maxlen[i] + 2 end
  local widths = {}
  if natural <= LINE_CHARS then
    -- everything fits on one line per cell: natural column widths
    for i = 1, n do widths[i] = nil end
  else
    local minsum, avgsum = 0, 0
    local avg = {}
    for i = 1, n do
      minsum = minsum + maxword[i] + 1
      avg[i] = (count[i] > 0) and math.max(total[i] / count[i], 1) or 1
      avgsum = avgsum + avg[i]
    end
    local extra = math.max(LINE_CHARS - minsum, 0)
    local sum = 0
    for i = 1, n do
      widths[i] = (maxword[i] + 1) + extra * avg[i] / avgsum
      sum = sum + widths[i]
    end
    for i = 1, n do widths[i] = widths[i] / sum end
  end
  for i = 1, n do
    local align = tbl.colspecs[i][1]
    tbl.colspecs[i] = { align, widths[i] }
  end
  return tbl
end

-- ---------- 3. break points in table cells -------------------------------------------
local function breakable(el)
  if not is_latex() then return nil end
  return el:walk {
    Str = function(s)
      if not (s.text:find('–', 1, true) or s.text:find('/', 1, true)) then return nil end
      if s.text:match('^https?:') then return nil end
      local out = pandoc.List()
      local rest = s.text
      while true do
        -- earliest en dash or slash (plain search, so the multi-byte dash stays intact)
        local a1, b1 = rest:find('–', 1, true)
        local a2, b2 = rest:find('/', 1, true)
        local b
        if a1 and (not a2 or a1 < a2) then b = b1 elseif a2 then b = b2 end
        if not b or b == #rest then out:insert(pandoc.Str(rest)); break end
        out:insert(pandoc.Str(rest:sub(1, b)))
        out:insert(pandoc.RawInline('latex', '\\allowbreak{}'))
        rest = rest:sub(b + 1)
      end
      return out
    end
  }
end

-- ---------- 2. manual heading numbers --------------------------------------------------
local function strip_number(h)
  local c = h.content
  local changed = false
  -- e.g. "1." "1.2" "1.2.3" "4)" followed by a space; repeated for "2. 1. Focus"
  while #c >= 2 and c[1].t == 'Str' and c[1].text:match('^%d+[%.%d]*[%.%)]?$') and c[2].t == 'Space' do
    c:remove(1); c:remove(1); changed = true
  end
  if changed then h.content = c; return h end
  return nil
end

local function all_references(doc)
  local found = false
  doc.blocks:walk({ Div = function(d) if d.identifier == 'refs-all' then found = true end end })
  if not found then return nil end
  if not (pandoc.utils and pandoc.utils.citeproc) then
    io.stderr:write('tum-srm.lua: refs-all needs Pandoc 2.19.1 or newer\n'); return nil
  end
  local meta = {}
  for k, v in pairs(doc.meta) do meta[k] = v end
  meta.nocite = pandoc.MetaInlines({ pandoc.Cite({ pandoc.Str('@*') },
    { pandoc.Citation('*', 'NormalCitation') }) })
  meta['suppress-bibliography'] = nil
  local tmp = pandoc.utils.citeproc(pandoc.Pandoc({ pandoc.Div({}, pandoc.Attr('refs')) }, pandoc.Meta(meta)))
  local list = nil
  tmp.blocks:walk({ Div = function(d) if d.identifier == 'refs' then list = d end end })
  if not list then return nil end
  -- unique anchors, so links of the cited references still point to chapter "References"
  list = list:walk({ Div = function(d)
    if d.identifier:match('^ref%-') then d.identifier = 'all-' .. d.identifier end
    return d end })
  list.identifier = 'refs-all-list'
  doc.blocks = doc.blocks:walk({ Div = function(d)
    if d.identifier == 'refs-all' then return list end end })
  return doc
end

local function question_agenda(doc)
  if not (draft_notes and question_list) or #questions == 0 then return nil end
  local items = pandoc.List()
  for i, q in ipairs(questions) do
    local blocks = pandoc.List()
    for j, b in ipairs(q.content) do
      if j == 1 and (b.t == 'Para' or b.t == 'Plain') then
        local inl = pandoc.List({ pandoc.Strong({ pandoc.Str('Q' .. i), pandoc.Space(),
          pandoc.Str('(to ' .. (q.to or 'the supervisor') .. '):') }), pandoc.Space() })
        inl:extend(b.content)
        blocks:insert(pandoc.Para(inl))
      else
        blocks:insert(b)
      end
    end
    items:insert(blocks)
  end
  local section = pandoc.List({
    pandoc.Header(1, { pandoc.Str('Open'), pandoc.Space(), pandoc.Str('Questions'), pandoc.Space(),
      pandoc.Str('for'), pandoc.Space(), pandoc.Str('Discussion') }, pandoc.Attr('', { 'unnumbered' })),
    pandoc.BulletList(items) })
  local placed = false
  doc.blocks = doc.blocks:walk({ Div = function(d)
    if d.identifier == 'questions' then placed = true; return section end end })
  if not placed then
    if is_latex() then doc.blocks:insert(pandoc.RawBlock('latex', '\\clearpage')) end
    doc.blocks:extend(section)
  end
  return doc
end

return {
  {
    Meta = function(m)
      if m['table-autowidth'] ~= nil and stringify(m['table-autowidth']) == 'false' then autowidth = false end
      if m['keep-manual-numbers'] ~= nil and stringify(m['keep-manual-numbers']) == 'true' then strip_numbers = false end
      if m['keep-list-numbering'] ~= nil and stringify(m['keep-list-numbering']) == 'true' then multilevel_lists = false end
      if m['draft-notes'] ~= nil and stringify(m['draft-notes']) == 'false' then draft_notes = false end
      if m['question-list'] ~= nil and stringify(m['question-list']) == 'true' then question_list = true end
    end
  },
  {
    Header = function(h) if strip_numbers then return strip_number(h) end end,
    Div = function(d)
      local kind = note_kind(d)
      if not kind then return nil end
      if not draft_notes then return {} end
      local n = NOTE[kind]
      local to = d.attributes['to'] or n.default_to
      local title = n.label
      if kind == 'question' then
        questions:insert({ to = to, content = d.content })
        title = title .. ' ' .. #questions
      end
      if to then title = title .. ' to ' .. to end
      if not is_latex() then return nil end
      local out = pandoc.List({ pandoc.RawBlock('latex',
        '\\begin{draftbox}{' .. n.color .. '}{' .. tex_escape(title) .. '}') })
      out:extend(d.content)
      out:insert(pandoc.RawBlock('latex', '\\end{draftbox}'))
      return out
    end,
    Span = function(sp)
      local kind = note_kind(sp)
      if not kind then return nil end
      if not draft_notes then return {} end
      if not is_latex() then return nil end
      local n = NOTE[kind]
      local out = pandoc.List({ pandoc.RawInline('latex', '\\draftinline{' .. n.color .. '}{' .. n.short .. ': ') })
      out:extend(sp.content)
      out:insert(pandoc.RawInline('latex', '}'))
      return out
    end,
    OrderedList = function(ol)
      if multilevel_lists and is_latex() and ol.style == 'Decimal' then
        ol.style = 'DefaultStyle'
        ol.delimiter = 'DefaultDelim'
        return ol
      end
    end,
    Table = function(t)
      if autowidth then t = size_table(t) or t end
      return breakable(t) or t
    end
  },
  { Pandoc = question_agenda },
  { Pandoc = all_references }
}
