module GhostscriptExt
import Latexify
isdefined(Base, :get_extension) ? (using Ghostscript_jll) : (using ..Ghostscript_jll)

function __init__()
    # No artifact on some platforms; fall back to the GHOSTSCRIPT env var or PATH there.
    Ghostscript_jll.is_available() || return
    Latexify.GHOSTSCRIPT_CMD[] = Ghostscript_jll.gs
end
end
