test_that("patientDesigner exposes configurable path argument", {
  expect_true("path" %in% names(formals(patientDesigner)))
})

test_that("patientDesigner accepts optional default visible tables", {
  expect_null(formals(patientDesigner)$visibleTables)
  expect_no_error(
    patientDesigner(visibleTables = c("observation_period", "condition_occurrence"))
  )
  expect_error(
    patientDesigner(visibleTables = "not_a_table"),
    "unsupported table"
  )
})

test_that("patientDesigner provides a picker for all available Designer tables", {
  table_choices <- getFromNamespace(
    "designerTableChoices",
    "PatientDesigner"
  )()

  expect_setequal(
    unname(table_choices),
    supportedCdmTables()
  )
  expect_false("person" %in% unname(table_choices))
  expect_true("fact_relationship" %in% unname(table_choices))
})

test_that("patientDesigner loads and highlights the first test set", {
  test_set_dir <- withr::local_tempdir()
  dir.create(file.path(test_set_dir, "unused.json"))
  file.create(file.path(test_set_dir, "backup.json.bak"))
  path <- testthat::test_path("testCases", "1_person_1_observation_period.json")
  file.copy(path, file.path(test_set_dir, "first.json"))

  second <- jsonlite::fromJSON(path)
  second$person$year_of_birth <- 1985L
  second$observation_period$observation_period_start_date <- "2012-01-01"
  jsonlite::write_json(second, file.path(test_set_dir, "second.json"), na = "null")

  mock <- shiny::MockShinySession$new()
  fields <- new.env()
  mock$sendInputMessage <- function(inputId, message) {
    fields[[inputId]] <- message$value
  }

  app <- patientDesigner(path = test_set_dir)
  shiny::testServer(app$serverFuncSource(), session = mock, {
    session$flushReact()
    expect_identical(current_files(), c("first.json", "second.json"))
    expect_identical(active_test_set(), "first.json")
    expect_match(
      output$sidebar_file_list$html,
      'class="[^"]*\\bactive\\b[^"]*"[^>]*id="link_first[.]json"'
    )
    expect_equal(cdm$person$data()$person_id, 1L)
    expect_equal(cdm$person$data()$year_of_birth, 1958L)
    expect_equal(
      cdm$observation_period$data()$observation_period_start_date,
      as.Date("2010-02-28")
    )

    # Both files use person 1 and observation period 1.
    session$setInputs(
      "person-person_id" = "1",
      "observation_period-observation_period_id" = "1"
    )
    expect_equal(fields$year_of_birth, "1958")
    expect_equal(fields$observation_period_start_date, "2010-02-28")

    session$setInputs(link_second.json = 1)
    expect_identical(active_test_set(), "second.json")
    expect_equal(fields$year_of_birth, "1985")
    expect_equal(fields$observation_period_start_date, "2012-01-01")
  })
})

test_that("the editor creates the test set directory only on save", {
  test_set_dir <- file.path(withr::local_tempdir(), "nested", "testCases")
  app <- patientDesigner(path = test_set_dir)
  shiny::testServer(app$serverFuncSource(), {
    session$flushReact()
    expect_identical(current_files(), character())
    expect_false(dir.exists(test_set_dir))

    cdm$person$add(year_of_birth = 1970L)
    session$setInputs(save_current = 1)
    expect_false(dir.exists(test_set_dir))
    session$setInputs(new_filename = "patient.v2", confirm_save = 1)
    expect_identical(active_test_set(), "patient.v2.json")
    expect_identical(current_files(), "patient.v2.json")
    saved <- jsonlite::fromJSON(file.path(test_set_dir, "patient.v2.json"))
    expect_equal(saved$person$year_of_birth, 1970L)
  })
})

