## R CMD check results

0 errors | 0 warnings | 0 notes

## Test environments

* local macOS, R release
* win-builder, R-devel
* GitHub Actions: macOS, Windows and Ubuntu (R-devel, release and oldrel-1)

## Reverse dependencies

There is one reverse dependency, mcdabench. This release includes some
breaking changes (see NEWS.md), but mcdabench uses only `generate_palette()`,
in a way that is not affected by them. I have also contacted its maintainer
about the release.
