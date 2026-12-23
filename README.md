# DimensionalPlotRecipes.jl

[![Build Status](https://github.com/SciML/DimensionalPlotRecipes.jl/actions/workflows/Tests.yml/badge.svg)](https://github.com/SciML/DimensionalPlotRecipes.jl/actions/workflows/Tests.yml)
[![Coverage Status](https://coveralls.io/repos/github/SciML/DimensionalPlotRecipes.jl/badge.svg?branch=master&service=github)](https://coveralls.io/github/SciML/DimensionalPlotRecipes.jl?branch=master)
[![codecov.io](https://codecov.io/gh/SciML/DimensionalPlotRecipes.jl/coverage.svg?branch=master)](https://codecov.io/gh/SciML/DimensionalPlotRecipes.jl?branch=master)

DimensionalPlotRecipes.jl is a recipe library for higher dimensional plotting
with Plots.jl. Current recipes in the package include:

  - Improved complex number support

```julia
# Transformation Options:
# :split3D  - Splits the complex numbers to a (real,real-part,imag-part) plot
# :split2D  - Splits to form separate series for the real and imaginary parts
# :modulus  - Transforms the complex numbers to use their modulus
# :modulus2 - Transforms the complex numbers to use their squared modulus
plot(x::AbstractArray{<:Real},
    y::Array{Complex{<:Number}};
    transformation = :split3D)
```

## Future Support

  - Quaternions
  - Dimensional reduction (PCA,t-sne,etc.)
