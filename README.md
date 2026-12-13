# Pandoc/WeasyPrint

This is a utility container image based on the [pandoc/latex image](https://hub.docker.com/r/pandoc/latex) with the [Alpine WeasyPrint package](https://pkgs.alpinelinux.org/package/v3.24/community/x86_64/weasyprint) and some additional fonts installed (DejaVu, Droid, FreeFont and Liberation). The Liberation fonts are compatible with Arial, Times New Roman and Courier New. They are used automatically wherever a document or stylesheet asks for those fonts.

What I wanted was the option to use CSS to quickly format the PDF output. Of course that's possible with LaTeX too (probably much better and more fine-grained), but so far I have lacked the time to get into that, while I have been working with CSS for almost twenty years by now.

This thing is in no way perfect, but it allows me to make decently laid-out PDFs from last-minute presentation scripts I originally wrote in Markdown. Maybe it can be useful for you too.

## Usage

Mount the directory containing your Markdown file to `/data` in the container. Everything after the image name is passed to `pandoc` as arguments. For example, from your working folder you could run:

```bash
docker run --rm -v "$(pwd)":/data --user "$(id -u):$(id -g)" fpod/pandoc-weasyprint:1.0.0 talk.md --pdf-engine=weasyprint --css=/opt/pandoc-weasyprint/styles.css -o talk.pdf
```

Replace `talk.md` and `talk.pdf` with your own filenames. The `--user` option makes sure the output file belongs to you rather than to `root`.

### Stylesheets

The image comes with a default A4 stylesheet at `/opt/pandoc-weasyprint/styles.css`, as used in the example above. Its source is [`styles.css`](https://github.com/fpodschwadek/pandoc-weasyprint/blob/main/styles.css) in this repository and can be used as starting point for your own stylesheet. See the [WeasyPrint documentation](https://doc.courtbouillon.org/weasyprint/stable/) for the CSS features it supports, such as `@page` rules for page size, margins and page numbers.

To use your own stylesheet instead, put it next to your Markdown file and pass its name:

```bash
docker run --rm -v "$(pwd)":/data --user "$(id -u):$(id -g)" fpod/pandoc-weasyprint:1.0.0 talk.md --pdf-engine=weasyprint --css=my-styles.css -o talk.pdf
```

Alternatively, mount your stylesheet over the default one. This replaces the built-in stylesheet without changing the command, e.g. in scripts or shell aliases that always use `--css=/opt/pandoc-weasyprint/styles.css`:

```bash
docker run --rm -v "$(pwd)":/data -v "$(pwd)/my-styles.css":/opt/pandoc-weasyprint/styles.css:ro --user "$(id -u):$(id -g)" fpod/pandoc-weasyprint:1.0.0 talk.md --pdf-engine=weasyprint --css=/opt/pandoc-weasyprint/styles.css -o talk.pdf
```

Use an absolute path on the host side of the second `-v` option (here via `$(pwd)`), since Docker treats a plain file name as a volume name. Also make sure the file exists: if it doesn't, Docker creates an empty directory in its place and pandoc fails to read the stylesheet.

### Other output formats

The image contains a complete pandoc, so it converts to any format pandoc supports, not just PDF:

```bash
docker run --rm -v "$(pwd)":/data --user "$(id -u):$(id -g)" fpod/pandoc-weasyprint:1.0.0 talk.md -o talk.docx
docker run --rm -v "$(pwd)":/data --user "$(id -u):$(id -g)" fpod/pandoc-weasyprint:1.0.0 talk.md --standalone -o talk.html
```

Since the image is based on pandoc/latex, you can also create PDFs via LaTeX instead of WeasyPrint, e.g. with `--pdf-engine=xelatex`.

### Lua filters with regular expressions

Pandoc [Lua filters](https://pandoc.org/lua-filters.html) only come with limited pattern matching. This image additionally includes the [lrexlib](https://github.com/rrthomas/lrexlib) PCRE2 module, so filters can use Perl-compatible regular expressions:

```lua
-- fix-name.lua: correct a common misspelling throughout the document
local rex = require "rex_pcre2"

function Str(el)
  el.text = rex.gsub(el.text, "^[Ww]easy[Pp]rint$", "WeasyPrint")
  return el
end
```

```bash
docker run --rm -v "$(pwd)":/data --user "$(id -u):$(id -g)" fpod/pandoc-weasyprint:1.0.0 talk.md --lua-filter=fix-name.lua --pdf-engine=weasyprint -o talk.pdf
```

## Versions

Image tags follow the project's own version ([Semantic Versioning](https://semver.org/)). See [CHANGELOG.md](https://github.com/fpodschwadek/pandoc-weasyprint/blob/main/CHANGELOG.md) for the changes. Images published before 1.0.0 are unversioned.

## Building

```bash
docker build -t fpod/pandoc-weasyprint:1.0.0 .
```

The pandoc release is pinned in the `Dockerfile`. To build against another one, pass `--build-arg PANDOC_VERSION=<x.y.z>`; a matching `pandoc/latex:<x.y.z>-alpine` image must exist.

## Licence

GNU General Public License v2.0, see [LICENCE.txt](https://github.com/fpodschwadek/pandoc-weasyprint/blob/main/LICENCE.txt).
