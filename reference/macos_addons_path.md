# Get the default GRASS add-ons directory on macOS

GRASS 8.5 moved this directory from `~/Library/GRASS/N.M/Addons` to
`~/Library/GRASS/GRASSN/AddonsN.M`, where N.M is the GRASS version.

## Usage

``` r
macos_addons_path(gv)
```

## Arguments

- gv:

  Cumulative GRASS version strings returned by
  [`grass_version()`](https://osgeo.github.io/rgrass/reference/grass_version.md).

## Value

The path to the directory, which may not exist.
