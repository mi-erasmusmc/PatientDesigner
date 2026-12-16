## First submission

PatientDesigner 0.1.0 moves the interactive editor and vocabulary search
from PatientGenerator into a standalone package. Users can edit synthetic
OMOP records, link events and exchange JSON test sets without installing
a language model client. PatientGenerator is suggested for optional chat.

PatientGenerator 0.2.5 on CRAN still includes the editor. We tested the
transition with a development version of PatientGenerator that deprecates
six functions and forwards calls to PatientDesigner. PatientDesigner needs
to be available first so users can install the replacement.
See https://github.com/OHDSI/PatientGenerator/issues/94.

## Check results

On 16 December 2026, the same source archive passed R CMD check --as-cran
on Ubuntu 24.04 with R 4.6.2 and R-devel (r91103). Both checks reported
0 errors, 0 warnings and 1 NOTE for a new submission.

GitHub Actions checks passed on Linux and Windows with R-release and
R-devel, and on macOS with R-release. These checks excluded the PDF
manual and CRAN incoming checks.

The examples, vignette and tests run without API credentials. Two
TestGenerator integration tests are skipped on CRAN and passed locally.
Spelling and URL checks passed.

## Reverse dependencies

No CRAN packages listed PatientDesigner as a dependency on 16 December 2026.
