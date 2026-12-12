;; P03:
;; Expect appropriate -> place; fires A3 A10 N14.
(deffacts P03
    (patient (patient_id_is "P03") (name_is "Frank Dolan"))
    (foley (in_place_is no) (dwell_days_is 0))
    (retention (retention_is chronic) (obstruction_is noninfectious) (isc_feasible_is yes))
    (incontinence (incontinent_is yes) (cooperative_is no) (severe_wound_is yes) (nurses_can_turn_is no))
    (volume_need (measurement_is none))
    (specimen_need (specimen_is none))
    (comfort (dying_comfort_goals_is yes) (acute_pain_with_movement_is no))
    (urologic)
    (stated_reason))
