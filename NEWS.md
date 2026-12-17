# PatientDesigner 0.1.1

* Timeline resize handles stop at the opposite date, keeping same-day events editable and preventing inverted dates in exports (#25).

# PatientDesigner 0.1.0

* Create and edit synthetic OMOP patient records in a standalone Shiny editor.
* Search for vocabulary concepts, adjust dates on the timeline and link records with `fact_relationship`.
* Import and export JSON and Excel test sets. The editor creates missing folders only when you save.
* Open existing PatientGenerator test sets and optionally generate new records with `PatientGenerator::patientChat`.
