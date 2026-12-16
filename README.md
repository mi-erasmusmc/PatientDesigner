
# PatientDesigner

Create and edit synthetic OMOP Common Data Model (CDM) test sets in
Shiny. You can add people and clinical events, look up vocabulary
concepts, adjust dates on a D3 timeline, and import or export JSON and
Excel files.

## Launch the editor

From the PatientDesigner repository root, restore the project
dependencies and install the package.

``` r
renv::restore()
install.packages(".", repos = NULL, type = "source")
```

Open the editor in your project.

``` r
library(PatientDesigner)

patientDesigner()
```

The editor opens the first JSON test set in `tests/testthat/testCases`.
Use `path` to work in a different folder and `visibleTables` to choose
which event tables appear initially.

``` r
patientDesigner(
  path = "testCases",
  visibleTables = c("observation_period", "condition_occurrence")
)
```

Use `getTestSets(path = "testCases")` to list saved sets. Outside a test
project, you can set
`options(PatientDesigner.testSetDir = "path/to/testCases")`. The editor
also recognises `PatientGenerator.testSetDir` and shares the default
user data folder with PatientGenerator.

## Generate patients in the chat tab

The optional chat tab uses the PatientGenerator package and an OpenAI
API key. Set `OPENAI_API_KEY` in your user environment and restart R
before launching it.

``` r
# install.packages("PatientGenerator")
PatientDesigner::patientDesigner(includeChat = TRUE)
```

Select a model, enter a prompt and click **Generate Dataset**. Choose
**Load in Designer** to review the records or **Save Chat Dataset** to
write the JSON file.

## Concept search with Hecate

Configure a Hecate server with `HECATE_BASE_URL` and `HECATE_API_KEY` or
use the package option.

``` r
options(PatientDesigner.hecate = list(
  base_url = "https://your-hecate-server/api",
  timeout_ms = 15000,
  api_key = Sys.getenv("HECATE_API_KEY")
))
```

## Prepare a Shiny app for deployment

``` r
PatientDesigner::patientDesigner(
  path = "testCases",
  makePublishable = TRUE,
  publishDir = "PatientDesignerApp"
)
```

This creates an `app.R` launcher, copies the supplied test set folder
and starts the app. Install PatientDesigner on the host. Include
PatientGenerator when enabling the chat tab.

For an example using a saved test set in a unit test, see
`vignette("shiny-integration", package = "PatientDesigner")`.
