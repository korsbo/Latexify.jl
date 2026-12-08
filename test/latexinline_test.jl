using Latexify
using LaTeXStrings

# `t_sub_sub` renders as t_{sub,sub} since 0.17 (0.16: t_{sub\_sub})
test_array = ["x/y * d" :x ; :( (t_sub_sub - x)^(2*p) ) 3//4 ]
@test latexinline.(test_array) == [
    L"$\frac{x}{y} \cdot d$"                          L"$x$"         ;
    L"$\left( t_{sub,sub} - x \right)^{2 \cdot p}$"  L"$\frac{3}{4}$"
    ]

# @test_throws ErrorException latexify("x/y"; bad_kwarg="should error")
