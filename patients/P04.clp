;; P04: 
;; Expect uncertain -> clinical_review (no Foley); fires U3 N10.
(deffacts P04
    (patient (patient_id_is "P04") (name_is "Kevin Shaw"))
    (foley (in_place_is no) (dwell_days_is 0))
    (retention (retention_is none))
    (incontinence (incontinent_is no))
    (volume_need (measurement_is none))
    (specimen_need (specimen_is none))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is no))
    (urologic (chronic_isc_break_request_is yes))
    (stated_reason (reasons_are bed_rest_only)))
