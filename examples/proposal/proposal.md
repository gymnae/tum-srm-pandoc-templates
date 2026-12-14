---
# ---- Title page (layout as in the annex of the SRM proposal guidelines) ----------------
doctype: "Master's Thesis Proposal"
title: "Title of Your Master's Thesis"
subtitle: "Optional Subtitle"
supervisor:
  - "Prof. Dr. Firstname Lastname"       # add more entries for further supervisors
institute: "Chair of …"
author: "Firstname Lastname"
email: "firstname.lastname@tum.de"
# matriculation: "01234567"              # optional
school: "TUM School of Life Sciences"     # check the current name with your chair
date: "DD.MM.YYYY"                        # update for every new version of the proposal
place: "Freising"                         # shown under the signature line
version: "Working draft for discussion"   # optional status line; remove for submission
# ---- Layout (defaults follow the guidelines; change only if needed) ----------------------
fontsize: 11pt                            # 11 pt is the minimum; default 12pt
# linestretch: 1.3                        # 1.3–1.5
lang: en-GB
# ---- Citations ---------------------------------------------------------------------------
bibliography: ../references.bib           # in Zettlr: delete this line, the Zotero library is used
link-citations: true
# ---- Draft notes ---------------------------------------------------------------------------
draft-notes: true                         # false: all question/comment/to-do boxes disappear
question-list: true                       # repeat all questions at the end as an agenda
# ---- Declaration and AI table (last page) ---------------------------------------------------
declaration: true
ai-tools:                                 # delete the list if no AI-based tools were used
  - tool: "Tool name (provider), version"
    purpose: "e.g. language editing of chapter 1"
    parts: "Chapter 1"
    remarks: "Output checked and revised by the author"
---

<!--
  Page budget of the guidelines: title page + 4 pages for chapters 1–7 (together "5 pages"),
  page 6 = search strategy grid, then the declaration. Rough split: ch. 1 ≈ 1/2 p, ch. 2 ≈ 1 p,
  ch. 3 ≈ 1/4 p, ch. 4 ≈ 1 p, ch. 5 ≈ 1/2 p, ch. 6 ≈ 1/4 p, ch. 7 ≈ 1/2 p.
  HTML comments like this one do not appear in the PDF.
-->

# Problem Statement and Motivation

Start broad and narrow down to your topic. Motivate the work with external drivers from science,
practice or policy, not with personal reasons, and support every statement with a source. Shared
resources tend to be overused when access is open [@hardin1968], although communities can develop
institutions that prevent this [@ostrom1990]. Water stress is a growing issue in Europe [@eea2021].

# State of Knowledge and Research Gap

Describe the *results* of existing studies, not only that they exist. For example, @gisser1980
show that the welfare gains of optimal groundwater management over competitive pumping can be
small when the aquifer is large.

**Research gap:** End this chapter with the knowledge that is missing and that your thesis provides.

# Goal and Objectives

State the goal of the thesis and derive the research questions (RQ) from the research gap.

1. **RQ 1:** …
2. **RQ 2:** …
3. **RQ 3:** …

# Procedure and Methods

Describe each working step (WS) in its own sub-chapter, with the same names as in the working plan,
and explain which research question it answers.

## WS 1: Literature review

Databases, search terms, period and inclusion criteria (see the search strategy grid on page 6).

## WS 2: Data collection

::: question
Typical place for an open point: which data source should be used for …?
:::

## WS 3: Analysis

## WS 4: Writing

# Working Plan

The thesis is planned for six months, from DD.MM.YYYY to DD.MM.YYYY (Table 1).

```{=latex}
\noindent\begin{minipage}{\linewidth}
\captionof{table}{Working plan including working steps (WS) and milestones (MS)}
\begin{workplan}{24}
  \gantttitle{Month 1}{4} \gantttitle{Month 2}{4} \gantttitle{Month 3}{4}
  \gantttitle{Month 4}{4} \gantttitle{Month 5}{4} \gantttitle{Month 6}{4} \\
  \ganttbar{WS 1: Literature review}{1}{6} \msinline{1}{6} \\
  \ganttbar{WS 2: Data collection}{3}{10} \msinline{2}{10} \\
  \ganttbar{WS 3: Analysis}{9}{18} \msinline{3}{18} \\
  \ganttbar{WS 4: Writing}{8}{24} \msinline{4}{21} \msinline{5}{24}
\end{workplan}
{\footnotesize MS 1 literature matrix; MS 2 data complete; MS 3 results; MS 4 full draft to the
supervisor; MS 5 submission.\par}
\end{minipage}
```

# Financial Plan and Cooperation

| Cost item | Estimated cost | Financed by |
|:----------|---------------:|:------------|
| Travel to the study area | … EUR | … |
| Data | … EUR | … |
| Software | 0 EUR | open source |

Cooperation partners outside the chair, if any.

# References

::: {#refs}
:::

\newpage

# Search Strategy Grid {-}

| Concept | Search terms (EN / DE) | Sources | Limits | Hits / used |
|:--------|:-----------------------|:--------|:-------|:------------|
| Concept 1 | "term A" OR "term B" | Web of Science, Scopus | 2000–2026; EN, DE | … / … |
| Concept 2 | "term C" AND "term D" | Google Scholar | 2010–2026 | … / … |

<!-- Optional appendix with every source of your library, cited or not (working drafts only):

\newpage

# Appendix: Literature Collected So Far {-}

::: {#refs-all}
:::
-->
