# Find the OSGeo4W root directory of a GRASS installation

OSGeo4W and the QGIS standalone installer place GRASS in
`<root>/apps/grass/grassXY` and the shell setup script in
`<root>/bin/o4w_env.bat`.

## Usage

``` r
find_osgeo4w_root(gisBase)
```

## Arguments

- gisBase:

  Path to the GRASS installation.

## Value

The root directory, or an empty string if `gisBase` is not part of an
OSGeo4W layout.
