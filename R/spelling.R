# US spellings ----------------------------------------------------------------
#
# Functions that accept US spellings take them through `...`, and call
# apply_us_spellings() first thing, giving it `list(...)` and a named vector
# mapping each US spelling to its UK argument, e.g. `c(color = "colour")`.
#
# It checks that everything in `...` is a US spelling the function knows
# about (suggesting the closest argument name for typos), then assigns each
# US-spelled value to its UK-spelled argument in the calling function.

apply_us_spellings <- function(
  dots,
  spellings,
  env = rlang::caller_env(),
  call = rlang::caller_env()
) {
  valid <- c(
    setdiff(rlang::fn_fmls_names(rlang::caller_fn()), "..."),
    names(spellings)
  )
  check_dots_known(dots, spellings, valid, call)

  for (us in intersect(names(dots), names(spellings))) {
    uk <- spellings[[us]]
    uk_missing <- eval(rlang::call2("missing", rlang::sym(uk)), env)
    if (!uk_missing) {
      monochromeR_stop(
        c(
          "You supplied both {.arg {uk}} and {.arg {us}}.",
          "i" = paste(
            "These are the same argument spelled two ways, so I don't know",
            "which to choose; please use just one."
          )
        ),
        class = "spelling_clash",
        call = call
      )
    }
    assign(uk, dots[[us]], envir = env)
  }

  invisible()
}

# Error if `...` contains unnamed values, or names that aren't US spellings
check_dots_known <- function(dots, spellings, valid, call) {
  dot_names <- rlang::names2(dots)

  n_unnamed <- sum(dot_names == "")
  if (n_unnamed > 0) {
    monochromeR_stop(
      c(
        paste(
          "You supplied {n_unnamed} more value{?s} than there are arguments",
          "in this function."
        ),
        "i" = "Please check the order of your arguments, or name them."
      ),
      class = "unknown_argument",
      call = call
    )
  }

  unknown <- setdiff(dot_names, names(spellings))
  if (length(unknown) > 0) {
    monochromeR_stop(
      c(
        paste0(
          "{cli::qty(length(unknown))}There {?is/are} no argument{?s} ",
          "called {.arg {unknown}}."
        ),
        suggest_arguments(unknown, valid)
      ),
      class = "unknown_argument",
      call = call
    )
  }

  invisible()
}

# "Did you mean ...?" hints for argument names that are close to a valid one
suggest_arguments <- function(unknown, valid, max_distance = 3) {
  hints <- character()
  for (arg in unknown) {
    distances <- utils::adist(arg, valid, ignore.case = TRUE)
    if (min(distances) <= max_distance) {
      hints <- c(
        hints,
        i = cli::format_inline(
          "Did you mean {.arg {valid[which.min(distances)]}}",
          " instead of {.arg {arg}}?"
        )
      )
    }
  }
  # The hints are interpolated again by monochromeR_stop(), so escape any braces
  cli_escape(hints)
}
