# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[semantic versioning](https://semver.org/).

## [Unreleased]

Nothing yet.

## [0.3.0] - 2026-12-09

Tested with ER2 0.11.0 and ER2's `main`; highlighting inside brackets
fixed. Nothing changes in how documents are written.

### Added

- A compatibility table in the README: the ER2, Python and Quarto
  versions each release has been tested with (0.2.0 with ER2 0.9.0;
  `main` with 0.11.0 and ER2's `main` in CI). The README's requirements
  say that SymPy is an optional extra from ER2 0.10.
- CI tests ER2's `main` branch too, with `er2[sympy]` and without it
  (tests only: the examples use SymPy).

### Changed

- ER2 0.11.0, now on PyPI, is the release CI, the site and the release
  workflow install, as `er2[sympy]==0.11.0` (0.10.0 before it); the
  compatibility table says so.
- `examples/03-algebra.qmd`: matrices over Z, Q or rational functions
  are ER2's `Matrix`, computed by PARI, symbolic ones included.
- The README shows the ER2 badge, linked to ER2's documentation.
- The README shows five badges (version, CI, Quarto, licence,
  documentation): no badges for the release and Pages workflows or the
  technologies, which the text already explains.
- CI, the site and releases install ER2 0.9.2, the latest on PyPI (it
  was 0.9.1). With it, a polynomial or a
  rational function in an `{er2}` cell is display maths, as a SymPy value
  is (ER2's `display_math`, on by default); `ER2_DISPLAY_MATH=0` keeps it
  inline.
- Every text file keeps to 79 characters per line and 72 in comments and
  docstrings; `make lint` and CI check it (`tools/check_widths.py`), and the
  TypeScript is in `deno fmt` format at that width. Nothing changes for
  users.

### Fixed

- Highlighting: inside brackets (`f(3r)`, `[pi]`) none of ER2's rules
  applied, because Pandoc's Python definition reads brackets in
  contexts of its own; `er2.xml`, copied from ER2, opens its own now.
  It also highlights `oo`, `I`, `pi` and `E` as constants.
- The test suite needed SymPy: `display.qmd` showed a SymPy value
  (`sqrt(x)`), which from ER2 0.10 is an optional extra. It shows an ER2
  rational function now, printed the same by every ER2 release; the
  SymPy value moved to `display-sympy.qmd`, skipped when ER2 has no
  SymPy.

## [0.2.0] - 2026-11-30

### Added

- A logo, in the style of PARI-GP-ENGINE's and in ER2's colours, with a
  dark-mode variant for the README and an icon for the site's navbar and
  favicon. `tools/make_logo.py` (`make logo`) generates all of them.

### Changed

- ER2 is on PyPI: the documentation and `install.sh` say
  `uv tool install er2`, and CI, the site and releases install a pinned
  release, now ER2 0.9.0 (the symbolic core on PARI, elliptic curves and
  the arithmetic functions in `{er2}` cells); the clean-install job takes
  the latest. ER2's documentation cites this extension (ER2's D31).
- The documentation site no longer loads Google Fonts.

### Fixed

- With ER2 0.8 or later, `/` and `**` in cells and inline code are exact
  again (`2^10 + 1/2` is `2049/2`, not `1024.5`): the runner and
  `install.sh` compile the preparsed code with ER2's `exact_tree`, as ER2
  does, instead of evaluating it straight.
- `plt.show()`, which ends most plotting code written for notebooks, no
  longer adds Matplotlib's "FigureCanvasAgg is non-interactive" warning to
  the cell's output; the figure is saved as before.

## [0.1.0] - 2026-09-25

The first release: ER2 as a Quarto language, with ` ```{er2} ` cells that
execute in one ER2 session per document, without Jupyter.

### Added

**Execution**

- The engine (`engine: er2`), executing ` ```{er2} ` cells in one ER2
  session per document through `er2_runner.py`, with no Jupyter kernel.
- Cell options `eval`, `echo`, `output`/`asis`, `error`, `warning`,
  `include`, `latex`, `classes`, `filename`, `label`, `fig-cap`, `fig-alt`,
  `fig-width`; document options under `er2:`.
- Inline `` `{er2} expr` ``, with `latex(f)` as inline maths. A code span
  that shows a cell fence in prose is not taken for inline code, and an
  error in inline code quotes the expression.
- Freezing, with a relative syntax-definition path in `_freeze/`.

**Output**

- Notebook-style display of a cell's last expression, as maths when it has
  a LaTeX form; `show()` as display maths; a trailing `;` suppresses it.
- HTML display: a value with `_repr_html_` (a pandas `DataFrame`, say) is
  shown as a table in HTML formats, and as LaTeX or text elsewhere.
- Matplotlib figures, with captions and cross-references.
- ER2's syntax definition, injected automatically.

**Finding ER2**

- The Python ER2 runs in is found from `er2: python:`, `$ER2_PYTHON`, or
  the `er2` command on `PATH` — including pip's `#!/bin/sh` wrapper, which
  pip writes when the path has spaces or is too long for a shebang.
- The engine also looks inside a Windows `er2.exe` launcher. Untested: ER2
  itself cannot be installed on Windows yet, because `cypari2` has no
  Windows build; use WSL.
- `install.sh` with `--check`, used by `make doctor`.

**Project**

- Examples: `hello.qmd` and the series `01-syntax` to `05-plots`.
- The documentation site in `docs/`, rendered by the engine itself.
- `tests/run-tests.sh` and `make test`; `tests/clean-install.sh` and
  `make clean-install`.
- GitHub Actions: `test.yml`, `clean-install.yml`, `release.yml`,
  `pages.yml`.
