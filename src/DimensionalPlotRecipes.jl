module DimensionalPlotRecipes

using RecipesBase: RecipesBase, @recipe
using LinearAlgebra: norm
import PrecompileTools: @compile_workload, @setup_workload

# Splits a complex matrix to its real and complex parts
# Reals defaults solid, imaginary defaults dashed
# Label defaults are changed to match the real-imaginary reference / indexing
# Method type parameters would recompile the whole recipe for every argument type
@recipe function f(
        x::AbstractArray{<:Real}, y::(Array{Complex{T}} where {T <: Number});
        transformation = :split3D
    )
    if transformation == :split2D
        n = 2size(y, 2)
        linestyle --> _split2D_linestyles(n)
        label --> _split2D_labels(n)
        seriescolor --> _split2D_colors(n)
        retval = (x, _split2D_series(y))
    elseif transformation == :split3D
        ylabel --> "Re(y)"
        zlabel --> "Im(y)"
        retval = (x, _split3D_series(y)...)
    elseif transformation == :modulus
        _y = _modulus(y)
        label --> _modulus_labels(size(_y, 2))
        retval = (x, _y)
    elseif transformation == :modulus2
        _y = _modulus2(y)
        label --> _modulus2_labels(size(_y, 2))
        retval = (x, _y)
    else
        error("Transformation unknown. Please use :split2D, :split3D, :modulus, or :modulus2")
    end
    (retval...,)
end

function _split2D_series(y)
    A = real.(y)
    B = imag.(y)
    return [!iseven(i) ? A[:, i ÷ 2 + 1] : B[:, i ÷ 2] for i in 1:2size(A, 2)]
end
_split2D_linestyles(n) = reshape([!iseven(i) ? :solid : :dash for i in 1:n], 1, n)
_split2D_labels(n) =
    reshape([!iseven(i) ? "Re(y$(i ÷ 2 + 1))" : "Im(y$(i ÷ 2))" for i in 1:n], 1, n)
_split2D_colors(n) = reshape([!iseven(i) ? i ÷ 2 + 1 : i ÷ 2 for i in 1:n], 1, n)
_split3D_series(y) = (real.(y), imag.(y))
_modulus(y) = norm.(y)
_modulus_labels(n) = reshape(["||y$(i)||" for i in 1:n], 1, n)
_modulus2(y) = abs2.(y)
_modulus2_labels(n) = reshape(["|y$(i)|^2" for i in 1:n], 1, n)

@setup_workload begin
    vector = ComplexF64[1 + 2im, 3 + 4im]
    matrix = ComplexF64[1 + 2im 3 + 4im; 5 + 6im 7 + 8im]
    @compile_workload begin
        for y in (vector, matrix)
            n = 2size(y, 2)
            _split2D_series(y)
            _split2D_linestyles(n)
            _split2D_labels(n)
            _split2D_colors(n)
            _split3D_series(y)
            _modulus(y)
            _modulus_labels(size(y, 2))
            _modulus2(y)
            _modulus2_labels(size(y, 2))
        end
    end
end

end # module
