;; P02:
;; Expect appropriate -> continue (+ CAUTI note); fires A2 A7 A8 A11 A12 N8 N9.
(deffacts P02
    (patient (patient_id_is "P02") (name_is "James Okafor"))
    (foley (in_place_is yes) (dwell_days_is 4))
    (retention (retention_is acute) (obstruction_is noninfectious) (isc_feasible_is no))
    (incontinence (incontinent_is no))
    (volume_need (measurement_is daily) (assessable_otherwise_is no))
    (specimen_need (specimen_is twenty_four_hour) (obtainable_otherwise_is no))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is no))
    (urologic (gross_hematuria_clots_is yes))
    (stated_reason (reasons_are patient_request transport)))
