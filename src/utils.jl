
add_brackets(ex::Expr, vars) = postwalk(x -> x in vars ? "\\left[ $(render_name(x)) \\right]" : x, ex)
add_brackets(arr::AbstractArray, vars) = [add_brackets(element, vars) for element in arr]
add_brackets(s::Any, vars) = s

# `unicode-math` sets `\mathrm` and `\mathtt` in Latin Modern text fonts, which have no
# Greek, so `\mathtt{A.\mu}` (Symbolics' namespaced variables) and `\mathrm{\mu{}s}`
# (Unitful's units) rendered with the Greek missing (#348). `=sym` takes their letters from
# the math font instead. For `\mathrm` this costs ligatures in words such as `\mathrm{diff}`,
# which we accept to keep units correct. `\mathsf`, `\mathbf` and `\mathit` stay text fonts.
const UNICODE_MATH = ("unicode-math", "mathrm=sym", "mathtt=sym")

default_packages(s) = vcat(
                           ["amssymb", "amsmath", UNICODE_MATH],
                           occursin("\\ce{", s) ? ["mhchem"] : [],
                           any(x->occursin(prod(x), s), Iterators.product(["\\si", "\\SI", "\\num", "\\qty"], ["{", "range{", "list{", "product{"])) ? ["siunitx"] : [],
                          )

function _writetex(s::LaTeXString;
        name=tempname(),
        command="\\Large",
        documentclass=("standalone", "varwidth=true"),
        packages=default_packages(s),
        preamble=""
    )
    doc = """
    \\documentclass$(_packagename(documentclass))
    """ * prod(map(p -> "\\usepackage$(_packagename(p))\n", packages)) * preamble * """
    \\begin{document}
    {
        $command
        $s
    }
    \\end{document}
    """
    doc = replace(doc, "\\begin{align}"=>"\\[\n\\begin{aligned}")
    doc = replace(doc, "\\end{align}"=>"\\end{aligned}\n\\]")
    doc = replace(doc, "\\require{mhchem}\n"=>"")
    texfile = name * ".tex"
    write(texfile, doc)
    texfile
end

function _compile(s::LaTeXString, cmd::Cmd, ext::String;
        debug=false,
        name=tempname(),
        open=true,
        use_tectonic=false,
        kw...
    )
    use_tectonic && throw(ArgumentError("`use_tectonic` requires the `tectonic_jll` package"))
    name = abspath(name)
    mktempdir() do source_dir
        _writetex(s; name=joinpath(source_dir, "main"), kw...)
        # Run in `source_dir` without `cd`, which would change the directory of the whole process.
        cmd = Cmd(cmd; dir=source_dir)
        debug || (cmd = pipeline(cmd, devnull))
        try
            run(cmd)
        catch err
            isa(err, ProcessFailedException) || rethrow(err)
            isfile("$source_dir/main.log") || rethrow(LatexifyRenderError(""))
            mv("$source_dir/main.log", "$name.log"; force=true)
            rethrow(LatexifyRenderError("$name.log"))
        end
        mv("$source_dir/main.$ext", "$name.$ext"; force=true)
    end
    if open
        _openfile(name; ext=ext)
    end
    return "$name.$ext"
end



function _openfile(name; ext="pdf")
    if Sys.iswindows()
        run(`cmd /c "start $name.$ext"`, wait=false)
    elseif Sys.islinux()
        run(`xdg-open $name.$ext`, wait=false)
    elseif Sys.isapple()
        run(`open $name.$ext`, wait=false)
    elseif Sys.isbsd()
        run(`xdg-open $name.$ext`, wait=false)
    end

    return nothing
end


"""
    render(::LaTeXString[, ::MIME"mime"]; debug=false, name=tempname(), command="\\Large", callshow=true, open=true)

Display a standalone document with the given input. Supported MIME-type strings are
"application/pdf" (default), "application/x-dvi", "image/png" and "image/svg+xml"
(or "image/svg").

To let a notebook or editor choose the format instead, see `Latexify.Rendered`. To write a
file without displaying anything, see `Latexify.save`.
"""
render(s::LaTeXString; kwargs...) = render(s, best_displayable(); kwargs...)

