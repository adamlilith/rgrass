# Read the environment set up by an OSGeo4W shell

Runs the same scripts as the OSGeo4W shell and the GRASS start-up batch
file (`o4w_env.bat`, then the GRASS `etc/env.bat`) in a child `cmd.exe`
and reports the variables that they added or changed.

## Usage

``` r
read_osgeo4w_env(osgeo4w_root, gisBase)
```

## Arguments

- osgeo4w_root:

  OSGeo4W root directory.

- gisBase:

  Path to the GRASS installation.

## Value

A named character vector of environment variable values.
