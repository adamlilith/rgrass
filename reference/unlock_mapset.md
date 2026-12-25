# Unlock the active mapset if it was locked by this R process

The GRASS module `g.mapset` locks the mapset that it opens and unlocks
the one that it leaves. Starting another session with
[`initGRASS()`](https://osgeo.github.io/rgrass/reference/initGRASS.md)
does not unlock the mapset that was active, and GRASS would refuse to
return to it while this R process is running. Locks made by other
processes, such as a GRASS shell from which R was started, are kept.

## Usage

``` r
unlock_mapset()
```

## Value

`TRUE` if a lock was removed and `FALSE` otherwise, invisibly.

## Details

The mapset is read from the GISRC file because `g.mapset` does not
update the environment variables that
[`unlink_.gislock()`](https://osgeo.github.io/rgrass/reference/initGRASS.md)
uses.
