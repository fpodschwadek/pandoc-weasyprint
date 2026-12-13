# syntax=docker/dockerfile:1
# Dockerfile for pandoc container weasyprint.
# Image tags follow the project version in CHANGELOG.md (Semantic Versioning),
# not the pandoc version. Replace 1.0.0 below with the version being released.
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

# `set -eux` makes the build fail as soon as any step fails (e.g. a font download
# or the Lua module compilation) instead of silently producing an incomplete image.
RUN set -eux; \
    # Runtime packages. `pcre` is the shared library rex_pcre links against.
    apk add --no-cache \
        fontconfig \
        freetype \
        pcre \
        ttf-dejavu \
        ttf-droid \
        ttf-freefont \
        ttf-liberation \
        weasyprint \
    ; \
    # Build-only packages, removed again at the end of this step: the Microsoft
    # fonts installer and the toolchain needed to compile lrexlib-pcre.
    apk add --no-cache --virtual .build-deps \
        gcc \
        libc-dev \
        lua5.4-dev \
        luarocks \
        msttcorefonts-installer \
        pcre-dev \
    ; \
    # Download and install the Microsoft core fonts (exits non-zero on failure).
    update-ms-fonts; \
    # Install the PCRE regex module for Lua (`require "rex_pcre"`), for use in
    # pandoc Lua filters. pandoc links the system Lua 5.4, so it must be built for 5.4.
    luarocks-5.4 install lrexlib-pcre; \
    # Clean up when done.
    rm -rf /tmp/* /root/.cache; \
    apk del .build-deps; \
    # Rebuild the font cache last, after all font packages have been changed.
    fc-cache -f; \
    # Smoke tests: fail the build if the finished image cannot do its job.
    weasyprint --version; \
    pandoc lua -e 'require "rex_pcre"'; \
    fc-list : family | grep -q 'Arial'
