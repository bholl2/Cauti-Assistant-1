;; P06:
;; Expect inappropriate -> remove (+ CAUTI note); fires N1 N5 N7 N12.
(deffacts P06
    (patient (patient_id_is "P06") (name_is "Rosa Diaz"))
    (foley (in_place_is yes) (dwell_days_is 3))
    (retention (retention_is none))
    (incontinence (incontinent_is yes) (cooperative_is yes) (severe_wound_is no) (nurses_can_turn_is yes))
    (volume_need (measurement_is daily) (assessable_otherwise_is yes))
    (specimen_need (specimen_is sterile_culture))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is no))
    (urologic)
    (stated_reason (reasons_are uti_symptoms)))