test_that("a failed save preserves edits and the active test set", {
  test_set_dir <- withr::local_tempdir()
  fixture <- testthat::test_path("testCases", "1_person_1_observation_period.json")
  file.copy(fixture, file.path(test_set_dir, "original.json"))

  mock <- shiny::MockShinySession$new()
  notification <- NULL
  mock$sendNotification <- function(type, message) {
    notification <<- message
  }
  app <- patientDesigner(path = test_set_dir)
  shiny::testServer(app$serverFuncSource(), session = mock, {
    session$flushReact()
    dir.create(file.path(test_set_dir, "blocked.json"))
    cdm$person$update(person_id = 1L, year_of_birth = 1960L)
    session$setInputs(new_filename = "blocked", confirm_save = 1)
    expect_false(session$isClosed())
    expect_identical(notification$type, "error")
    expect_match(notification$html, "blocked.json", fixed = TRUE)
    expect_identical(active_test_set(), "original.json")
    expect_equal(cdm$person$data()$year_of_birth, 1960L)

    session$setInputs(new_filename = "retry", confirm_save = 2)
    expect_identical(active_test_set(), "retry.json")
    expect_true(file.exists(file.path(test_set_dir, "retry.json")))
  })
})

test_that("patientDesigner recovers from a bad first file and preserves edits", {
  test_set_dir <- tempfile("pg_cases_")
  dir.create(test_set_dir)
  path <- testthat::test_path("testCases", "1_person_1_observation_period.json")
  file.copy(path, file.path(test_set_dir, "valid.json"))
  writeLines("{", file.path(test_set_dir, "malformed.json"))

  # Fail on the second table after reading a different person.
  partial <- jsonlite::fromJSON(path)
  partial$person$year_of_birth <- 1985L
  partial$observation_period$observation_period_start_date <- "invalid"
  jsonlite::write_json(partial, file.path(test_set_dir, "partial.json"), na = "null")

  mock <- shiny::MockShinySession$new()
  notification <- NULL
  mock$sendNotification <- function(type, message) {
    notification <<- message
  }

  app <- patientDesigner(path = test_set_dir)
  shiny::testServer(app$serverFuncSource(), session = mock, {
    session$flushReact()
    expect_false(session$isClosed())
    expect_null(active_test_set())
    expect_equal(notification$type, "error")
    expect_match(notification$html, "malformed.json", fixed = TRUE)

    session$setInputs(link_valid.json = 1)
    expect_identical(active_test_set(), "valid.json")
    cdm$person$update(person_id = 1L, year_of_birth = 1960L)
    version <- data_version()
    for (filename in c("malformed.json", "partial.json")) {
      expect_false(load_test_set(filename))
      expect_match(notification$html, filename, fixed = TRUE)
      expect_identical(active_test_set(), "valid.json")
      expect_identical(data_version(), version)
      expect_equal(cdm$person$data()$year_of_birth, 1960L)
      expect_equal(
        cdm$observation_period$data()$observation_period_start_date,
        as.Date("2010-02-28")
      )
    }
  })
})

test_that("a published app respects launch.browser without changing global options", {
  directory <- withr::local_tempdir()
  browser <- function(...) stop("Unexpected browser launch")
  withr::local_options(list(shiny.launch.browser = browser, browser = browser))
  launches <- logical()
  testthat::local_mocked_bindings(
    runApp = function(appDir, launch.browser) {
      expect_true(file.exists(file.path(appDir, "app.R")))
      launches <<- c(launches, launch.browser)
      if (launch.browser) stop("Startup failed")
    },
    .package = "PatientDesigner"
  )

  expect_null(patientDesigner(
    makePublishable = TRUE, publishDir = file.path(directory, "first"),
    launch.browser = FALSE
  ))
  expect_identical(getOption("shiny.launch.browser"), browser)
  expect_error(patientDesigner(
    makePublishable = TRUE, publishDir = file.path(directory, "second"),
    launch.browser = TRUE
  ), "Startup failed")
  expect_identical(launches, c(FALSE, TRUE))
  expect_identical(getOption("shiny.launch.browser"), browser)
})

