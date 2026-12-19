# Apply an OSGeo4W environment to the R session

Sets the variables that the OSGeo4W scripts added or changed. `PATH` is
not replaced, because `o4w_env.bat` resets it to a minimal value that
would break R; instead, the entries inside the OSGeo4W installation are
put in front of the existing ones.

## Usage

``` r
apply_osgeo4w_env(osgeo4w_env)
```

## Arguments

- osgeo4w_env:

  Named character vector returned by
  [`read_osgeo4w_env()`](https://osgeo.github.io/rgrass/reference/read_osgeo4w_env.md).

## Value

The value of `OSGEO4W_ROOT`, invisibly.
