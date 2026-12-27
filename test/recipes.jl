using DimensionalPlotRecipes
using Plots

A = rand(5, 2) .+ im .* rand(5, 2)
t = range(0, stop = 1, length = 5)

plot(t, A)

t = range(0, stop = 1, length = 5)
plot(t, A)
plot(t, A, transformation = :split3D)
plot(t, A, transformation = :modulus)
plot(t, A, transformation = :modulus2)

using Test, RecipesBase

@testset "Recipe output" begin
    x = [0.0, 1.0]
    Y = ComplexF64[3 + 4im 5 + 12im; 8 + 6im 7 + 24im]
    recipe(y; kw...) = only(RecipesBase.apply_recipe(Dict{Symbol, Any}(kw), x, y))
    check(data, expected) =
        @test data.args == expected && typeof(data.args) == typeof(expected)

    data = recipe(Y; transformation = :split2D)
    check(data, (x, [[3.0, 8.0], [4.0, 6.0], [5.0, 7.0], [12.0, 24.0]]))
    @test data.plotattributes[:linestyle] == [:solid :dash :solid :dash]
    @test data.plotattributes[:label] == ["Re(y1)" "Im(y1)" "Re(y2)" "Im(y2)"]
    @test data.plotattributes[:seriescolor] == [1 1 2 2]

    data = recipe(Y)
    check(data, (x, [3.0 5.0; 8.0 7.0], [4.0 12.0; 6.0 24.0]))
    @test data.plotattributes[:ylabel] == "Re(y)"
    @test data.plotattributes[:zlabel] == "Im(y)"

    data = recipe(Y; transformation = :modulus)
    check(data, (x, [5.0 13.0; 10.0 25.0]))
    @test data.plotattributes[:label] == ["||y1||" "||y2||"]

    data = recipe(Y; transformation = :modulus2)
    check(data, (x, [25.0 169.0; 100.0 625.0]))
    @test data.plotattributes[:label] == ["|y1|^2" "|y2|^2"]

    data = recipe(ComplexF32[3 + 4im, 8 + 6im]; transformation = :split2D)
    check(data, (x, [Float32[3, 8], Float32[4, 6]]))
    @test data.plotattributes[:label] == ["Re(y1)" "Im(y1)"]

    data = recipe(Y; transformation = :split2D, label = "mine")
    @test data.plotattributes[:label] == "mine"

    @test_throws ErrorException recipe(Y; transformation = :unknown)
end

@testset "Recipe compiles once for all argument types" begin
    code = """
    using DimensionalPlotRecipes, RecipesBase
    RecipesBase.is_key_supported(::Symbol) = true
    for (x, y) in Any[
            ([0.0, 1.0], ComplexF64[1, 2]),
            ([0.0, 1.0], ComplexF64[1 2; 3 4]),
            (Float32[0, 1], ComplexF32[1, 2]),
            (0:1, Complex{Int}[1, 2]),
        ]
        RecipesBase.apply_recipe(Dict{Symbol, Any}(), x, y)
    end
    """
    trace = tempname()
    run(`$(Base.julia_cmd()) --project=$(Base.active_project()) --trace-compile=$trace -e $code`)
    @test count(contains("typeof(RecipesBase.apply_recipe)"), eachline(trace)) == 1
end
