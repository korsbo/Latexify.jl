
using Latexify
using Test
using Markdown

str = "2*x^2 - y/c_2"
ex = :(2*x^2 - y/c_2)

desired_output = "2 \\cdot x^{2} - \\frac{y}{c_{2}}"

@test latexify(:(a = [x / y; 3; 4])) == replace(
raw"$a = \left[
\begin{array}{c}
\frac{x}{y} \\
3 \\
4 \\
\end{array}
\right]$", "\r\n"=>"\n")

@test latexify(:(a = [x / y 2 3 4])) == replace(
raw"$a = \left[
\begin{array}{cccc}
\frac{x}{y} & 2 & 3 & 4 \\
\end{array}
\right]$", "\r\n"=>"\n")

@test latexify(:(a = [x / y 2; 3 4])) == replace(
raw"$a = \left[
\begin{array}{cc}
\frac{x}{y} & 2 \\
3 & 4 \\
\end{array}
\right]$", "\r\n"=>"\n")


@test latexraw(str) == latexraw(ex)
@test latexraw(ex) == desired_output

@test latexify(:(u[1, 2]); index = :bracket) == raw"$u\left[1, 2\right]$"
@test latexify(:(u[1, 2]); index = :subscript) == raw"$u_{1,2}$"
@test latexify(:(u[1][1]); index = :bracket) == raw"$u\left[1\right]\left[1\right]$"
@test latexify(:(u[1][1]); index = :subscript) == raw"$\left( u_{1} \right)_{1}$"
@test latexify(:(u_x[1][1]); index=:subscript, snakecase=true) == raw"$\left( u\_x_{1} \right)_{1}$"
@test latexify(:([1 2 3][2]); index=:bracket) == replace(raw"""$\left[
\begin{array}{ccc}
1 & 2 & 3 \\
\end{array}
\right]\left[2\right]$""", "\r\n"=>"\n")
@test latexify(:([1 2 3][2]); index=:subscript) == replace(raw"""$\left[
\begin{array}{ccc}
1 & 2 & 3 \\
\end{array}
\right]_{2}$""", "\r\n"=>"\n")

array_test = [ex, str]
@test all(latexraw.(array_test) .== desired_output)

@test latexraw(:(@__dot__(x / y))) == raw"\frac{x}{y}"
@test latexraw(:(@. x / y)) == raw"\frac{x}{y}"
@test latexraw(:(eps())) == raw"\mathrm{eps}()"

