<!--
Template for the release section of NEWS.md, in the tidyverse style
(https://style.tidyverse.org/news.html). When preparing a release:

- Organize the bullets of the "# pviem (development version)" section under
  the headings below. Keep only the headings that have bullets, in this order,
  and delete the others: never write "None" or "Not applicable". Keep the
  headings even when the release is small.
- Keep the heading "# pviem (development version)": usethis::use_version()
  renames it to "# pviem X.Y.Z" when the version is bumped.
- The intro paragraph is optional: one or two sentences, only for big
  releases (e.g. a major API change). Otherwise delete it.
- What goes where:
  - Breaking changes: anything that can make existing code fail or give
    different results, including functions or arguments that become defunct
    or are removed. Say what to do instead, and for removals since when they
    were deprecated.
  - New features: new functions, arguments, datasets or capabilities.
  - Deprecations: functions or arguments newly deprecated; they still work
    but warn. Name the replacement.
  - Bug fixes and minor improvements: user-visible fixes and small changes.
  - Documentation: material changes only (corrected or clarified methods,
    new or reorganized vignettes, website sections).
  - Never: internal changes (refactors, tests, CI, formatting).
- In a big release, a section may be split into "###" sub-sections by
  pipeline step: Configuration, Validation, Imputation, Extra doses,
  Shifting, Immunity.
- One topic per bullet, written for users, starting with the function it is
  about where possible, e.g. "`shift_doses()` now ...".
- Put contributors and issue links in parentheses before the final period:
  "... (@username, #26)." pkgdown links them automatically.
- Within each section, sort bullets alphabetically by the first function they
  name; bullets naming no function go last.
- Delete this comment. The GitHub release notes are a copy of the finished
  section without its "# pviem" heading; the release is titled "pviem X.Y.Z".
-->

# pviem (development version)

Optional short intro for big releases.

## Breaking changes

- `function()` now ... What users must change (#N).
- `old_function()`, deprecated in X.Y.Z, has been removed; use `new_function()` instead.

## New features

- New `function()` ... (#N).

## Deprecations

- `old_function()` is deprecated in favour of `new_function()`.

## Bug fixes and minor improvements

- `function()` no longer ... (#N).

## Documentation

- Material changes to help pages, vignettes or the website.
