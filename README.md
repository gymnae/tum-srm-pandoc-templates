# TUM SRM Pandoc / Zettlr templates

Unofficial LaTeX templates, a Pandoc Lua filter and a citation style for writing the
**Master's thesis proposal** and the **Master's thesis** of the M.Sc. *Sustainable Resource
Management* (SRM) at the Technical University of Munich in Markdown, e.g. with
[Zettlr](https://www.zettlr.com/) and Zotero.

> **Disclaimer.** This is a student project. It is **not affiliated with or endorsed by TUM**.
> The layout follows the SRM guidelines for the proposal and the title-page templates as
> published in April 2026 (Arial 12 pt, line spacing 1.3–1.5, 2.5 cm margins, table titles
> above and figure captions below, title page, declaration and AI table). Guidelines change:
> **always check the current versions** from your study programme and your chair, and agree
> on the citation style with your supervisor. No TUM logo and no official TUM documents are
> included; add the logo yourself if your chair wants it (see `logo:` below).

## What you get

| Path | Purpose |
|---|---|
| `templates/tum-srm-proposal.tex` | Proposal / outline: title page, chapters 1–7, working plan (Gantt), search-strategy grid, declaration + AI-tools table |
| `templates/tum-srm-thesis.tex` | Thesis: title page (template 1 or 2), front matter, abstracts, lists of figures/tables/abbreviations, declaration |
| `filters/tum-srm.lua` | Table column widths, multilevel lists (1., 1.1, 1.1.1), removal of typed heading numbers, boxes for questions to the supervisor / comments / to-dos, appendix with all library sources |
| `csl/tum-srm-author-year.csl` | Author-year citation style (APA-like) |
| `profiles/zettlr/*.yaml` | Export profiles for Zettlr |
| `examples/` | A proposal, a thesis and a feature demo with neutral content |
| `tests/run-tests.sh` | Builds all examples and checks the output |
| `docs/*.pdf` | The examples rendered, to see the result without installing anything |

## Requirements

- **Pandoc ≥ 2.19.1** (tested with 3.1.3; output of newer versions is simulated in the tests).
  Zettlr ships its own Pandoc.
- **XeLaTeX** (TeX Live or MiKTeX) with these packages: `fontspec`, `geometry`, `setspace`,
  `titlesec`, `needspace`, `emptypage`, `fancyhdr`, `longtable`, `booktabs`, `array`,
  `xcolor` (with `table`), `caption`, `enumitem`, `tcolorbox`, `pgfgantt`, `hyperref`,
  `xurl`, `footnotehyper`, `babel` (+ `babel-german` for German documents), `graphicx`.
- **A sans-serif font.** The templates try *Liberation Sans* (metric-compatible with Arial),
  then *Arial*, then *TeX Gyre Heros*. Set `mainfont:` to force one.
- `pdftotext` (poppler) is needed only for the tests.

### Installing

**Fedora**

```sh
sudo dnf install pandoc texlive-xetex texlive-collection-latexrecommended \
  texlive-tcolorbox texlive-pgfgantt texlive-needspace texlive-emptypage texlive-xurl \
  texlive-footnotehyper texlive-titlesec texlive-enumitem texlive-babel-german \
  liberation-sans-fonts poppler-utils
```

**Ubuntu / Debian**

```sh
sudo apt install pandoc texlive-xetex texlive-latex-extra texlive-pictures \
  texlive-lang-german fonts-liberation poppler-utils
```

**macOS:** MacTeX (or BasicTeX + `tlmgr install …` for the packages above) and
`brew install pandoc poppler`. Arial is preinstalled.
**Windows:** MiKTeX installs missing packages on first use (allow it in the MiKTeX console);
Arial is preinstalled. Use absolute paths with forward slashes in the Zettlr profiles.

## Setup with Zettlr

1. Put this repository at `~/Zettlr/tum-srm-pandoc-templates`
   (`git clone https://github.com/<github-user>/tum-srm-pandoc-templates ~/Zettlr/tum-srm-pandoc-templates`).
   Another location works too: then change the paths in the profiles.
2. Zettlr → *Assets Manager* → *Export* → **+**: create one profile per file in
   `profiles/zettlr/` and paste its content.
3. Zettlr → *Settings* → *Citations*: select your Better BibTeX export
   (CSL JSON or BibTeX, with "keep updated"). You do **not** need `bibliography:` in your
   document. Cite with the Better BibTeX keys, e.g. `[@hardinTragedyCommons1968, p. 1244]`.
4. Copy `examples/proposal/proposal.md` (or the thesis example) into your Zettlr workspace,
   fill in the front matter and export with the matching profile.

## Usage without Zettlr

```sh
make            # builds the three example PDFs
make test       # runs the test suite
```

or directly:

```sh
pandoc proposal.md --template templates/tum-srm-proposal.tex \
  --lua-filter filters/tum-srm.lua --citeproc --csl csl/tum-srm-author-year.csl \
  --bibliography my-library.bib --number-sections --pdf-engine=xelatex -o proposal.pdf
```

For the thesis add `--top-level-division=chapter` and use `tum-srm-thesis.tex`.

## Writing

Open `examples/features/features.md` next to its PDF: it shows every feature.

**Headings.** Write `# Problem Statement`; the number comes automatically. Numbers you type
yourself (`# 1. Problem Statement`) are removed so that they do not appear twice
(`keep-manual-numbers: true` switches this off).

**Multilevel lists.** Indent a numbered list item by four spaces (or one tab with
Zettlr's default settings) to get 1.1, 1.1.1:

```markdown
1. Scope
    1. Region
        1. Sub-region
2. Data
```

A list that starts with `3.` keeps its start number. `keep-list-numbering: true` restores
the standard LaTeX look (1., a., i.).

**Tables.** Pipe tables get column widths from their content, a 10 pt font and alternating
row shading. The title goes above (`Table: …` line), the source below with `\source{…}`.
Switch the automatic widths off with `table-autowidth: false`, the shading with
`plain-tables: true`.

**Figures.** `![Caption](figure.png){width=80%}` – the caption goes below, as required.

**Questions, comments and to-dos for the supervisor**

```markdown
::: {.question to="Prof. Example"}
Is the study area too large?
:::

::: comment
Still need to check the 2025 data release.
:::

::: todo
Add the hydrogeological map.
:::

Inline: [which rate is standard?]{.question}  [unclear]{.comment}  [cite]{.todo}
```

Questions are numbered; with `question-list: true` they are repeated at the end (or where you
put `::: {#questions} :::`). For the version you submit, set `draft-notes: false` and all boxes
disappear.

**Working plan (proposal).** A Gantt chart in a `workplan` environment (pgfgantt), with
`\msinline{…}` for milestones in the text; see the proposal example.

**References.** `::: {#refs} :::` places the list of cited works. To append *every* entry of
your library (e.g. "literature collected so far" for a meeting), add

```markdown
# All Sources of the Library {.unnumbered}
::: {#refs-all}
:::
```

### Front-matter variables

Proposal: `doctype`, `title`, `subtitle`, `supervisor` (list), `institute`, `school`,
`university`, `program`, `author`, `email`, `matriculation`, `date`, `place`, `version`,
`purpose`, label overrides `presented-label`, `author-label`, `date-label`.

Thesis: `title`, `subtitle`, `author`, `matriculation`, `address`, `phone`, `email`,
`supervisor`, `advisor`, `institute`, `school`, `university`, `program-short`, `date`,
`place`, `titlepage-style2` (title-page template 2), `twoside`, `logo` (path to an image),
`abstract`, `abstract-de`, `keywords`, `acknowledgements`, `acknowledgements-title`,
`abbreviations` (list of `short`/`long`), `lof`, `lot`, `declaration-front`.

Both: `fontsize` (11pt or 12pt), `linestretch`, `margin-left`, `margin-right`, `mainfont`,
`monofont`, `lang` (`en-GB`, `de-DE`), `declaration`, `declaration-text`, `ai-tools`
(list of `tool`/`purpose`/`parts`/`remarks`), `ai-statement`, `secnumdepth`,
`header-includes`. Filter options: `draft-notes`, `question-list`, `table-autowidth`,
`keep-manual-numbers`, `keep-list-numbering`.

Check the declaration text against the current wording required by your examination board.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| Citations appear as `(key?)` | The key in the text is not in the library Zettlr passes. Use the exact Better BibTeX key (Zettlr autocompletes after `@`), or set `bibliography:` in the profile. |
| Citations appear as raw `[@key]` | `citeproc: true` is missing in the profile. |
| `Pandoc exited with code 43` | A LaTeX error; the lines before the code say which package or command. Missing packages: install them (see above). |
| `mktextfm Arial` messages | Harmless font lookup; install Liberation Sans to avoid them. |
| Reference list empty | No citation in the text, or no library passed. Use `#refs-all` to list everything. |
| Boxes still in the final PDF | Set `draft-notes: false`. |

## Contributing

Issues and pull requests are welcome. Run `make test` before submitting. The block between
`SHARED BLOCK` markers must stay identical in both templates (the tests check this).

## License

Code (templates, filter, scripts, examples) under the MIT License, the CSL style under
CC BY-SA 3.0 – see [LICENSE](LICENSE). The templates were developed with the help of an AI
assistant (Claude) and tested by the authors.
