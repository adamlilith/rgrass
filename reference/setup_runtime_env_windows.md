# Set Windows runtime environment variables for GRASS GIS

When R was not started from an OSGeo4W shell but `gisBase` is inside an
OSGeo4W or QGIS installation, the environment of that shell is set up
first with
[`read_osgeo4w_env()`](https://osgeo.github.io/rgrass/reference/read_osgeo4w_env.md)
and
[`apply_osgeo4w_env()`](https://osgeo.github.io/rgrass/reference/apply_osgeo4w_env.md).

## Usage

``` r
setup_runtime_env_windows(gisBase, addon_base = NULL, gv)
```

## Arguments

- gisBase:

  Path to the GRASS installation.

- addon_base:

  Optional path to the GRASS add-ons directory.

- gv:

  Cumulative GRASS version strings returned by
  [`grass_version()`](https://osgeo.github.io/rgrass/reference/grass_version.md).

## Value

The value of `OSGEO4W_ROOT`, invisibly.
