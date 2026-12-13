# syntax=docker/dockerfile:1
# Dockerfile for pandoc container weasyprint.
# Releases are built and pushed by .github/workflows/release.yml when a GitHub
# release is published; that workflow also adds the OCI labels. The commands below
# are for local builds. Image tags follow the project version in CHANGELOG.md
# (Semantic Versioning), not the pandoc version. Replace 1.0.0 as needed.
# PROGRESS_NO_TRUNC=1 docker build -f Dockerfile -t fpod/pandoc-weasyprint:1.0.0 -t fpod/pandoc-weasyprint:latest --progress plain --no-cache .
# or (if you don't expect any errors during build):
# docker build -f Dockerfile -t fpod/pandoc-weasyprint:1.0.0 -t fpod/pandoc-weasyprint:latest --no-cache .
# docker push --all-tags fpod/pandoc-weasyprint

# Pin the exact pandoc release so builds are reproducible. Floating tags such as
# `pandoc/latex:3` move to new pandoc (and Alpine/Lua) versions without notice.
# Override with --build-arg PANDOC_VERSION=<x.y.z> to build against another release.
ARG PANDOC_VERSION=3.14.0
FROM pandoc/latex:${PANDOC_VERSION}-alpine

# fontconfig wants a writable cache directory. When the container runs with
# --user $(id -u):$(id -g) (as recommended in the README), that user has no
# writable home, which makes fontconfig print a flood of errors on every run.
ENV XDG_CACHE_HOME=/tmp/.cache

# `set -eux` makes the build fail as soon as any step fails (e.g. a package install
# or the Lua module compilation) instead of silently producing an incomplete image.
RUN set -eux; \
    # Runtime packages. `pcre2` is the shared library rex_pcre2 links against.
    # ttf-liberation is metric-compatible with Arial, Times New Roman and Courier
    # New, and fontconfig substitutes it for them, so documents and stylesheets
    # that ask for those fonts keep their layout without the Microsoft fonts.
    apk add --no-cache \
        fontconfig \
        freetype \
        pcre2 \
        ttf-dejavu \
        ttf-droid \
        ttf-freefont \
        ttf-liberation \
        weasyprint \
    ; \
    # Build-only packages, removed again at the end of this step: the toolchain
    # needed to compile lrexlib-pcre2.
    apk add --no-cache --virtual .build-deps \
        gcc \
        libc-dev \
        lua5.4-dev \
        luarocks \
        pcre2-dev \
    ; \
    # Install the PCRE2 regex module for Lua (`require "rex_pcre2"`), for use in
    # pandoc Lua filters. pandoc links the system Lua 5.4, so it must be built for 5.4.
    luarocks-5.4 install lrexlib-pcre2; \
    # Clean up when done.
    rm -rf /tmp/* /root/.cache; \
    apk del .build-deps; \
    # Rebuild the font cache last, after all package changes.
    fc-cache -f; \
    # Smoke tests: fail the build if the finished image cannot do its job.
    weasyprint --version; \
    pandoc lua -e 'require "rex_pcre2"'; \
    # Arial must resolve to Liberation Sans (see the font note above).
    fc-match Arial | grep -q 'Liberation Sans'

# Default stylesheet, used with --css=/opt/pandoc-weasyprint/styles.css. Users can
# replace it by bind-mounting their own file over this path (see the README).
# Copied after the RUN step so that stylesheet changes don't rebuild the packages.
# `a+rX` makes the file readable and its directory traversable for any --user;
# a numeric mode such as 0644 would also apply to the new directory and lock it.
COPY --chmod=a+rX styles.css /opt/pandoc-weasyprint/styles.css
