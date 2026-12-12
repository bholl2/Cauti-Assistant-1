;; P05: 
;; Expect uncertain -> clinical_review (Foley in place, + CAUTI note); fires U1 U4 N11.
(deffacts P05
    (patient (patient_id_is "P05") (name_is "Grace Liu"))
    (foley (in_place_is yes) (dwell_days_is 4))
    (retention (retention_is chronic) (obstruction_is none) (isc_feasible_is yes))
    (incontinence (incontinent_is no))
    (volume_need (measurement_is none))
    (specimen_need (specimen_is none))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is no))
    (urologic (patient_reported_isc_difficulty_is yes))
    (stated_reason (reasons_are fecal_incontinence_or_diarrhea)))
