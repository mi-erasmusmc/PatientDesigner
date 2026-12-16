new_cdm <- function() {
  getFromNamespace("cdmConstructor", "PatientDesigner")$new()
}

new_cdm_table <- function(type) {
  getFromNamespace("cdmTable", "PatientDesigner")$new(type = type)
}

cdm_table_server <- getFromNamespace("cdmTableServer", "PatientDesigner")
fact_relationship_server <- getFromNamespace("factRelationshipServer", "PatientDesigner")
input_display_label <- getFromNamespace("inputDisplayLabel", "PatientDesigner")
normalize_bar_end_update <- getFromNamespace("normalizeBarEndUpdate", "PatientDesigner")
format_date_columns <- getFromNamespace("formatDateColumns", "PatientDesigner")
update_table_ids_ns <- getFromNamespace("updateTableIdsNs", "PatientDesigner")
hecate_concept_label <- getFromNamespace("hecateConceptLabel", "PatientDesigner")
