#' List saved JSON test sets
#'
#' @param path Optional directory containing JSON test sets. With `NULL`,
#'   the editor first looks for `testCases` under the project's `tests/testthat`
#'   directory. Outside a test project it tries the `PatientDesigner.testSetDir`,
#'   `PatientGenerator.testSetDir` and `patientGenerator.testSetDir` options
#'   in that order. The fallback is the `testCases` folder in the user data
#'   directory shared with PatientGenerator.
#' @details Listing test sets never creates a directory. Only files ending
#'   in lowercase `.json` in the selected directory are included.
#' @returns A character vector of file names without the final `.json`
#'   extension. A missing or empty directory returns `character(0)`.
#' @examples
#' path <- tempfile()
#' dir.create(path)
#' writeLines('{"person":[]}', file.path(path, "example.json"))
#' getTestSets(path)
#' unlink(path, recursive = TRUE)
#' @export
getTestSets <- function(path = NULL) {
  tools::file_path_sans_ext(testSetFiles(path))
}