function best_displayable()
    priority_list = [
        MIME("juliavscode/html"),
        MIME("application/pdf"),
        MIME("application/x-dvi"),
        MIME("image/svg"),
        MIME("image/png"),
    ]
    for mime_type in priority_list
        displayable(mime_type) && return mime_type
    end
    return MIME("application/pdf")
end


function html_wrap(s::LaTeXString; scale=1.1, kwargs...)
    import_str = """
        <script>
            MathJax = {
                tex: {
                    displayMath: [['\$', '\$'], ['\\\\[', '\\\\]']]
                },
                chtml: {
                    scale: $scale
                },
                svg: {
                    scale: $scale
                }
            };
        </script>
        <script id="MathJax-script" async src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>
        """
    # The LaTeX goes into the page as text: escape what HTML would read as markup (`a<b`).
    # MathJax reads the decoded text, so this does not change what is typeset.
    return import_str * replace(replace(s.s, "&" => "&amp;"), "<" => "&lt;")
end

# render(s::LaTeXString, mime::MIME"juliavscode/html"; kwargs...) = render(stdout, mime; kwargs...)
render(s::LaTeXString, mime::MIME"juliavscode/html"; kwargs...) = display(mime, html_wrap(s; kwargs...))

# `display(MIME("application/pdf")` is generally not defined even though
# `displayable(MIME("application/pdf")` returns `true`.
#
# if callshow && displayable(MIME("application/pdf"))
#     display(MIME("application/pdf"), read("$name.pdf"))
# end
# Set to `tectonic_jll.tectonic` by `TectonicExt` when tectonic_jll is loaded.
const TECTONIC_CMD = Ref{Union{Nothing,Function}}(nothing)

function render(s::LaTeXString, ::MIME"application/pdf";
        use_tectonic=TECTONIC_CMD[] !== nothing,
        tectonic_flags=``,
        lualatex_flags=``,
        kw...
    )
    if use_tectonic
        tectonic = TECTONIC_CMD[]
        tectonic === nothing && throw(ArgumentError("`use_tectonic` requires the `tectonic_jll` package"))
        return _compile(s, `$(tectonic()) --keep-logs $tectonic_flags main.tex`, "pdf"; kw...)
    end
    # The tectonic extension has always run `lualatex` in batch mode; keep both behaviours.
    mode = TECTONIC_CMD[] === nothing ? "nonstopmode" : "batchmode"
    return _compile(s, `lualatex --interaction=$mode $lualatex_flags main.tex`, "pdf"; kw...)
end

# `display(MIME("application/x-dvi")` is generally not defined even though
# `displayable(MIME("application/x-dvi")` returns `true`.
#
# if callshow && displayable(MIME("application/x-dvi"))
#     display(MIME("application/x-dvi"), read("$name.dvi"))
# end
render(s::LaTeXString, ::MIME"application/x-dvi"; dvilualatex_flags=``, kw...) = _compile(s,  `dvilualatex --interaction=batchmode $dvilualatex_flags main.tex`, "dvi"; kw...)

# Set to `Ghostscript_jll.gs` by `GhostscriptExt` when Ghostscript_jll is loaded.
const GHOSTSCRIPT_CMD = Ref{Union{Nothing,Function}}(nothing)

"""
    _ghostscript_cmd()

The Ghostscript command used for PNG rendering, in order of preference:
1. the `GHOSTSCRIPT` environment variable (an explicit user choice),
2. `Ghostscript_jll`, if loaded,
3. `gs` (`gswin64c` on Windows) on the `PATH`.
"""
function _ghostscript_cmd()
    env_gs = get(ENV, "GHOSTSCRIPT", "")
    isempty(env_gs) || return `$env_gs`
    jll_gs = GHOSTSCRIPT_CMD[]
    jll_gs === nothing || return jll_gs()
    system_gs = Sys.which(Sys.iswindows() ? "gswin64c" : "gs")
    system_gs === nothing || return `$system_gs`
    throw(ArgumentError(
        "PNG rendering with `convert = :gs` requires Ghostscript, but none was found. " *
        "Install Ghostscript on your system, or add `Ghostscript_jll` to your environment " *
        "and run `using Ghostscript_jll`. To use a specific executable, set the " *
        "`GHOSTSCRIPT` environment variable. Alternatively, pass `convert = :dvipng`."))
