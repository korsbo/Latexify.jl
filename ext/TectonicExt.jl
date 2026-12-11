module TectonicExt
import Latexify
isdefined(Base, :get_extension) ? (using tectonic_jll) : (using ..tectonic_jll)

function __init__()
    # No artifact on some platforms; `render` falls back to `lualatex` there.
    tectonic_jll.is_available() || return
    Latexify.TECTONIC_CMD[] = tectonic_jll.tectonic
end
end
