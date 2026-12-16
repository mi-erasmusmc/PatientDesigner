#' Internal helper to locate where patient test sets are stored
#' @noRd
testSetDir <- function(path = NULL, create = FALSE) {
  if (is.null(path)) {
    path <- tryCatch(
      testthat::test_path("testCases"),
      error = function(e) NULL
    )
  }

  if (is.null(path)) {
    local_testthat_dir <- file.path(getwd(), "tests", "testthat", "testCases")
    if (dir.exists(dirname(local_testthat_dir))) {
      path <- local_testthat_dir
    }
  }

  if (is.null(path)) {
    path <- getOption(
      "PatientDesigner.testSetDir",
      getOption("PatientGenerator.testSetDir", getOption("patientGenerator.testSetDir"))
    )
  }

  if (is.null(path)) {
    # Share the default location used by patientChat$save().
    path <- file.path(tools::R_user_dir("PatientGenerator", which = "data"), "testCases")
  }

  if (isTRUE(create) && !dir.exists(path)) {
    dir.create(path, recursive = TRUE, showWarnings = FALSE)
    if (!dir.exists(path)) {
      stop("Could not create test set directory: ", path, call. = FALSE)
    }
  }

  path
}

testSetFiles <- function(path) {
  files <- list.files(testSetDir(path), pattern = "\\.json$", full.names = TRUE)
  basename(files[!dir.exists(files)])
}