end

function render(s::LaTeXString, mime::MIME"image/png";
        debug=false,
        convert = :gs,
        name=tempname(),
        callshow=true,
        open=true,
        dpi=DEFAULT_DPI[],
        ghostscript_flags=`-sDEVICE=pngalpha -dTextAlphaBits=4 -r$dpi`,
        dvipng_flags=`-bg Transparent -D $dpi -T tight`,
        kw...
    )
    ext = "png"

    mktemp() do aux_name, _
        # tex -> dvi -> png is notoriously bad for fonts (not OTF support), see e.g. tex.stackexchange.com/q/537281
        # prefer tex -> pdf -> png instead
        if convert === :gs
            aux_mime = MIME("application/pdf")
            ghostscript_command = _ghostscript_cmd()
            cmd = `$ghostscript_command $ghostscript_flags  -o $name.$ext $aux_name.pdf`
        elseif convert === :dvipng
            aux_mime = MIME("application/x-dvi")
            deb = debug ? [] : ["-q"]
            cmd = `dvipng $(deb...) $dvipng_flags $aux_name.dvi -o $name.$ext`
        else
            throw(ArgumentError("$convert program not understood"))
        end
        aux_file = render(s, aux_mime; debug=debug, name=aux_name, open=false, kw...)
        try
            debug || (cmd = pipeline(cmd, devnull))
            run(cmd)
        finally
            # `mktemp` removes `aux_name` only, not the file compiled next to it.
            rm(aux_file; force=true)
        end
    end

    if callshow && displayable(mime)
        display(mime, read("$name.$ext"))
    elseif open
        _openfile(name; ext=ext)
    end

    return nothing
end


function render(s::LaTeXString, mime::MIME"image/svg";
        debug=false,
        convert = :dvisvgm,
        name=tempname(),
        callshow=true,
        open=true,
        dvisvgm_flags=``,
        pdf2svg_flags=``,
        kw...
    )
    ext="svg"
    mktemp() do aux_name, _
        aux_mime = MIME("application/pdf")
        if convert === :dvisvgm
            verb = debug ? 7 : 0
            cmd = `dvisvgm --no-fonts --pdf -v $verb $dvisvgm_flags $aux_name.pdf -o $name.$ext`
        elseif convert === :pdf2svg
            cmd = `pdf2svg $pdf2svg_flags $aux_name.pdf $name.$ext`
        else
            throw(ArgumentError("$convert program not understood"))
        end
        aux_file = render(s, aux_mime; debug=debug, name=aux_name, open=false, kw...)
        try
            debug || (cmd = pipeline(cmd, devnull))
            run(cmd)
        finally
            # `mktemp` removes `aux_name` only, not the file compiled next to it.
            rm(aux_file; force=true)
        end
    end

    # `displayable(MIME("image/svg"))` returns `true` even in a textual
    # context (e.g., in the REPL), but `display(MIME("image/svg+xml"), ...)`
    # is the one normally defined.
    if callshow && displayable(mime)
        display(MIME("image/svg+xml"), read("$name.$ext"))
    elseif open
        _openfile(name; ext=ext)
    end

    return nothing
end

# `image/svg+xml` is the registered MIME type; `image/svg` is kept for existing callers.
render(s::LaTeXString, ::MIME"image/svg+xml"; kw...) = render(s, MIME("image/svg"); kw...)

