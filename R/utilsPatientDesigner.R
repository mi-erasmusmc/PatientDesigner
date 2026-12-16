#' List saved JSON test sets
#'
#' @param path Optional directory containing JSON test sets.
#' If NULL, the package resolves a default path with testthat integration.
#' @returns A character vector of file names without the final `.json`
#'   extension. A missing or empty directory returns `character(0)`.
#' @export
getTestSets <- function(path = NULL) {
  tools::file_path_sans_ext(testSetFiles(path))
}
