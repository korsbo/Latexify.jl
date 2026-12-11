using Latexify
using Markdown
using Test


#inline
@test latexify(:(x * y); env=:inline, mult_symbol="") == raw"$x y$"

@test latexify(:(x * y); env=:inline, mult_symbol="\\cdot") == raw"$x \cdot y$"

@test latexify(:(x*(y+z)*y*(z+a)*(z+b)); env=:inline, mult_symbol="") ==
raw"$x \left( y + z \right) y \left( z + a \right) \left( z + b \right)$"

@test latexify(:(x*(y+z)*y*(z+a)*(z+b)); env=:inline, mult_symbol="\\cdot") ==
raw"$x \cdot \left( y + z \right) \cdot y \cdot \left( z + a \right) \cdot \left( z + b \right)$"

# raw
@test latexify(:(x * y); env=:raw, mult_symbol="") == raw"x y"

@test latexify(:(x * y); env=:raw, mult_symbol="\\cdot") == raw"x \cdot y"

@test latexify(:(x * (y + z) * y * (z + a) * (z + b)); env=:raw, mult_symbol="") ==
raw"x \left( y + z \right) y \left( z + a \right) \left( z + b \right)"

@test latexify(:(x * (y + z) * y * (z + a) * (z + b)); env=:raw, mult_symbol="\\cdot") ==
raw"x \cdot \left( y + z \right) \cdot y \cdot \left( z + a \right) \cdot \left( z + b \right)"

# array
@test latexify( [:(x*y), :(x*(y+z)*y*(z+a)*(z+b))]; env=:equation, transpose=true, mult_symbol="") == replace(
raw"\begin{equation}
\left[
\begin{array}{cc}
x y & x \left( y + z \right) y \left( z + a \right) \left( z + b \right) \\
\end{array}
\right]
\end{equation}
", "\r\n"=>"\n")

@test latexify( [:(x*y), :(x*(y+z)*y*(z+a)*(z+b))]; env=:equation, transpose=true, mult_symbol="\\cdot") == replace(
raw"\begin{equation}
\left[
\begin{array}{cc}
x \cdot y & x \cdot \left( y + z \right) \cdot y \cdot \left( z + a \right) \cdot \left( z + b \right) \\
\end{array}
\right]
\end{equation}
", "\r\n"=>"\n")




# mdtable
arr = ["x*(y-1)", 1.0, 3*2, :(x-2y), :symb]

@test latexify(arr; env=:mdtable, mult_symbol="") ==
Markdown.md"| $x \left( y - 1 \right)$ |
| ------------------------:|
|                    $1.0$ |
|                      $6$ |
|                $x - 2 y$ |
|                   $symb$ |
"

@test latexify(arr; env=:mdtable, mult_symbol="\\cdot") ==
Markdown.md"| $x \cdot \left( y - 1 \right)$ |
| ------------------------------:|
|                          $1.0$ |
|                            $6$ |
|                $x - 2 \cdot y$ |
|                         $symb$ |
"




# The `cdot` keyword was removed in 0.17 in favor of `mult_symbol`
@test_throws ArgumentError latexify(:(x * y); cdot=false)
@test_throws ArgumentError latexify(:(x * y); cdot=true)
@test_throws ArgumentError latexify(:x; cdot=false)
@test_throws ArgumentError latexraw(:(x * y); cdot=false)
@test_throws ArgumentError set_default(cdot=false)
@test isempty(get_default())
struct CdotRecipeTest end
@latexrecipe function f(::CdotRecipeTest)
    cdot --> false
    return :(x * y)
end
@test_throws ArgumentError latexify(CdotRecipeTest())

# Implicit multiplication keeps a \cdot where a space would change the reading (#304)
@test latexify(:(2x + 2*3); env=:raw, mult_symbol="") == raw"2 x + 2 \cdot 3"
@test latexify(:(x * 2); env=:raw, mult_symbol="") == raw"x \cdot 2"
@test latexify(:(2 * 3^2); env=:raw, mult_symbol="") == raw"2 \cdot 3^{2}"
@test latexify(:(2 * x * 3); env=:raw, mult_symbol="") == raw"2 x \cdot 3"
@test latexify(:(2 * -3); env=:raw, mult_symbol="") == raw"2 \cdot -3"
@test latexify(:(2 * (3/4)); env=:raw, mult_symbol="") == raw"2 \cdot \frac{3}{4}"
@test latexify(:(x * (3/4)); env=:raw, mult_symbol="") == raw"x \frac{3}{4}"
@test latexify(:(2 * sin(x)); env=:raw, mult_symbol="") == raw"2 \sin\left( x \right)"
@test latexify(:(2 * (x + 1)); env=:raw, mult_symbol="") == raw"2 \left( x + 1 \right)"
@test latexify(:(2 * (x/3)); env=:raw, mult_symbol="") == raw"2 \frac{x}{3}"
@test latexify(:(3 * (1/x)); env=:raw, mult_symbol="") == raw"3 \frac{1}{x}"
@test latexify(:(2 * ±(1)); env=:raw, mult_symbol="") == raw"2 \cdot \pm 1"
@test latexify(:(2 * 3); env=:raw, mult_symbol="", fmt=SiunitxNumberFormatter()) == raw"\num{2} \cdot \num{3}"
@test latexify(:(2 * (3/4)); env=:raw, mult_symbol="", fmt=SiunitxNumberFormatter()) == raw"\num{2} \cdot \frac{\num{3}}{\num{4}}"
@test latexify(:(2x); env=:raw, mult_symbol="", fmt=SiunitxNumberFormatter()) == raw"\num{2} x"
# A product with no factors renders empty for any multiplication symbol
@test latexify(:(*()); env=:raw, mult_symbol="") == ""
@test latexify(:(*()); env=:raw) == ""