"""
    Latexify.Rendered(s::LaTeXString; kwargs...)

A rendering of `s` that displays as an image wherever images can be shown.

Where `render` picks an output format and opens a viewer itself, a `Rendered` leaves that
to the display: it has `show` methods for `image/svg+xml`, `image/png` and
`application/pdf`, so the VS Code plot pane, Jupyter, Pluto or Documenter each ask for the
format they support.

```julia
latexify(:(x / y)) |> Latexify.Rendered
```

There are two ways to turn the string into something to look at, chosen with `engine`:

- `:mathjax` (default): hand the LaTeX to the display and let MathJax typeset it. This
  needs no TeX installation. Notebooks get `text/latex` and use their own MathJax; the VS
  Code plot pane gets an HTML page that loads MathJax from a CDN, so it needs a network
  connection.
- `:latex`: compile a document with LaTeX and offer it as `image/svg+xml`, `image/png` or
  `application/pdf`. This handles what MathJax cannot (`siunitx`, `tabular`, fonts) and
  works offline. A display that asks for every format it can show, as Jupyter does, runs
  one compile per format.

`kwargs` are the document and command-line keywords of `render` (`command`,
`documentclass`, `packages`, `preamble`, `debug`, `dpi`, `convert`, `use_tectonic` and the
`*_flags`), and `scale` for the VS Code HTML page. Each format is given the ones that apply
to it. `name`, `open` and `callshow` do not apply, since nothing is written for the user or
opened. To write a file, use `Latexify.save`.

The document is compiled when it is first shown in a format, and that result is kept: make
a new `Rendered` to render again after changing a global setting.

A compiled format is only offered (`showable`) when the programs it needs are found: a TeX
engine (`tectonic_jll` loaded, or `lualatex` on the `PATH`), and for PNG and SVG also the
converter (Ghostscript, or `dvisvgm`/`pdf2svg`). `dvisvgm` is tried once per session on a tiny
PDF, since an installed `dvisvgm` is not always able to read PDFs.
"""
struct Rendered
    s::LaTeXString
    engine::Symbol
    kwargs::Dict{Symbol,Any}
    cache::Dict{String,Vector{UInt8}}
    lock::ReentrantLock
end

# `render`'s methods each accept only their own keywords, while a `Rendered` may be shown in
# any format. Each format is passed the keywords of the methods on its route.
const _DOCUMENT_KEYS = (:command, :documentclass, :packages, :preamble, :debug)
const _PDF_KEYS = (:use_tectonic, :tectonic_flags, :lualatex_flags)
const _DVI_KEYS = (:dvilualatex_flags,)
const _PNG_KEYS = (:dpi, :ghostscript_flags, :dvipng_flags)
const _SVG_KEYS = (:dvisvgm_flags, :pdf2svg_flags)
const _PNG_CONVERTERS = (:gs, :dvipng)
const _SVG_CONVERTERS = (:dvisvgm, :pdf2svg)
const _HTML_KEYS = (:scale,)
const _RENDERED_KEYS = (_DOCUMENT_KEYS..., _PDF_KEYS..., _DVI_KEYS..., _PNG_KEYS..., _SVG_KEYS..., :convert, _HTML_KEYS...)
const _ENGINES = (:mathjax, :latex)

function Rendered(s::LaTeXString; engine=:mathjax, kwargs...)
    engine in _ENGINES || throw(ArgumentError(
        "`engine` must be one of $(join(repr.(_ENGINES), ", ")). Got $(repr(engine))"))
    for (key, value) in kwargs
        key === :scale && !(value isa Real) && throw(ArgumentError(
            "`scale` must be a number. Got $(repr(value))"))
        key in _RENDERED_KEYS || throw(ArgumentError(
            "`Latexify.Rendered` does not take the keyword argument `$key`. " *
            "It takes: $(join(_RENDERED_KEYS, ", "))."))
        key === :convert && !(value in _PNG_CONVERTERS || value in _SVG_CONVERTERS) && throw(ArgumentError(
            "$value program not understood"))
    end
    return Rendered(s, engine, Dict{Symbol,Any}(kwargs), Dict{String,Vector{UInt8}}(), ReentrantLock())
end

_compiles(r::Rendered) = r.engine === :latex
_typesets(r::Rendered) = r.engine === :mathjax

const _SVG_MIME = Union{MIME"image/svg",MIME"image/svg+xml"}

