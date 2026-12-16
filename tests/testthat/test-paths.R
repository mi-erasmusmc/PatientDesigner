test_that("getTestSets leaves missing and empty directories alone", {
  tmp <- withr::local_tempdir()
  missing <- file.path(tmp, "testCases")

  expect_identical(getTestSets(missing), character())
  expect_false(dir.exists(missing))
  expect_identical(getTestSets(tmp), character())
})

test_that("getTestSets lists only JSON files and removes the final extension", {
  tmp <- withr::local_tempdir()
  file.create(file.path(tmp, c(
    "alpha.json", "patient.v2.json", "case.json.json", "notes.txt",
    "example.json.bak", "notjson", "data.xlsx"
  )))
  dir.create(file.path(tmp, "folder.json"))

  expect_identical(getTestSets(path = tmp), c("alpha", "case.json", "patient.v2"))
})

test_that("default lookup respects project and PatientGenerator paths without creating them", {
  withr::local_dir(withr::local_tempdir())
  withr::local_options(list(
    testthat_interactive = TRUE,
    PatientGenerator.testSetDir = "generator",
    PatientDesigner.testSetDir = "designer"
  ))
  dir.create("generator")
  file.create(file.path("generator", "shared.json"))
  expect_identical(getTestSets(), character())
  expect_false(dir.exists("designer"))

  withr::local_options(list(PatientDesigner.testSetDir = NULL))
  expect_identical(getTestSets(), "shared")

  dir.create(file.path("tests", "testthat"), recursive = TRUE)
  expect_identical(getTestSets(), character())
  expect_false(dir.exists(file.path("tests", "testthat", "testCases")))
})
