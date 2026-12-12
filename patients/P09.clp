;; P09: 
;; Expect defer_to_urology -> consult_urology; fires A6 U2 U5.
(deffacts P09
    (patient (patient_id_is "P09") (name_is "Lena Fischer"))
    (foley (in_place_is yes) (dwell_days_is 2))
    (retention (retention_is acute) (obstruction_is infectious_or_traumatic) (isc_feasible_is yes))
    (incontinence (incontinent_is no))
    (volume_need (measurement_is hourly))
    (specimen_need (specimen_is none))
    (comfort (dying_comfort_goals_is no) (acute_pain_with_movement_is no))
    (urologic (urology_involved_is yes))
    (stated_reason))