function _render_kwargs(r::Rendered, mime::MIME)
    keys, converters =
        if mime isa MIME"image/png"
            # The `:dvipng` route compiles to DVI, the `:gs` route to PDF.
            engine = get(r.kwargs, :convert, :gs) === :dvipng ? _DVI_KEYS : _PDF_KEYS
            (_DOCUMENT_KEYS..., engine..., _PNG_KEYS...), _PNG_CONVERTERS
        elseif mime isa _SVG_MIME
            (_DOCUMENT_KEYS..., _PDF_KEYS..., _SVG_KEYS...), _SVG_CONVERTERS
        else
            (_DOCUMENT_KEYS..., _PDF_KEYS...), ()
        end
    return filter(r.kwargs) do (key, value)
        key === :convert ? value in converters : key in keys
    end
end

function _rendered_bytes(r::Rendered, mime::MIME, ext::String)
    lock(r.lock) do
        get!(r.cache, ext) do
            # Not in a temporary directory that is removed on return: if LaTeX fails, the
            # error points to the log file next to `name`.
            name = tempname()
            # `callshow` is not a keyword of the PDF method.
            quiet = mime isa MIME"application/pdf" ? (; open=false) : (; open=false, callshow=false)
            render(r.s, mime; _render_kwargs(r, mime)..., name=name, quiet...)
            bytes = read("$name.$ext")
            rm("$name.$ext"; force=true)
            bytes
        end
    end
end

_has_tex_engine(r::Rendered) =
    get(r.kwargs, :use_tectonic, TECTONIC_CMD[] !== nothing) ? TECTONIC_CMD[] !== nothing :
    Sys.which("lualatex") !== nothing

function _has_ghostscript()
    env_gs = get(ENV, "GHOSTSCRIPT", "")
    isempty(env_gs) || return Sys.which(env_gs) !== nothing
    try
        _ghostscript_cmd()
        return true
    catch err
        err isa ArgumentError || rethrow()
        return false
    end
end

Base.showable(::MIME"application/pdf", r::Rendered) = _compiles(r) && _has_tex_engine(r)
function Base.showable(::MIME"image/png", r::Rendered)
    _compiles(r) || return false
    # The `:dvipng` route goes through DVI, which tectonic does not produce.
    get(r.kwargs, :convert, :gs) === :dvipng && return Sys.which("dvipng") !== nothing && Sys.which("dvilualatex") !== nothing
    return _has_tex_engine(r) && _has_ghostscript()
end
function Base.showable(::MIME"image/svg+xml", r::Rendered)
    _compiles(r) && _has_tex_engine(r) || return false
    get(r.kwargs, :convert, :dvisvgm) === :pdf2svg && return Sys.which("pdf2svg") !== nothing
    dvisvgm = Sys.which("dvisvgm")
    dvisvgm === nothing && return false
    flags = get(r.kwargs, :dvisvgm_flags, Cmd(String[]))
    return _converts_pdf(`$dvisvgm --pdf $flags`)
end

# A one-page PDF with a filled square, small enough to build by hand.
function _probe_pdf()
    stream = "0 0 10 10 re f"
    objects = [
        "<< /Type /Catalog /Pages 2 0 R >>",
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 10 10] /Contents 4 0 R >>",
        "<< /Length $(length(stream)) >>\nstream\n$stream\nendstream",
    ]
    io = IOBuffer()
    print(io, "%PDF-1.4\n")
    offsets = Int[]
    for (i, object) in enumerate(objects)
        push!(offsets, position(io))
        print(io, i, " 0 obj\n", object, "\nendobj\n")
    end
    xref = position(io)
    print(io, "xref\n0 ", length(objects) + 1, "\n0000000000 65535 f \n")
    foreach(offset -> print(io, lpad(offset, 10, '0'), " 00000 n \n"), offsets)
    print(io, "trailer\n<< /Size ", length(objects) + 1, " /Root 1 0 R >>\nstartxref\n", xref, "\n%%EOF\n")
    return take!(io)
end

const _PDF_CONVERTERS = Dict{String,Bool}()
const _PDF_CONVERTERS_LOCK = ReentrantLock()

