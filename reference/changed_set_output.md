# Find environment variables changed between two `set` outputs

Find environment variables changed between two `set` outputs

## Usage

``` r
changed_set_output(before, after)
```

## Arguments

- before, after:

  Character vectors of `set` output lines.

## Value

A named character vector of the variables in `after` that are not in
`before` or have a different value. Names are compared without regard to
case, as Windows does.
