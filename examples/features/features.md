---
doctype: "Feature Overview"
purpose: "What the templates and the filter do, with the Markdown that produces it"
title: "TUM SRM Pandoc Templates"
subtitle: "Feature demonstration"
supervisor: ["Prof. Dr. Firstname Lastname"]
institute: "Chair of …"
author: "Firstname Lastname"
date: "DD.MM.YYYY"
date-label: "Status"
lang: en-GB
bibliography: ../references.bib
link-citations: true
draft-notes: true
question-list: true
---

# 1. Headings

Typed numbers such as in the heading above ("# 1. Headings") are removed by the filter, so the
automatic numbering does not double them. Unnumbered headings: `# Title {-}`.

## 1.1 Multilevel numbered lists

Write nested "1." lists (indent with Tab); the PDF numbers them by level:

1. Introduction
    1. Background
    2. Problem statement
        1. Scope
        2. Limitations
2. Methods
    1. Data
    2. Analysis

A list may also start at another number:

3. third item
4. fourth item

# Tables and Figures

Column widths follow the content, so long words never run into the next column, and cells break
after en dashes and slashes (1951–2024, EUR/m³). Rows are shaded alternately (switch off with
`plain-tables: true`); table text is 10 pt, the minimum of the guidelines.

| Variable | Unit | Spatial resolution | Years | Source | Status |
|---|---|---|---|---|---|
| Precipitation, temperature, potential evapotranspiration | mm, °C | 1 km grid | 1951–2024 | National weather service, gridded climate data | Public |
| Groundwater levels | m a.s.l. | monitoring wells | 1990–2026 | Environment agency, hydrological service | Public |
| Abstraction volumes of large users | m³/yr | well field | 2010–2026 | Water authorities; utilities | Request |
| Costs of measures | EUR/ha, EUR/m³ | measure | – | Literature | Literature |

Table: Example of a data-feasibility table (title above the table)

\source{Own compilation.}

![Example figure (caption below the figure)](example-figure.png){width=70%}

\source{Own illustration with example data.}

# Draft Notes

::: question
A question to the supervisor. Questions are numbered and, with `question-list: true`, repeated
at the end as an agenda.
:::

::: {.question to="the co-supervisor"}
A question addressed to a specific reader.
:::

::: comment
A comment for readers of the draft.
:::

::: todo
A to-do for yourself.
:::

Inline notes also work: the discount rate [which rate is standard at the chair?]{.question} and
[check the source]{.todo}. With `draft-notes: false`, all notes disappear.

# Citations

Parenthetical [@hardin1968; @ostrom1990], narrative: @gisser1980 show that …, with page:
[@ostrom1990, p. 90].

# References

Only cited sources appear here:

::: {#refs}
:::

::: {#questions}
:::

\newpage

# Appendix: All Sources of the Library {-}

Every entry of the bibliography, cited or not (here also the EEA report and the Pandoc manual):

::: {#refs-all}
:::
