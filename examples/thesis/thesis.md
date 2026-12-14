---
# ---- Title page ----------------------------------------------------------------------------
title: "Title of Your Master's Thesis"
subtitle: "Optional Subtitle"
author: "Firstname Lastname"
matriculation: "01234567"                 # Template 1: student registration number
supervisor:
  - "Prof. Dr. Firstname Lastname"
  - "Dr. Firstname Lastname"
institute: "Chair of …"
date: "Month, Year"                       # Template 1: "Month, Year"; Template 2: submission date
place: "Freising"
# titlepage-style2: true                  # title page after MTP Template 2 instead of Template 1
# address: ["Street 1", "12345 City"]     # Template 2 only
# phone: "+49 …"                          # Template 2 only
# logo: /absolute/path/to/logo.pdf        # optional; logos are not included in this repository
# ---- Front matter --------------------------------------------------------------------------
abstract: |
  The abstract is a mini-version of the thesis in one paragraph (about 100–250 words, no
  citations): problem and objectives, methods, main results and main conclusions.
keywords: [keyword one, keyword two, keyword three]
# abstract-de: |                          # optional German summary (needs babel-german)
#   Zusammenfassung …
acknowledgements: |
  Preface and acknowledgements.
lof: true                                 # list of figures
lot: true                                 # list of tables
abbreviations:
  - {abbr: "CSL",  meaning: "Citation Style Language"}
  - {abbr: "SRM",  meaning: "Sustainable Resource Management"}
  - {abbr: "TUM",  meaning: "Technical University of Munich"}
# ---- Layout --------------------------------------------------------------------------------
# twoside: true                           # two-sided print: inside 3 cm, outside 2 cm
# linestretch: 1.5
lang: en-GB
# ---- Citations -----------------------------------------------------------------------------
bibliography: ../references.bib           # in Zettlr: delete this line, the Zotero library is used
link-citations: true
# ---- Draft notes ---------------------------------------------------------------------------
draft-notes: true                         # false for the submitted version
# ---- Declaration and AI table --------------------------------------------------------------
declaration: true
# declaration-front: true                 # declaration after the title page instead of at the end
# declaration-text: "…"                   # use the wording prescribed by your examination office
ai-tools:
  - tool: "Tool name (provider), version"
    purpose: "e.g. language editing"
    parts: "Chapters 1–3"
    remarks: "Output checked and revised by the author"
---

# Introduction

## Problem statement

Text with a parenthetical citation [@hardin1968] and a narrative one: @ostrom1990 shows that …

## Research gap and objectives

::: {.question to="the second supervisor"}
Example of a question box addressed to a specific reader.
:::

# Literature Review

# Materials and Methods

| Item | Value |
|:-----|:------|
| Study period | 2003–2026 |
| Unit | m³/yr |

Table: Example table with caption (placed above the table)

\source{Own compilation.}

# Results

# Discussion

# Conclusions

<!-- Answer the research questions directly. -->

# Summary

<!-- 1–3 pages in a thesis. -->

# References {-}

::: {#refs}
:::

\appendix

# Additional Material
