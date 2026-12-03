# define the waldCI class
setClass(
  "waldCI",
  slots = c(
    level = "numeric",
    bounds = "numeric",
    sterr = "numeric"
  )
)
# check waldCI objects have valid calues
setValidity("waldCI", function(object) {

  if (length(object@level) != 1 ||
      !is.finite(object@level) ||
      object@level <= 0 ||
      object@level >= 1) {
    return("level must be a finite number between 0 and 1")
  }

  if (length(object@bounds) != 2) {
    return("bounds must contain two values")
  }

  if (any(!is.finite(object@bounds))) {

     return("Infinite CI not supported")
 }

 if (object@bounds[1] > object@bounds[2]) {
   return("lower bound must be less than upper bound")
 }

 if (length(object@sterr) != 1 ||
     !is.finite(object@sterr)) {
   return("standard error must be finite")
 }

 if (object@sterr <= 0) {
   return("standard error must be positive")
 }

  TRUE
})

# create a waldCI object
  makeCI <- function(level,
                   lb = NULL,
                   ub = NULL,
                   mean = NULL,
                   sterr = NULL) {

 if (!is.numeric(level) ||
     length(level) != 1 ||
     !is.finite(level) ||
     level <= 0 ||
     level >= 1) {
   stop("level must be between 0 and 1")
 }

 use_bounds <- !is.null(lb) || !is.null(ub)

use_stats <- !is.null(mean) || !is.null(sterr)

if (use_bounds && use_stats) {
  stop("Provide either lb/ub or mean/sterr, not both")
}

if (!use_bounds && !use_stats) {
  stop("Provide either lb/ub or mean/sterr")
}

z <- qnorm((1 + level) / 2)

# Create the CI from lower and upper bounds
if (use_bounds) {

    if (is.null(lb) || is.null(ub)) {
      stop("Both lb and ub must be provided")
    }

    if (lb > ub) {
      stop("lb must be less than ub")
    }

    if (!is.finite(lb) || !is.finite(ub)) {
      stop("Infinite CI not supported")
    }

    sterr <- (ub - lb) / (2 * z)

    return(
      new(
        "waldCI",
        level = level,
        bounds = c(lb, ub),
        sterr = sterr
      )
    )
}

# Create the CI from mean and standard error
if (is.null(mean) || is.null(sterr)) {
  stop("Both mean and sterr must be provided")

    }

    if (!is.finite(sterr)) {
      stop("Infinite CI not supported")
    }

    if (sterr <= 0) {
      stop("standard error must be positive")
    }

    lb <- mean - z * sterr
    ub <- mean + z * sterr

    new(
      "waldCI",
      level = level,
      bounds = c(lb, ub),
      sterr = sterr
    )
}

# show method for waldCI objects
setMethod("show", "waldCI", function(object) {

    cat(
      round(object@level * 100),
      "% CI: (",
      object@bounds[1],
      ", ",
      object@bounds[2],
      ")\n",
      sep = ""
    )

  invisible(object)
})

# the lower bound
lb <- function(object) {
  object@bounds[1]
}

# the upper bound
ub <- function(object) {
  object@bounds[2]
}

# the confidence level
level <- function(object) {
  object@level
}

# the standard error
sterr <- function(object) {
  object@sterr
}

# the midpoint of the interval
mean.waldCI <- function(x, ...) {
  mean(x@bounds)
}

# update confidence level
`level<-` <- function(object, value) {

    makeCI(
      level = value,
      mean = mean(object),
      sterr = sterr(object)
    )
}

# update mean
`mean<-` <- function(object, value) {

    makeCI(

        level = level(object),
        mean = value,
        sterr = sterr(object)
    )
}

# update standard error
`sterr<-` <- function(object, value) {

    makeCI(
      level = level(object),
      mean = mean(object),
      sterr = value
    )
}

# update lower bound
`lb<-` <- function(object, value) {

    makeCI(
      level = level(object),
      lb = value,
      ub = ub(object)
    )
}

# update upper bound
`ub<-` <- function(object, value) {

    makeCI(
      level = level(object),
      lb = lb(object),
      ub = value
    )
}

# check whether a value is inside the CI
setGeneric("contains", function(ci, value) {
  standardGeneric("contains")
})

setMethod("contains", "waldCI", function(ci, value) {

    stopifnot(is.numeric(value), length(value) == 1)

  value > lb(ci) & value < ub(ci)
})

# check whether two CIs overlap
setGeneric("overlap", function(ci1, ci2) {
  standardGeneric("overlap")
})

setMethod(
  "overlap",
  signature(ci1 = "waldCI", ci2 = "waldCI"),
  function(ci1, ci2) {

        max(lb(ci1), lb(ci2)) <=
          min(ub(ci1), ub(ci2))
    }
)

setGeneric("as.numeric")

setMethod("as.numeric", "waldCI", function(x) {x@bounds})

# apply a monotonic transformation to a CI
transformCI <- function(ci, fn) {

    stopifnot(is(ci, "waldCI"))
    stopifnot(is.function(fn))

    # check the function over points inside the interval
    x <- seq(lb(ci), ub(ci), length.out = 200)
    y <- fn(x)

    if (!is.numeric(y) ||
        length(y) != length(x) ||
        any(!is.finite(y))) {
      stop("The transformation must return finite numeric values")
    }

    d <- diff(y)

    increasing <- all(d >= -1e-10)
    decreasing <- all(d <= 1e-10)

    if (!increasing && !decreasing) {
      stop("The transformation must be monotonic over the CI")
    }
    new_bounds <- sort(fn(c(lb(ci), ub(ci))))

    makeCI(
      level = level(ci),
      lb = new_bounds[1],
      ub = new_bounds[2]
    )
}
