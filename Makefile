# Build the example PDFs and run the tests with the pandoc command line (no Zettlr needed).
#   make            build the three example PDFs next to their Markdown files
#   make test       run tests/run-tests.sh
#   make docs       copy the rendered examples to docs/
#   make clean      remove build/ and LaTeX leftovers

FILTER := $(CURDIR)/filters/tum-srm.lua
CSL    := $(CURDIR)/csl/tum-srm-author-year.csl
PANDOC := pandoc --lua-filter $(FILTER) --citeproc --csl $(CSL) --number-sections --pdf-engine=xelatex

EXAMPLES := examples/proposal/proposal.pdf examples/thesis/thesis.pdf examples/features/features.pdf

.PHONY: all examples test clean
all: examples
examples: $(EXAMPLES)

examples/proposal/proposal.pdf: examples/proposal/proposal.md templates/tum-srm-proposal.tex $(FILTER) $(CSL) examples/references.bib
	cd examples/proposal && $(PANDOC) --template $(CURDIR)/templates/tum-srm-proposal.tex proposal.md -o proposal.pdf

examples/thesis/thesis.pdf: examples/thesis/thesis.md templates/tum-srm-thesis.tex $(FILTER) $(CSL) examples/references.bib
	cd examples/thesis && $(PANDOC) --top-level-division=chapter --template $(CURDIR)/templates/tum-srm-thesis.tex thesis.md -o thesis.pdf

examples/features/features.pdf: examples/features/features.md templates/tum-srm-proposal.tex $(FILTER) $(CSL) examples/references.bib
	cd examples/features && $(PANDOC) --template $(CURDIR)/templates/tum-srm-proposal.tex features.md -o features.pdf

test:
	tests/run-tests.sh

clean:
	rm -rf build
	find . \( -name '*.aux' -o -name '*.log' -o -name '*.out' -o -name 'missfont.log' \) -delete

.PHONY: docs
docs: examples
	mkdir -p docs
	cp examples/proposal/proposal.pdf docs/example-proposal.pdf
	cp examples/thesis/thesis.pdf docs/example-thesis.pdf
	cp examples/features/features.pdf docs/example-features.pdf
