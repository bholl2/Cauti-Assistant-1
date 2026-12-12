;; P07: 
;; Expect inappropriate -> do_not_place; fires N4 N6 N13.
(deffacts P07
    (patient (patient_id_is "P07") (name_is "Tom Becker"))
    (foley (in_place_is no) (dwell_days_is 0))
    (retention (retention_is none))
    (incontinence (incontinent_is no))
    (volume_need (measurement_is post_void_residual))
    (specimen_need (specimen_is twenty_four_hour) (obtainable_otherwise_is yes))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is no))
    (urologic (difficult_placement_documented_is yes))
    (stated_reason (reasons_are chronic_pain)))