"""
    _converts_pdf(cmd)

Whether `cmd`, a `dvisvgm` command, turns a PDF into an SVG. Being installed does not settle
that: `dvisvgm` reads PDFs through Ghostscript or `mutool`, and fails without one it can use.
The command is tried once on a tiny PDF and the answer is kept for the session.
"""
function _converts_pdf(cmd::Cmd)
    lock(_PDF_CONVERTERS_LOCK) do
        get!(_PDF_CONVERTERS, string(cmd)) do
            mktempdir() do dir
                pdf, svg = joinpath(dir, "probe.pdf"), joinpath(dir, "probe.svg")
                write(pdf, _probe_pdf())
                try
                    success(pipeline(`$cmd $pdf -o $svg`; stdout=devnull, stderr=devnull)) && filesize(svg) > 0
                catch err
                    err isa Base.IOError || rethrow()
                    false
                end
            end
        end
    end
end

Base.show(io::IO, ::MIME"application/pdf", r::Rendered) = (write(io, _rendered_bytes(r, MIME("application/pdf"), "pdf")); nothing)
Base.show(io::IO, ::MIME"image/png", r::Rendered) = (write(io, _rendered_bytes(r, MIME("image/png"), "png")); nothing)
Base.show(io::IO, ::MIME"image/svg+xml", r::Rendered) = (write(io, _rendered_bytes(r, MIME("image/svg"), "svg")); nothing)

# The MathJax route. Notebooks typeset `text/latex` with their own MathJax. The VS Code plot
# pane has no math display of its own, so it gets an HTML page that loads MathJax;
# `juliavscode/html` is the older name of its HTML type, kept for older extension versions.
const _VSCODE_HTML = Union{MIME"application/vnd.julia-vscode.plotpane+html",MIME"juliavscode/html"}
Base.showable(::MIME"text/latex", r::Rendered) = _typesets(r)
Base.showable(::_VSCODE_HTML, r::Rendered) = _typesets(r)
Base.show(io::IO, ::MIME"text/latex", r::Rendered) = print(io, r.s)
Base.show(io::IO, ::_VSCODE_HTML, r::Rendered) =
    print(io, html_wrap(r.s; filter(kv -> first(kv) in _HTML_KEYS, r.kwargs)...))

Base.show(io::IO, r::Rendered) = print(io, "Latexify.Rendered(", repr(r.s), ")")

const _SAVE_FORMATS = Dict("pdf" => MIME("application/pdf"), "png" => MIME("image/png"), "svg" => MIME("image/svg"))

"""
    Latexify.save(path, s::LaTeXString; kwargs...)
    Latexify.save(path, r::Latexify.Rendered)

Compile `s` with LaTeX and write the result to `path`, without displaying or opening
anything. The format is taken from the extension of `path`: `.pdf`, `.png` or `.svg`.
Returns `path`. Saving always compiles, whatever the `engine` of a `Rendered`.

`kwargs` are those of `Latexify.Rendered`.

```julia
Latexify.save("equation.png", latexify(:(x / y)); dpi=300)
```
"""
save(path::AbstractString, s::LaTeXString; kwargs...) = save(path, Rendered(s; kwargs...))
function save(path::AbstractString, r::Rendered)
    ext = lowercase(lstrip(last(splitext(path)), '.'))
    haskey(_SAVE_FORMATS, ext) || throw(ArgumentError(
        "cannot save to \"$path\": the extension must be one of .pdf, .png or .svg"))
    write(path, _rendered_bytes(r, _SAVE_FORMATS[ext], ext))
    return path
end

safereduce(f, args) = length(args) == 1 ? f(args[1]) : reduce(f, args)

function expr_to_array(ex)
    ex.head === :typed_vcat && (ex = Expr(:vcat, ex.args[2:end]...))
    ex.head === :typed_hcat && (ex = Expr(:hcat, ex.args[2:end]...))
    ex.head === :ref && (ex = Expr(:vect, ex.args[2:end]...))
    ## If it is a matrix
    if Meta.isexpr(ex.args[1], :row)
        return eval(ex.head)(map(y -> permutedims(y.args), ex.args)...)
    else
        if ex.head == :hcat
            return safereduce(hcat, ex.args)
        elseif ex.head in (:vcat, :vect)
            return safereduce(vcat, ex.args)
        end
    end
end

_packagename(x::AbstractString) = "{$x}"
_packagename(x::Tuple) = "[$(join(x[2:end], ", "))]{$(first(x))}"
