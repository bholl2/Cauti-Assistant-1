;; P01: 
;; Expect appropriate -> place; fires A1 A4 A5 A6 A9 N2 N3.
(deffacts P01
    (patient (patient_id_is "P01") (name_is "Maria Chen"))
    (foley (in_place_is no) (dwell_days_is 0))
    (retention (retention_is acute) (obstruction_is none) (isc_feasible_is yes))
    (incontinence (incontinent_is yes) (cooperative_is yes) (severe_wound_is yes) (nurses_can_turn_is no))
    (volume_need (measurement_is hourly))
    (specimen_need (specimen_is none))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is yes))
    (urologic)
    (stated_reason (reasons_are icu_location fall_prevention)))
