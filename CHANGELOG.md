# Pandoc/Weasyprint Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-12-13

First versioned release. Images are tagged with the project version
(`fpod/pandoc-weasyprint:1.0.0`). Based on pandoc 3.14.0.

### Added

- Build-time smoke tests: the build now fails if WeasyPrint or the `rex_pcre2`
  Lua module are not usable in the finished image, or if Arial does not resolve
  to Liberation Sans.
- `PANDOC_VERSION` build argument to build against a specific pandoc release.
- The default stylesheet is included in the image at
  `/opt/pandoc-weasyprint/styles.css`, so `--css` works without mounting a
  stylesheet. Mounting a file over that path replaces it.
- GitHub Actions workflow that builds the image and pushes it to Docker Hub when
  a GitHub release is published, tagged with the release version and `latest`,
  with generated OCI labels and annotations, provenance and SBOM attestations.

### Changed

- Pin the base image to `pandoc/latex:3.14.0-alpine` instead of the floating
  `pandoc/latex:3` tag.
- Replace the `rex_pcre` Lua module (`lrexlib-pcre`, built on the unmaintained
  PCRE1 library) with `rex_pcre2` (`lrexlib-pcre2`). Lua filters must now use
  `require "rex_pcre2"`. Images published before 1.0.0 never included `rex_pcre`.
- Extend the default stylesheet `styles.css`: page numbers, title block,
  headings, links (with the URL printed after external links), lists, block
  quotes, code blocks, tables (with header rows repeated across pages),
  figures, table of contents and footnotes. Page size, margins, font and base
  text size are unchanged.
- Remove the compiler toolchain (`gcc`, `libc-dev`, `lua5.4-dev`, `pcre2-dev`,
  `luarocks`) from the final image after building `lrexlib-pcre2`, reducing the
  image size by roughly 280 MB. Compiled Lua modules can no longer be installed
  with `luarocks` inside the running container.

### Removed

- Microsoft core fonts (`msttcorefonts-installer`). They were downloaded from
  SourceForge at build time, which was unreliable, and their licence does not
  clearly allow redistributing them in an image. The already installed
  Liberation fonts are metric-compatible with Arial, Times New Roman and
  Courier New, and fontconfig substitutes them automatically.

### Fixed

- Failing build steps (e.g. a failed font download) no longer go unnoticed and
  produce an incomplete image.
- Fontconfig no longer prints "No writable cache directories" errors when the
  container runs as a non-root user (`--user $(id -u):$(id -g)`).