@test latexraw(:y_c_a) == raw"y_{c,a}"  # 0.16: y_{c\_a}
@test latexraw(1.0) == "1.0"
@test latexraw(1.00) == "1.0"
@test latexraw(1) == "1"
@test latexraw(:(log10(x))) == raw"\log_{10}\left( x \right)"
@test latexraw(:(log(x))) == raw"\log\left( x \right)"
@test latexraw(:(slog(x))) == raw"\log\left( x \right)"
@test latexraw(:(sin(x))) == raw"\sin\left( x \right)"
@test latexraw(:(sin(x)^2)) == raw"\sin^{2}\left( x \right)"
@test (@latexify sinpi(x)) == (@latexify sin(π * x))
@test latexraw(:(cospi(x + y))) == latexraw(:(cos(π * (x + y))))
@test latexraw(:(tanpi(x)^2)) == latexraw(:(tan(π * x)^2))
@test latexraw(Expr(:call, sinpi, :x)) == latexraw(:(sin(π * x)))
@test latexraw(:(sinpi(x)); mult_symbol="") == latexraw(:(sin(π * x)); mult_symbol="")
@test latexraw(:(asind(x))) == raw"\mathrm{arcsind}\left( x \right)"
@test latexraw(:(acosd(x)^2)) == raw"\mathrm{arccosd}^{2}\left( x \right)"
@test latexraw(:(asin(x))) == raw"\arcsin\left( x \right)"
@test latexraw(:(asinh(x))) == raw"\mathrm{arcsinh}\left( x \right)"
@test latexraw(:(sinc(x))) == raw"\mathrm{sinc}\left( x \right)"
@test latexraw(:(acos(x))) == raw"\arccos\left( x \right)"
@test latexraw(:(acosh(x))) == raw"\mathrm{arccosh}\left( x \right)"
@test latexraw(:(cosc(x))) == raw"\mathrm{cosc}\left( x \right)"
@test latexraw(:(atan(x))) == raw"\arctan\left( x \right)"
@test latexraw(:(atan2(x))) == raw"\arctan\left( x \right)"
@test latexraw(:(atanh(x))) == raw"\mathrm{arctanh}\left( x \right)"
@test latexraw(:(acot(x))) == raw"\mathrm{arccot}\left( x \right)"
@test latexraw(:(acoth(x))) == raw"\mathrm{arccoth}\left( x \right)"
@test latexraw(:(asec(x))) == raw"\mathrm{arcsec}\left( x \right)"
@test latexraw(:(sech(x))) == raw"\mathrm{sech}\left( x \right)"
@test latexraw(:(asech(x))) == raw"\mathrm{arcsech}\left( x \right)"
@test latexraw(:(acsc(x))) == raw"\mathrm{arccsc}\left( x \right)"
@test latexraw(:(csch(x))) == raw"\mathrm{csch}\left( x \right)"
@test latexraw(:(acsch(x))) == raw"\mathrm{arccsch}\left( x \right)"
@test latexraw(:(x ± y)) == raw"x \pm y"
@test latexraw(:(f(x))) ==  raw"f\left( x \right)"
@test latexraw(:(f_a(x))) == raw"f_{a}\left( x \right)"
@test latexraw(:(fun_a(x))) == raw"\mathrm{fun}_{a}\left( x \right)"
@test latexraw(:(fun_a_b(x))) == raw"\mathrm{fun}_{a,b}\left( x \right)"  # 0.16: \mathrm{fun}_{a\_b}…
@test latexraw(:(fun_ab_c(x))) == raw"\mathrm{fun}_{ab,c}\left( x \right)"  # 0.16: \mathrm{fun}_{ab\_c}…
@test latexraw("x = 4*y") == raw"x = 4 \cdot y"
@test latexraw(:(sqrt(x))) == raw"\sqrt{x}"
@test latexraw(:(ssqrt(x))) == raw"\sqrt{x}"
@test latexraw(:(√(x))) == raw"\sqrt{x}"
@test latexraw(:(√(π + 1))) == raw"\sqrt{\pi + 1}"
@test latexraw(:(cbrt(x))) == raw"\sqrt[3]{x}"
@test latexraw(:(scbrt(x))) == raw"\sqrt[3]{x}"
@test latexraw(:(∛(x))) == raw"\sqrt[3]{x}"
@test latexraw(:(∛(π + 1))) == raw"\sqrt[3]{\pi + 1}"
@test latexraw(:(fourthroot(x))) == raw"\sqrt[4]{x}"
@test latexraw(:(∜(x))) == raw"\sqrt[4]{x}"
@test latexraw(:(∜(π + 1))) == raw"\sqrt[4]{\pi + 1}"
@test latexraw(complex(1,-1)) == raw"1-1\mathit{i}"
@test latexraw(im) == raw"\mathit{i}"
@test latexraw(-im) == raw"-\mathit{i}"
@test latexraw(2im) == raw"2\mathit{i}"
@test latexraw(1//2) == raw"\frac{1}{2}"
@test latexraw(missing) == raw"\textrm{NA}"
@test latexraw("x[2]") == raw"x\left[2\right]"
@test latexraw("x[2, 3]") == raw"x\left[2, 3\right]"
@test latexraw("α") == raw"\alpha"
@test latexraw("α + 1") == raw"\alpha + 1"
@test latexraw("α₁") == raw"\alpha_1"
@test latexraw("γ³") == raw"\gamma^3"
@test_broken latexraw("β₃_hello") == raw"\beta{_3}_{hello}"
@test latexraw("β₃₄") == raw"\beta_{3 4}"
@test latexraw("β₃₄¹⁴") == raw"\beta_{3 4}^{1 4}"
@test latexraw("β₃¹⁴") == raw"\beta_3^{1 4}"
@test latexraw("β¹⁴₃") == raw"\beta^{1 4}_3"
@test latexraw("β¹⁴") == raw"\beta^{1 4}"
@test latexraw("β⁴") == raw"\beta^4"
@test latexraw("Aᵢⱼᵝᵞ") == raw"A_{i j}^{\beta \gamma}"
@test latexraw("Aᵪₒ¹²") == raw"A_{\chi o}^{1 2}"
@test latexraw(Inf) == raw"\infty"
@test latexraw(:Inf) == raw"\infty"
@test latexraw("Inf") == raw"\infty"
@test latexraw(-Inf) == raw"-\infty"
@test latexraw(:($(3+4im)*a)) == raw"\left( 3+4\mathit{i} \right) \cdot a"
@test latexraw(:(a*$(3+4im))) == raw"a \cdot \left( 3+4\mathit{i} \right)"
@test latexraw(:(abs(x))) == raw"\left|x\right|"
@test latexraw(:(abs2(x))) == raw"\left|x\right|^{2}"
@test latexraw(:(norm(x))) == raw"\left\|x\right\|"
@test latexraw(:(norm(x, 1.5))) == raw"\left\|x\right\|_{1.5}"
@test latexraw(:(ceil(x))) == raw"\left\lceil x\right\rceil "
@test latexraw(:(ceil(Int64, x))) == raw"\left\lceil x\right\rceil "
@test latexraw(:(floor(x))) == raw"\left\lfloor x\right\rfloor "
@test latexraw(:(floor(Int64, x))) == raw"\left\lfloor x\right\rfloor "
@test latexraw(:(round(x))) == raw"\left\lfloor x\right\rceil "
@test latexraw(:(round(Int64, x))) == raw"\left\lfloor x\right\rceil "
@test latexraw(:(1*(1 .+ 1))) == raw"1 \cdot \left( 1 + 1 \right)"
@test latexraw(:(1*(1 .- 1))) == raw"1 \cdot \left( 1 - 1 \right)"
@test latexraw(:(1-(1 .+ 1))) == raw"1 - \left( 1 + 1 \right)"
@test latexraw(:(1-(1 .- 1))) == raw"1 - \left( 1 - 1 \right)"
@test latexraw(:(-1*1)) == raw"-1 \cdot 1"
@test latexraw(:(-x*y)) == raw" - x \cdot y"

@test latexraw(:(sum(x_n))) == raw"\sum x_{n}"
@test latexraw(:(sum(x_n for n in _))) == raw"\sum_{n} x_{n}"
@test latexraw(:(sum(x_n for n in :))) == raw"\sum_{n} x_{n}"
@test latexraw(:(sum(x_n for n in N))) == raw"\sum_{n \in N} x_{n}"
@test latexraw(:(sum(x_n for n in n_0:N))) == raw"\sum_{n = n_{0}}^{N} x_{n}"
@test latexraw(:(prod(x_n))) == raw"\prod x_{n}"
@test latexraw(:(prod(x_n for n in _))) == raw"\prod_{n} x_{n}"
@test latexraw(:(prod(x_n for n in :))) == raw"\prod_{n} x_{n}"
@test latexraw(:(prod(x_n for n in N))) == raw"\prod_{n \in N} x_{n}"
@test latexraw(:(prod(x_n for n in n_0:N))) == raw"\prod_{n = n_{0}}^{N} x_{n}"

@test latexraw(:(binomial(13, 27))) == raw"\binom{13}{27}"

@test latexraw("Aᵢᵏ"; safescripts=true) == raw"A{_i}{^k}"
@test latexraw("Aᵢⱼᵏˡ"; safescripts=true) == raw"A{_{i j}}{^{k l}}"
@test latexraw("hello_world"; snakecase=true) == raw"hello\_world"

@test latexify(:((-1) ^ 2)) == replace(
raw"$\left( -1 \right)^{2}$", "\r\n"=>"\n")
@test latexify(:($(1 + 2im) ^ 2)) == replace(
raw"$\left( 1+2\mathit{i} \right)^{2}$", "\r\n"=>"\n")
@test latexify(:($(3 // 2) ^ 2)) == replace(
raw"$\left( \frac{3}{2} \right)^{2}$", "\r\n"=>"\n")

### Test broadcasting
@test latexraw(:(fun.((a, b)))) == raw"\mathrm{fun}\left( a, b \right)"

### Test field/property extraction
@test latexraw(:(Foo.foo)) == raw"Foo.foo"
@test latexraw(:(Foo.fun(a, b))) == raw"\mathrm{Foo.fun}\left( a, b \right)"

### Test combined broadcasting and field extraction
@test latexraw(:(Foo.fun.((a, b)))) == raw"\mathrm{Foo.fun}\left( a, b \right)"


### Test for correct signs in nested sums/differences.
@test latexraw("-(-1)") == raw" + 1"
@test latexraw("+(-1)") == raw"-1"
@test latexraw("-(+1)") == raw" - 1"
@test latexraw("-(1+1)") == raw" - \left( 1 + 1 \right)"
@test latexraw("1-(-2)") == raw"1 + 2"
@test latexraw("1 + (-(2))") == raw"1 - 2"
@test latexraw("1 + (-2 -3 -4)") == raw"1 -2 - 3 - 4"
@test latexraw("1 - 2 - (- 3 - 4)") == raw"1 - 2 - \left(  - 3 - 4 \right)"
@test latexraw("1 - 2 - (- 3 -(2) + 4)") == raw"1 - 2 - \left(  - 3 - 2 + 4 \right)"
@test latexraw("1 - 2 - (- 3 -(2 - 8) + 4)") == raw"1 - 2 - \left(  - 3 - \left( 2 - 8 \right) + 4 \right)"
@test latexraw(:(-$(3+5im))) == raw" - \left( 3+5\mathit{i} \right)"
@test latexraw(:($(3+4im)-$(3+5im))) == raw"3+4\mathit{i} - \left( 3+5\mathit{i} \right)"

# @test_throws ErrorException latexify("x/y"; env=:raw, bad_kwarg="should error")


@test latexraw(:(a .< b .<= c < d <= e > f <= g .<= h .< i == j .== k != l .!= m)) ==
raw"a < b \leq c < d \leq e > f \leq g \leq h < i = j = k \neq l \neq m"
@test latexraw(:(3 * (a .< b .<= c < d <= e > f <= g .<= h .< i == j .== k != l .!= m))) ==
raw"3 \cdot \left( a < b \leq c < d \leq e > f \leq g \leq h < i = j = k \neq l \neq m \right)"

@test latexraw(:(2+3 : b)) == raw"2 + 3 \mathrel{\ldotp\mkern-2.5mu\ldotp} b"
@test latexraw(:(a:3*4)) == raw"a \mathrel{\ldotp\mkern-2.5mu\ldotp} 3 \cdot 4"

#### Test the imaginary_unit keyword option
@test latexraw(5im; imaginary_unit="\\textit{i}") == raw"5\textit{i}"

#### Test the fmt keyword option
@test latexify([32894823 1.232212 :P_1; :(x / y) 1.0e10 1289.1]; env=:align, fmt="%.2e") == replace(
raw"\begin{align}
3.29e+07 &= 1.23e+00 &= P_{1} \\
\frac{x}{y} &= 1.00e+10 &= 1.29e+03
\end{align}
", "\r\n"=>"\n")

@test latexify([32894823 1.232212 :P_1; :(x / y) 1.0e10 1289.1]; env=:equation, fmt="%.2e") == replace(
raw"\begin{equation}
\left[
\begin{array}{ccc}
3.29e+07 & 1.23e+00 & P_{1} \\
\frac{x}{y} & 1.00e+10 & 1.29e+03 \\
\end{array}
\right]
\end{equation}
", "\r\n"=>"\n")


@test latexify([32894823 1.232212 :P_1; :(x / y) 1.0e10 1289.1]; env=:table, fmt="%.2e") == replace(
raw"\begin{tabular}{ccc}
$3.29e+07$ & $1.23e+00$ & $P_{1}$\\
$\frac{x}{y}$ & $1.00e+10$ & $1.29e+03$\\
\end{tabular}
", "\r\n"=>"\n")


@test latexify([32894823 1.232212 :P_1; :(x / y) 1.0e10 1289.1]; env=:mdtable, fmt="%.2e") ==
Markdown.md"|    $3.29e+07$ | $1.23e+00$ |    $P_{1}$ |
| -------------:| ----------:| ----------:|
| $\frac{x}{y}$ | $1.00e+10$ | $1.29e+03$ |
"

@test latexify(1234.2234; env=:inline, fmt="%.2e") ==
raw"$1.23e+03$"

@test latexify(1234.2234; env=:raw, fmt="%.2e") ==
raw"1.23e+03"


test_functions = [:sinh, :alpha, :Theta, :cosc, :acoth, :acot, :asech, :lambda,
                  :asinh, :sinc, :eta, :kappa, :nu, :asin, :epsilon, :sigma,
                  :upsilon, :phi, :tanh, :iota, :Psi, :acosh, :log, :zeta, :mu,
                  :csc, :xi, :tau, :beta, :Lambda, :Xi, :Phi, :acsc, :atan,
                  :sech, :atanh, :gamma, :Delta, :rho, :sec, :log10, :delta,
                  :pi, :cot, :log2, :cos, :Omega, :psi, :atan2, :Gamma, :cosh,
                  :acos, :Pi, :Upsilon, :omega, :coth, :chi, :tan, :csch,
                  :acsch, :theta, :asec, :Sigma, :sin]


@test latexify(["3*$(func)(x)^2/4 -1" for func = test_functions]) == replace(
raw"\begin{equation}
\left[
\begin{array}{c}
\frac{3 \cdot \sinh^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \alpha\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Theta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \mathrm{cosc}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{arccoth}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{arccot}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{arcsech}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \lambda\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \mathrm{arcsinh}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{sinc}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \eta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \kappa\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \nu\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \arcsin^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \epsilon\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \sigma\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \upsilon\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \phi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \tanh^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \iota\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Psi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \mathrm{arccosh}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \log\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \zeta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \mu\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \csc^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \xi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \tau\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \beta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Lambda\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Xi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Phi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \mathrm{arccsc}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \arctan^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{sech}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{arctanh}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \Gamma\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Delta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \rho\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \sec^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \log_{10}\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \delta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \pi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \cot^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \log_{2}\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \cos^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \Omega\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \psi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \arctan^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \Gamma\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \cosh^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \arccos^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \Pi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \Upsilon\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \left( \omega\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \coth^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \chi\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \tan^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{csch}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \mathrm{arccsch}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \theta\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \mathrm{arcsec}^{2}\left( x \right)}{4} - 1 \\
\frac{3 \cdot \left( \Sigma\left( x \right) \right)^{2}}{4} - 1 \\
\frac{3 \cdot \sin^{2}\left( x \right)}{4} - 1 \\
\end{array}
\right]
\end{equation}
", "\r\n"=>"\n")

## Test Expr containing function (note function vs symbol)
@test latexraw(Expr(:call, sin, 3)) == latexraw(Expr(:call, :sin, 3)) == raw"\sin\left( 3 \right)"
@test latexraw(cos) == latexraw(:cos) == raw"\cos"

## Test logical operators
@test latexraw(:(x && y)) == "x \\wedge y"
@test latexraw(:(x || y)) == "x \\vee y"
@test latexraw(:(x || !y)) == "x \\vee \\neg y"

## Test anonymous function
@test latexraw(:(x -> x^2)) == "x \\mapsto x^{2}"
@test latexraw(:(f(p) = x -> p*x)) == "f\\left( p \\right) = x \\mapsto p \\cdot x"

## Test {cases} enviroment
@test latexraw(:(R(p,e,d) = e ? 0 : log(p) - d)) == replace(
raw"R\left( p, e, d \right) = \begin{cases}
0 & \text{if } e\\
\log\left( p \right) - d & \text{otherwise}
\end{cases}", "\r\n"=>"\n")

@test latexraw(:(R(p,e,d,t) = if (t && e); 0 elseif (t && !e); d else log(p) end)) == replace(
raw"R\left( p, e, d, t \right) = \begin{cases}
0 & \text{if } t \wedge e\\
d & \text{if } t \wedge \neg e\\
\log\left( p \right) & \text{otherwise}
\end{cases}", "\r\n"=>"\n")

@test latexraw(:(function reward(p,e,d,t)
    if t && e
        return 0
    elseif t && !e
        return -1d
    elseif 2t && e
        return -2d
    elseif 3t && e
        return -3d
    else
        return log(p)
    end
end)) == replace(
raw"\mathrm{reward}\left( p, e, d, t \right) = \begin{cases}
0 & \text{if } t \wedge e\\
-1 \cdot d & \text{if } t \wedge \neg e\\
-2 \cdot d & \text{if } 2 \cdot t \wedge e\\
-3 \cdot d & \text{if } 3 \cdot t \wedge e\\
\log\left( p \right) & \text{otherwise}
\end{cases}", "\r\n"=>"\n")

# Test infix comparison operators
@testset "Infix" begin
    @test latexraw(:(x ⊊ y)) == raw"x \subsetneq y"
    @test latexraw(:(x .⊆ y)) == raw"x \subseteq y"
    @test latexraw(:(x .∌ y)) == raw"x \not\ni y"
    @test latexraw(:(x .>= y)) == raw"x \geq y"
    @test latexraw(:(x .== y)) == raw"x = y"
    @test latexraw(:(issubset(x, y))) == raw"x \subseteq y"
    @test latexraw(:(x .∉ y)) == raw"x \notin y"
    @test latexraw(:(x < y)) == raw"x < y"
    @test latexraw(:(x !== y)) == raw"x \not\equiv y"
    @test latexraw(:(x ≈ y)) == raw"x \approx y"
    @test latexraw(:(x .⊅ y)) == raw"x \not\supset y"
    @test latexraw(:(x ≥ y)) == raw"x \geq y"
    @test latexraw(:(x >= y)) == raw"x \geq y"
    @test latexraw(:(x .∈ y)) == raw"x \in y"
    @test latexraw(:(x > y)) == raw"x > y"
    @test latexraw(:(x <= y)) == raw"x \leq y"
    @test latexraw(:(x .⊊ y)) == raw"x \subsetneq y"
    @test latexraw(:(x .<= y)) == raw"x \leq y"
    @test latexraw(:(x .≤ y)) == raw"x \leq y"
    @test latexraw(:(x ⊃ y)) == raw"x \supset y"
    @test latexraw(:(x == y)) == raw"x = y"
    @test latexraw(:(x in y)) == raw"x \in y"
    @test latexraw(:(x ≠ y)) == raw"x \neq y"
    @test latexraw(:(x ⊆ y)) == raw"x \subseteq y"
    @test latexraw(:(x .≥ y)) == raw"x \geq y"
    @test latexraw(:(x .< y)) == raw"x < y"
    @test latexraw(:(x != y)) == raw"x \neq y"
    @test latexraw(:(x .!== y)) == raw"x \not\equiv y"
    @test latexraw(:(x === y)) == raw"x \equiv y"
    @test latexraw(:(x ⊅ y)) == raw"x \not\supset y"
    @test latexraw(:(x .∋ y)) == raw"x \ni y"
    @test latexraw(:(x ∉ y)) == raw"x \notin y"
    @test latexraw(:(x .≠ y)) == raw"x \neq y"
    @test latexraw(:(x .!= y)) == raw"x \neq y"
    @test latexraw(:(x ∈ y)) == raw"x \in y"
    @test latexraw(:(x .⊃ y)) == raw"x \supset y"
    @test latexraw(:(x .≈ y)) == raw"x \approx y"
    @test latexraw(:(x ∋ y)) == raw"x \ni y"
    @test latexraw(:(x .> y)) == raw"x > y"
    @test latexraw(:(x .=== y)) == raw"x \equiv y"
    @test latexraw(:(x ≤ y)) == raw"x \leq y"
    @test latexraw(:(x ∌ y)) == raw"x \not\ni y"
    @test latexraw(:(x < 3 + 1)) == raw"x < 3 + 1"
    @test latexraw(:((x < 3) + 1)) == raw"\left( x < 3 \right) + 1"
    #@test latexraw(:(∀(x, y))) == raw"x \forall y"
    @test latexraw(:(a => b)) == raw"a \Rightarrow b"
end

# Attaching a script to something that already carries one (#357, #347)
@test latexify(:(x₁[2]); env=:raw, index=:subscript) == raw"\left( x_1 \right)_{2}"
@test latexify(:(x_1[2]); env=:raw, index=:subscript) == raw"\left( x_{1} \right)_{2}"
@test latexify(:(x_1[2]); env=:raw, index=:subscript, snakecase=true) == raw"x\_1_{2}"
@test latexify(:(x₁[2]); env=:raw) == raw"x_1\left[2\right]"
@test latexify(:(x²^2); env=:raw) == raw"\left( x^2 \right)^{2}"
@test latexify(:(x₁^2); env=:raw) == raw"x_1^{2}"
@test latexify(:($(1e6)^(1/5)); env=:raw, fmt=FancyNumberFormatter(5)) == raw"\left( 1 \cdot 10^{6} \right)^{\frac{1}{5}}"
@test latexify(:(2^3); env=:raw) == raw"2^{3}"
# A unicode subscript and an underscore subscript within one symbol share the slot (#357)
@test latexify(:(θ₁_max); env=:raw) == raw"\theta_{1,max}"
@test latexify(:(x₁₂_a); env=:raw) == raw"x_{1 2,a}"
@test latexify(:(f₁_a(x)); env=:raw) == raw"f_{1,a}\left( x \right)"
@test latexify(:(θ₁_max[2]); env=:raw, index=:subscript) == raw"\left( \theta_{1,max} \right)_{2}"
@test latexify(:(θ₁_max); env=:raw, snakecase=true) == raw"\theta_1\_max"
@test latexify(:(x₁₂); env=:raw) == raw"x_{1 2}"
@test latexify(:abc_x_y; env=:raw) == raw"abc_{x,y}"  # 0.16: abc_{x\_y}

# Names and subscripts (#332, 0.17). Each test set states one rule; `# 0.16:` marks
# an output that changed in 0.17 and gives the old output.
r(ex; kw...) = latexify(ex; env=:raw, kw...)

@testset "names: `_` starts a subscript, further `_` separate subscripts with a comma" begin
    @test r(:k_on) == raw"k_{on}"
    @test r(:(x_1_2)) == raw"x_{1,2}"                                     # 0.16: x_{1\_2}
    @test r(:(rate_x_y[2]); index=:subscript) == raw"\left( rate_{x,y} \right)_{2}"  # 0.16: \left( \mathrm{rate}_{x\_y} \right)_{2}
    # with unicode subscripts on the base (since 0.16.17): space between adjacent ones, comma before `_` parts
    @test r(:(θ₁_max)) == raw"\theta_{1,max}"
    @test r(:(x₁₂)) == raw"x_{1 2}"
end

@testset "names: `snakecase` escapes `_`; unicode subscripts stay subscripts (#331)" begin
    @test r(:(a_b); snakecase=true) == raw"a\_b"
    @test r(:(a₁); snakecase=true) == raw"a_1"
    # phrase-like names keep a real subscript by writing it in unicode
    @test r(:(is_a_variableₘₐₓ); snakecase=true) == raw"is\_a\_variable_{m a x}"
    # an indexed and then called name is rendered once, and not escaped again
    @test r(:((e[10, 10])(x, y)); index=:subscript, safescripts=true, snakecase=true) ==
        raw"e_{10,10}\left( x, y \right)"                                  # 0.16: e\_{10,10}\left( x, y \right)
    @test r(:((e[10, 10])(x, y)); index=:subscript, safescripts=true) ==
        raw"e_{10,10}\left( x, y \right)"                                  # 0.16: e_{{10,10}}\left( x, y \right)
    @test r(:(e[10, 10]); index=:subscript, safescripts=true, snakecase=true) == raw"e_{10,10}"
end

@testset "names: a property chain is part of the name (#336)" begin
    @test r(:(x.y)) == raw"x.y"
    @test r(:(A.μ)) == raw"A.\mu"
    @test r(:(x.y_1)) == raw"x.y_{1}"                                     # 0.16: x.y_1
    @test r(:(x.y_12)) == raw"x.y_{12}"                                   # 0.16: x.y_12 (read as x.y₁2)
    @test r(:(x.y₁)) == raw"x.y_1"
    @test r(:(a.b.c_d)) == raw"a.b.c_{d}"                                 # 0.16: a.b.c_d
    @test r("R_top.d") == raw"R_{top.d}"                                  # 0.16: R_top.d
    @test r(:(x.y_1 + 1)) == raw"x.y_{1} + 1"                             # 0.16: x.y_1 + 1
    @test r(:(x.y[2]); index=:subscript) == raw"x.y_{2}"                  # 0.16: \mathrm{x.y}_{2}
    @test r(:(x.y_1[2]); index=:subscript) == raw"\left( x.y_{1} \right)_{2}"  # 0.16: \mathrm{x.y}_{1}_{2}
    @test r(:(f.g(x))) == raw"\mathrm{f.g}\left( x \right)"
end

@testset "names: called names longer than one letter are upright; indexed names are variables" begin
    @test r(:(f(x))) == raw"f\left( x \right)"
    @test r(:(f_max(x))) == raw"f_{max}\left( x \right)"
    @test r(:(rate(x))) == raw"\mathrm{rate}\left( x \right)"
    @test r(:(f ∘ rate)) == raw"f \circ \mathrm{rate}"
    @test r(:(rate₁(x))) == raw"\mathrm{rate}_1\left( x \right)"         # 0.16: rate_1\left( x \right)
    @test r(:(f'(x))) == raw"f'\left( x \right)"                          # 0.16: \mathrm{f'}\left( x \right)
    @test r(:(ab_cd(x)); snakecase=true) == raw"\mathrm{ab\_cd}\left( x \right)"  # 0.16: ab\_cd\left( x \right)
    @test r(:(time_to_peakₘₐₓ(x)); snakecase=true) ==
        raw"\mathrm{time\_to\_peak}_{m a x}\left( x \right)"              # 0.16: time\_to\_peak_{m a x}\left( x \right)
    @test r(:(rate[2]); index=:subscript) == raw"rate_{2}"                # 0.16: \mathrm{rate}_{2}
    @test r(:(rate[2])) == raw"rate\left[2\right]"                        # 0.16: \mathrm{rate}\left[2\right]
end

@testset "names: `long_symbol_font` sets the font of variable names longer than one character" begin
    @test r(:rate) == raw"rate"
    @test r(:rate; long_symbol_font="mathrm") == raw"\mathrm{rate}"
    @test r(:(ATP + ADP); long_symbol_font="mathtt") == raw"\mathtt{ATP} + \mathtt{ADP}"
    @test r(:(rate[2]); index=:subscript, long_symbol_font="mathrm") == raw"\mathrm{rate}_{2}"
    # only the base counts, and a single letter with an accent is one character
    @test r(:k_on; long_symbol_font="mathrm") == raw"k_{on}"
    @test r(:(x̂); long_symbol_font="mathrm") == raw"\hat{x}"
    # under snakecase the whole name is the base
    @test r(:is_a_variable; snakecase=true, long_symbol_font="mathrm") == raw"\mathrm{is\_a\_variable}"
    # function names are not affected: they are always upright
    @test r(:(rate(x)); long_symbol_font="mathtt") == raw"\mathrm{rate}\left( x \right)"
    @test_throws ArgumentError r(:rate; long_symbol_font=true)
    @test_throws ArgumentError r(:rate; long_symbol_font="")
    # like any keyword, it can be set by `set_default` or by a recipe, and works in every environment
    set_default(long_symbol_font="mathrm")
    @test r(:(rate + k)) == raw"\mathrm{rate} + k"
    reset_default()
    @test latexify([:(x.y_1), :(rate_a_b)], [:(rate[2]), :ATP]; env=:align, index=:subscript, long_symbol_font="mathrm") ==
        replace(raw"""\begin{align}
\mathrm{x.y}_{1} &= \mathrm{rate}_{2} \\
\mathrm{rate}_{a,b} &= \mathrm{ATP}
\end{align}
""", "\r\n"=>"\n")
end

struct LongSymbolFontRecipe end
@latexrecipe function f(::LongSymbolFontRecipe)
    long_symbol_font --> "mathrm"
    return :(rate * k)
end
@testset "names: `long_symbol_font` from a recipe" begin
    @test r(LongSymbolFontRecipe()) == raw"\mathrm{rate} \cdot k"
end

@testset "names: edge cases" begin
    # empty `_` parts are kept literally, as in 0.16
    @test r(:(x__y)) == raw"x_{\_y}"
    @test r(:(x_)) == raw"x_{}"
    # a property of an expression gets its subscript braced too
    @test r(:(a[1].y_12)) == raw"a\left[1\right].y_{12}"                  # 0.16: a\left[1\right].y_12
    @test r(:(f(x).y_12)) == raw"f\left( x \right).y_{12}"                # 0.16: f\left( x \right).y_12
    # already rendered LaTeX that ends in a subscript is bracketed when indexed
    @test r(:(a[1].b_2[3]); index=:subscript) == raw"\left( a_{1}.b_{2} \right)_{3}"  # 0.16: a_{{1}.b\_2}_{3}
    @test r(Expr(:ref, "a_1", 2); index=:subscript) == raw"\left( a_1 \right)_{2}"   # 0.16: a_{1}_{2}
    @test r(:(f(x).ab_c[1]); snakecase=true, index=:subscript) == raw"f\left( x \right).ab\_c_{1}"  # an escaped `\_` is no subscript
    # ... and so is LaTeX that ends in a superscript, when raised to a power
    @test r(:(exp.(x)^2)) == raw"\left( e^{x} \right)^{2}"              # 0.16: e^{x}^{2}
    @test r(Expr(:call, :^, "x^2", 2)) == raw"\left( x^2 \right)^{2}"     # 0.16: x^2^{2}
    # a unicode subscript inside a snake case function name doesn't stop it being upright
    @test r(:(rate₁_x(y)); snakecase=true) == raw"\mathrm{rate_1\_x}\left( y \right)"  # 0.16: rate_1\_x\left( y \right)
    # operators in comparison chains are operators, not names
    @test r(:(a .< b .< c); long_symbol_font="mathrm") == raw"a < b < c"
    @test r(:(a .≤ b .≤ c); long_symbol_font="mathrm") == raw"a \leq b \leq c"
    @test r(:(a <: b <: c); long_symbol_font="mathrm") == raw"a <: b <: c"
end


# Function composition as an infix operator (#352)
@test latexify(:((fun1 ∘ fun2)(x)); env=:raw) == raw"\left( \mathrm{fun1} \circ \mathrm{fun2} \right)\left( x \right)"
@test latexify(:(f ∘ g); env=:raw) == raw"f \circ g"
@test latexify(:(f ∘ g ∘ h); env=:raw) == raw"f \circ g \circ h"
@test latexify(:(f ∘ (g ∘ h)); env=:raw) == raw"f \circ \left( g \circ h \right)"
@test latexify(:((f ∘ g)(x, y)); env=:raw) == raw"\left( f \circ g \right)\left( x, y \right)"
@test latexify(:((sin ∘ cos)(x)); env=:raw) == raw"\left( \sin \circ \cos \right)\left( x \right)"
@test latexify(:((f + g)(x)); env=:raw) == raw"\left( f + g \right)\left( x \right)"
@test latexify(:((f .∘ g)(x)); env=:raw) == raw"\left( f \circ g \right)\left( x \right)"
@test latexify(:((f ∘ g)[1]); env=:raw) == raw"\left( f \circ g \right)\left[1\right]"
@test latexify(:((f ∘ g)[1]); env=:raw, index=:subscript) == raw"\left( f \circ g \right)_{1}"
@test latexify(:(a * (f ∘ g)); env=:raw) == raw"a \cdot \left( f \circ g \right)"
@test latexify(:((a * f) ∘ g); env=:raw) == raw"a \cdot f \circ g"
@test latexify(:((f ∘ g)'); env=:raw) == raw"\left( f \circ g \right)'"
@test latexify(:(-(f ∘ g)); env=:raw) == raw" - \left( f \circ g \right)"
@test latexify(:((f_1 ∘ g)(x)); env=:raw) == raw"\left( f_{1} \circ g \right)\left( x \right)"