test_that("dragging a timeline bar updates dates without printing them", {
  test_set_dir <- withr::local_tempdir()
  fixture <- testthat::test_path("testCases", "1_person_1_observation_period.json")
  file.copy(fixture, file.path(test_set_dir, "example.json"))
  app <- patientDesigner(path = test_set_dir)
  shiny::testServer(app$serverFuncSource(), {
    session$flushReact()
    expect_silent(session$setInputs(bar_end = list(
      type = "observation_period", person_id = 1L, event_id = 1L,
      start_date = "2011-01-01", end_date = "2014-12-31"
    )))
    period <- cdm$observation_period$data()
    expect_equal(period$observation_period_start_date, as.Date("2011-01-01"))
    expect_equal(period$observation_period_end_date, as.Date("2014-12-31"))
  })
})

test_that("rejected timeline dates stay out of exports and the next drag succeeds", {
  test_set_dir <- withr::local_tempdir()
  fixture <- testthat::test_path("testCases", "1_person_1_observation_period.json")
  file.copy(fixture, file.path(test_set_dir, "example.json"))
  app <- patientDesigner(path = test_set_dir)
  shiny::testServer(app$serverFuncSource(), {
    session$flushReact()
    original <- list(
      type = "observation_period", person_id = 1L, event_id = 1L,
      start_date = "2010-02-28", end_date = "2015-02-28"
    )
    for (change in list(
      list(end_date = "2010-02-27T00:00:00.000Z"),
      list(start_date = "2015-03-01"),
      list(end_date = "invalid"),
      list(end_date = NULL)
    )) {
      session$setInputs(bar_start = original)
      expect_true(syncing())
      session$setInputs(bar_end = utils::modifyList(original, change))
      expect_false(syncing())
      period <- cdm$observation_period$data()
      expect_equal(period$observation_period_start_date, as.Date(original$start_date))
      expect_equal(period$observation_period_end_date, as.Date(original$end_date))
    }

    json <- jsonlite::fromJSON(cdm$getCdmData())$observation_period
    expect_equal(json$observation_period_start_date, original$start_date)
    expect_equal(json$observation_period_end_date, original$end_date)
    path <- file.path(test_set_dir, "export.xlsx")
    cdm$writeCdmDataXlsx(path)
    sheet <- readxl::read_xlsx(path, sheet = "observation_period")
    expect_equal(as.Date(sheet$observation_period_start_date), as.Date(original$start_date))
    expect_equal(as.Date(sheet$observation_period_end_date), as.Date(original$end_date))

    session$setInputs(bar_start = original)
    session$setInputs(bar_end = utils::modifyList(original, list(end_date = original$start_date)))
    expect_false(syncing())
    period <- cdm$observation_period$data()
    expect_equal(period$observation_period_start_date, as.Date(original$start_date))
    expect_equal(period$observation_period_end_date, as.Date(original$start_date))
  })
})

test_that("patientDesigner can prepare a publishable app directory", {
  prepare_publishable <- getFromNamespace(
    "preparePublishablePatientDesigner",
    "PatientDesigner"
  )

  test_set_dir <- tempfile("pg_cases_")
  publish_dir <- tempfile("pg_publish_")
  dir.create(test_set_dir, recursive = TRUE)
  writeLines("{}", file.path(test_set_dir, "example.json"))

  result <- prepare_publishable(
    path = test_set_dir,
    publishDir = publish_dir,
    overwritePublishDir = FALSE
  )

  expect_equal(result, normalizePath(publish_dir, mustWork = FALSE))
  expect_true(file.exists(file.path(publish_dir, "app.R")))
  expect_true(file.exists(file.path(
    publish_dir,
    basename(test_set_dir),
    "example.json"
  )))

  app_code <- readLines(file.path(publish_dir, "app.R"), warn = FALSE)
  expect_true(any(grepl("PatientDesigner::patientDesigner", app_code)))
  expect_false("library(PatientGenerator)" %in% app_code)
  expect_true(any(grepl(basename(test_set_dir), app_code, fixed = TRUE)))
  app <- source(file.path(publish_dir, "app.R"), local = TRUE, chdir = TRUE)$value
  expect_s3_class(app, "shiny.appobj")

  prepare_publishable(
    path = test_set_dir,
    publishDir = publish_dir,
    overwritePublishDir = TRUE,
    includeChat = TRUE,
    visibleTables = "observation_period"
  )
  app_code <- readLines(file.path(publish_dir, "app.R"))
  expect_true("library(PatientGenerator)" %in% app_code)
  expect_true(any(grepl("includeChat = TRUE", app_code, fixed = TRUE)))
  expect_true(any(grepl('visibleTables = "observation_period"', app_code, fixed = TRUE)))
})

