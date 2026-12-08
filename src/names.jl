# Rendering of names: variables, function names and property chains (#332).
#
# Every name is rendered once, from its source text, by `render_name`. Already
# rendered LaTeX (a string produced for a sub-expression) is never normalized again.

"""
    PropertyName(name)

A property chain such as `x.y_1`, kept as one name (`"x.y_1"`) so that it is rendered
like any other name rather than as an operation on `x`.
"""
struct PropertyName
    name::String
end
Base.string(p::PropertyName) = p.name

# `x.y`, `x.y.z` (after the inner chain has been replaced): a base name and a property symbol
is_property_chain(ex) = Meta.isexpr(ex, :., 2) && ex.args[2] isa QuoteNode &&
    ex.args[2].value isa Symbol && (ex.args[1] isa Symbol || ex.args[1] isa PropertyName)

"""
    property_names(ex)

Replace each property chain in `ex` by a `PropertyName`.
"""
property_names(ex) = postwalk(x -> is_property_chain(x) ?
    PropertyName(string(x.args[1]) * "." * string(x.args[2].value)) : x, ex)

const UNDERSCORE = r"\\?_"

"""
    render_name(name; role=:variable, snakecase=false, long_symbol_font=nothing,
                convert_unicode=true, safescripts=false)

Render a variable (`role = :variable`) or function (`role = :function`) name.

- `_` separates the base from its subscripts, and subscripts from each other:
  `abc_x_y` → `abc_{x,y}`. With `snakecase = true`, `_` is a literal underscore instead.
- Unicode subscripts always stay subscripts: `kₒₙ` → `k_{o n}`, also with `snakecase`.
- Multi-letter ASCII function names are upright: `rate(x)` → `\\mathrm{rate}(x)`.
- Multi-letter variable names are wrapped in `\\<long_symbol_font>{…}` if it is set.
"""
function render_name(name::AbstractString; role::Symbol=:variable, snakecase=false,
                     long_symbol_font=nothing, convert_unicode=true, safescripts=false, kwargs...)
    (isnothing(long_symbol_font) || (long_symbol_font isa Union{AbstractString,Symbol} && !isempty(string(long_symbol_font)))) || throw(ArgumentError(
        "`long_symbol_font` must be `nothing` or the name of a LaTeX command such as \"mathrm\". Got $(repr(long_symbol_font))"))
    if role == :variable
        sym = Symbol(name)
        haskey(special_symbols, sym) && return finish_name(special_symbols[sym], convert_unicode, safescripts)
    end

    if snakecase
        # The whole name is the base; only unicode subscripts are scripts
        base, tail = split_unicode_tail(name)
        base = join(split(base, UNDERSCORE), "\\_")
        return finish_name(style_base(base, role, long_symbol_font) * tail, convert_unicode, safescripts)
    end

    parts = split(name, UNDERSCORE)
    base, tail = split_unicode_tail(parts[1])
    styled = style_base(base, role, long_symbol_font)
    subs = parts[2:end]
    isempty(subs) && return finish_name(styled * tail, convert_unicode, safescripts)
    # Unicode subscripts on the base share the slot with the `_` subscripts (#357):
    # adjacent unicode subscripts are space-separated, `_` is an explicit separator (comma).
    _, unicode_subs = split_trailing_unicode_subscripts(parts[1])
    # Empty parts (`x__y`, `x_`) are not separators: keep them literal, as before 0.17
    sub = any(isempty, subs) ? join(subs, "\\_") : join(subs, ",")
    isempty(unicode_subs) || (sub = join(unicode_subs, " ") * "," * sub)
    return finish_name("$(styled)_{$sub}", convert_unicode, safescripts)
end
render_name(sym::Symbol; kwargs...) = render_name(string(sym); kwargs...)
render_name(p::PropertyName; kwargs...) = render_name(p.name; kwargs...)

finish_name(str, convert_unicode, safescripts) =
    LaTeXString(convert_unicode ? unicode2latex(String(str); safescripts=safescripts) : String(str))

# Split trailing unicode subscript characters off, keeping them as source text: "rate₁₂" → ("rate", "₁₂")
function split_unicode_tail(str::AbstractString)
    base, subs = split_trailing_unicode_subscripts(str)
    isempty(subs) && return String(str), ""
    return String(base), String(str[nextind(str, lastindex(base)):end])
end

function style_base(base::AbstractString, role::Symbol, long_symbol_font)
    if role == :function
        # Unicode subscripts inside a snake case name (`rate₁_x`) don't count as letters
        letters = filter(c -> !startswith(get(unicodedict, c, ""), "{_"), base)
        return length(letters) > 1 && isascii(letters) ? "\\mathrm{$base}" : base
    end
    isnothing(long_symbol_font) && return base
    return length(Unicode.graphemes(base)) > 1 ? "\\$(long_symbol_font){$base}" : base
end

"""
    function_name(op; kwargs...)

The rendered name of a called function. A string is a sub-expression that has already
been rendered, such as `e_{10,10}` in `(e[10,10])(x, y)`, and is returned as it is (#331).
"""
function_name(op::Union{Symbol,PropertyName}; kwargs...) = render_name(op; kwargs..., role=:function)
function_name(op::AbstractString; kwargs...) = op
function_name(::LineNumberNode; kwargs...) = ""
function_name(op; kwargs...) = string(op)

"""
    variable_name(x; kwargs...)

The rendered name of an indexed variable, such as `rate` in `rate[2]`.
"""
variable_name(x::Union{Symbol,PropertyName}; kwargs...) = render_name(x; kwargs..., role=:variable)
variable_name(x; kwargs...) = function_name(x; kwargs...)
