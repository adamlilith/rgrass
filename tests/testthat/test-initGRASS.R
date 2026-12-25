library(testthat)
library(terra)

test_that("testing basic initGRASS", {
  skip_if_not(!is.null(gisBase), "GRASS GIS not found on PATH")
  skip_if(is.null(testdata), "GRASS GIS example dataset is not available")

  # Initialize a temporary GRASS project using the example data
  loc <- initGRASS(
    home = tempdir(),
    gisBase = gisBase,
    gisDbase = testdata$gisDbase,
    location = "nc_basic_spm_grass7",
    mapset = "PERMANENT",
    override = TRUE
  )

  expect_s3_class(loc, "gmeta")
  expect_equal(loc$LOCATION_NAME, "nc_basic_spm_grass7")
  expect_equal(loc$projection, "99")
  expect_equal(crs(loc$proj4, describe = TRUE)$name, "NAD83(HARN) / North Carolina")
})

test_that("testing initialization from SpatRaster", {
  skip_if_not(!is.null(gisBase), "GRASS GIS not found on PATH")

  meuse_grid <- rast(system.file("ex/meuse.tif", package = "terra"))
  loc <- initGRASS(home = tempdir(), gisBase = gisBase, SG = meuse_grid, override = TRUE)
  expect_s3_class(loc, "gmeta")
})

test_that("UTM projects accept data in the same zone", {
  skip_if_not(!is.null(gisBase), "GRASS GIS not found on PATH")

  codes <- list("EPSG:32633" = c("1", "33"), "EPSG:32738" = c("1", "-38"))
  for (crs in names(codes)) {
    grid <- rast(
      nrows = 2, ncols = 3, xmin = 500000, xmax = 500300,
      ymin = 7900000, ymax = 7900200, crs = crs, vals = 1:6
    )
    loc <- initGRASS(
      home = tempdir(), gisBase = gisBase, SG = grid, override = TRUE
    )

    for (wind in c("PERMANENT/DEFAULT_WIND", "PERMANENT/WIND", file.path(loc$MAPSET, "WIND"))) {
      region <- read.dcf(file.path(loc$GISDBASE, loc$LOCATION_NAME, wind))
      expect_identical(unname(region[1, c("proj", "zone")]), codes[[crs]])
    }
    expect_equal(c(loc$n, loc$s, loc$e, loc$w), c(7900200, 7900000, 500300, 500000))
    expect_equal(c(loc$rows, loc$cols), c(2, 3))

    points <- vect(cbind(500150, 7900100), crs = crs, atts = data.frame(id = 1L))
    write_VECT(points, "points", flags = "quiet")
    expect_equal(unname(crds(read_VECT("points"))), cbind(500150, 7900100))

    write_RAST(grid, "grid", flags = "quiet")
    expect_equal(values(read_RAST("grid"))[, 1], 1:6)
  }
})

test_that("a mapset can be used again in the same R session", {
  skip_if_not(!is.null(gisBase), "GRASS GIS not found on PATH")
  skip_on_os("windows") # GRASS does not lock mapsets on Windows

  gisDbase <- withr::local_tempdir()
  start <- function(location, mapset, SG = NULL, ...) {
    initGRASS(
      home = tempdir(), gisBase = gisBase, SG = SG, gisDbase = gisDbase,
      location = location, mapset = mapset, override = TRUE, ...
    )
  }
  lockfile <- file.path(gisDbase, "first", "user1", ".gislock")
  grid <- rast(nrows = 2, ncols = 2, crs = "EPSG:4326", vals = 1:4)

  start("first", "user1", SG = grid)
  expect_equal(get.GIS_LOCK(), as.character(Sys.getpid()))
  expect_identical(readBin(lockfile, "integer"), Sys.getpid())

  # starting another session removes the lock
  start("second", "user1", SG = grid)
  expect_false(file.exists(lockfile))
  start("first", "PERMANENT", remove_GISRC = TRUE)
  expect_no_error(execGRASS("g.mapset", mapset = "user1", flags = "quiet"))
  expect_true(file.exists(lockfile))

  # so does remove_GISRC(), after which the mapset cannot be identified
  remove_GISRC()
  expect_false(file.exists(lockfile))
})

test_that("testing remove_GISRC", {
  skip_if_not(!is.null(gisBase), "GRASS GIS not found on PATH")
  skip_if(is.null(testdata), "GRASS GIS example dataset is not available")

  loc <- initGRASS(
    home = tempdir(),
    gisBase = gisBase,
    gisDbase = testdata$gisDbase,
    location = "nc_basic_spm_grass7",
    mapset = "PERMANENT",
    remove_GISRC = TRUE,
    pid = 1000,
    override = TRUE
  )

  lockfile <- Sys.getenv("GISRC")
  expect_true(file.exists(lockfile))

  remove_GISRC()
  expect_false(file.exists(lockfile))
})

test_that("testing set/unset.GIS_LOCK", {
  skip_if_not(!is.null(gisBase), "GRASS GIS not found on PATH")
  skip_if_not(Sys.info()["sysname"] == "Linux", "test only works on *nix")
  skip_if(is.null(testdata), "GRASS GIS example dataset is not available")

  loc <- initGRASS(
    home = tempdir(),
    gisBase = gisBase,
    gisDbase = testdata$gisDbase,
    location = "nc_basic_spm_grass7",
    mapset = "PERMANENT",
    remove_GISRC = TRUE,
    override = TRUE
  )

  expect_false(
    file.exists(file.path(testdata$gisDbase, "nc_basic_spm_grass7", "user1", ".gislock"))
  )

  loc <- initGRASS(
    home = tempdir(),
    gisBase = gisBase,
    gisDbase = testdata$gisDbase,
    location = "nc_basic_spm_grass7",
    mapset = "PERMANENT",
    remove_GISRC = TRUE,
    pid = 1000,
    override = TRUE
  )

  # note - shouldn't this be an integer?
  expect_equal(get.GIS_LOCK(), "1000")

  # test setting a lock by switching to mapset
  execGRASS("g.mapset", mapset = "user1")
  expect_true(
    file.exists(file.path(testdata$gisDbase, "nc_basic_spm_grass7", "user1", ".gislock"))
  )

  # changing mapset will cause the lockfile to be removed for current session
  execGRASS("g.mapset", mapset = "PERMANENT")
  expect_false(
    file.exists(file.path(testdata$gisDbase, "nc_basic_spm_grass7", "user1", ".gislock"))
  )

  # test removing the lock
  unset.GIS_LOCK()
  expect_equal(get.GIS_LOCK(), "")

  # test removing the GICRC
  expect_error(
    initGRASS(
      home = tempdir(),
      gisBase = gisBase,
      gisDbase = testdata$gisDbase,
      location = "nc_basic_spm_grass7",
      mapset = "user1",
      override = FALSE
    ),
    regexp = "A GRASS location"
  )

  remove_GISRC()

  expect_no_error(
    initGRASS(
      home = tempdir(),
      gisBase = gisBase,
      gisDbase = testdata$gisDbase,
      location = "nc_basic_spm_grass7",
      mapset = "user1",
      override = FALSE
    )
  )

  unlink(file.path(testdata$gisDbase, "nc_basic_spm_grass7", "user1", ".gislock"))
})
