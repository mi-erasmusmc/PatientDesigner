
# PatientDesigner

Create and edit synthetic patient records in the OMOP Common Data Model
(CDM) using Shiny. Adjust dates on the D3 timeline, link clinical events
and save reproducible test sets for your analysis. The editor works
without an API key or a language model.

## Install and launch

Install the development version from GitHub.

``` r
# install.packages("remotes")
remotes::install_github("mi-erasmusmc/PatientDesigner", ref = "develop")
```

Open the editor in your project.

``` r
library(PatientDesigner)

patientDesigner()
```

In a package with a `tests/testthat` directory, the editor looks for
`tests/testthat/testCases`. It opens the first JSON file in alphabetical
order or starts empty. Choose **New Test Set** to start a fresh example.
**Save Test Set** creates the folder if needed.

Use `path` to work in a different folder and `visibleTables` to choose
which tables appear initially.

``` r
patientDesigner(
  path = "testCases",
  visibleTables = c("observation_period", "condition_occurrence")
)
```

List the saved JSON files without their final `.json` extension.

``` r
getTestSets(path = "testCases")
```

Outside a test project, set
`options(PatientDesigner.testSetDir = "testCases")` to choose a default
folder. The editor also recognises `PatientGenerator.testSetDir` and
shares the default user data folder with PatientGenerator. Opening the
editor and listing files leave missing folders untouched.

## Edit and exchange records

Use the person table to edit demographics. **Visible tables** controls
which of the following tables appear in the editor.

- `observation_period`, `condition_occurrence` and `drug_exposure`
- `measurement`, `procedure_occurrence`, `observation` and `death`
- `pregnancy` (the pregnancy extension) and `fact_relationship`

Place JSON test sets in the selected folder to open them in the sidebar.
Use **Upload xlsx test data** to import an Excel workbook with one sheet
per CDM table. The editor reports unsupported sheets. Download JSON or
Excel from the sidebar, or save JSON directly to your test folder.

For a reproducible example, run
`vignette("shiny-integration", package = "PatientDesigner")` after
installing with `build_vignettes = TRUE`.

## Moving from PatientGenerator

If you used the editor in PatientGenerator, change the package prefix to
`PatientDesigner::` for these functions. The function names stay the
same.

| Task | Functions in PatientDesigner |
|----|----|
| Edit and list test sets | `patientDesigner()`, `getTestSets()` |
| Search a vocabulary | `hecateClient()`, `hecateSearch()` |
| Embed the search dialog in Shiny | `conceptSearchUI()`, `conceptSearchServer()` |

Keep using `PatientGenerator::patientChat` and
`PatientGenerator::availableModels()` for generation. Existing JSON
files can stay in the same folder. Set
`publishDir = "PatientGeneratorApp"` if your deployment uses the
previous default folder name.

``` r
PatientDesigner::getTestSets(path = "testCases")
PatientDesigner::patientDesigner(path = "testCases")
```

## Optional chat

To generate synthetic records, install PatientGenerator and set
`OPENAI_API_KEY` in your user environment. Restart R before launching
chat.

``` r
# install.packages("PatientGenerator")
PatientDesigner::patientDesigner(includeChat = TRUE)
```

**Load available models** requests the provider’s model list. **Generate
Dataset** sends your prompt to the provider through PatientGenerator.
Use only synthetic information. The chat tab reports configuration and
connection errors. Choose **Load in Designer** to review the result or
**Save Chat Dataset** to write the JSON file.

## Concept search with Hecate

Vocabulary searches send the query to Hecate. When a concept field
changes, the editor can also send the concept ID to look up its label.
The default endpoint is `https://hecate.pantheon-hds.com/api`. To use
your own server, set `HECATE_BASE_URL`, `HECATE_TIMEOUT_MS` and, if
needed, `HECATE_API_KEY`. You can also configure the client in R.

``` r
options(PatientDesigner.hecate = list(
  base_url = "https://your-hecate-server/api",
  timeout_ms = 15000,
  api_key = Sys.getenv("HECATE_API_KEY")
))
```

If a lookup fails, you can still edit and save records. A missing label
can mean the service is unavailable.

## Prepare a Shiny app for deployment

``` r
PatientDesigner::patientDesigner(
  path = "testCases",
  makePublishable = TRUE,
  publishDir = "PatientDesignerApp"
)
```

This creates an `app.R` launcher, copies the entire supplied folder if
it exists and starts the app. Use a folder containing only the synthetic
files you intend to deploy. Install PatientDesigner on the host and
include PatientGenerator if you enable chat.