test_that("the editor can reopen and edit JSON saved by PatientGenerator", {
  skip_if_not_installed("PatientGenerator")
  test_set_dir <- file.path(withr::local_tempdir(), "testCases")
  fixture <- testthat::test_path("testCases", "1_person_1_observation_period.json")
  # Skip provider setup and generation, keeping the real JSON and save methods.
  generator <- R6::R6Class(
    "FixtureChat",
    inherit = PatientGenerator::patientChat,
    public = list(
      initialize = function() {},
      prompt = function(prompt) {
        expect_equal(prompt, "One patient")
        self$response <- jsonlite::fromJSON(fixture, simplifyVector = FALSE)
      }
    )
  )$new()
  testthat::local_mocked_bindings(
    availableModels = function() "openai-test",
    patientChat = list(new = function(model, echo) {
      expect_equal(model, "openai-test")
      generator
    }),
    .package = "PatientGenerator"
  )
  app <- patientDesigner(path = test_set_dir, includeChat = TRUE)
  shiny::testServer(app$serverFuncSource(), {
    session$setInputs(chat_model = "openai-test", refresh_chat_models = 1)
    expect_match(chat_status(), "Loaded 1")
    session$setInputs(chat_prompt = "One patient", run_patient_chat = 1)
    expect_match(chat_status(), "Dataset generated")
    expect_false(dir.exists(test_set_dir))
    session$setInputs(chat_save_name = "example.v2.json", save_chat_dataset = 1)
    expect_true(file.exists(file.path(test_set_dir, "example.v2.json")))
    expect_match(chat_status(), "Saved chat dataset")
    expect_identical(getTestSets(test_set_dir), "example.v2")
    session$setInputs(load_chat_dataset = 1)
    expect_match(chat_status(), "Loaded chat dataset")
    expect_equal(cdm$person$data()$year_of_birth, 1958L)
  })

  editor <- patientDesigner(path = test_set_dir)
  shiny::testServer(editor$serverFuncSource(), {
    session$flushReact()
    expect_identical(active_test_set(), "example.v2.json")
    expect_equal(cdm$person$data()$year_of_birth, 1958L)
    cdm$person$update(person_id = 1L, year_of_birth = 1960L)
    session$setInputs(new_filename = "edited", confirm_save = 1)
    edited <- jsonlite::fromJSON(file.path(test_set_dir, "edited.json"))
    expect_equal(edited$person$year_of_birth, 1960L)
    expect_equal(edited$observation_period$person_id, 1L)
  })
})

test_that("chat reports a failed directory creation and keeps the generated data", {
  skip_if_not_installed("PatientGenerator")
  test_set_dir <- file.path(withr::local_tempdir(), "testCases")
  file.create(test_set_dir)
  app <- patientDesigner(path = test_set_dir, includeChat = TRUE)
  shiny::testServer(app$serverFuncSource(), {
    session$flushReact()
    chat_json('{"person":[]}')
    session$setInputs(chat_save_name = "example", save_chat_dataset = 1)
    expect_match(chat_status(), "testCases", fixed = TRUE)
    expect_identical(chat_json(), '{"person":[]}')
    expect_false(session$isClosed())
    expect_identical(current_files(), character())
  })
})
