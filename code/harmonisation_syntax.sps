* =============================================================================
* MPATHs — Data Harmonisation (SPSS Syntax)
* Purpose: Create harmonised IDs, demographics, obstetric vars, and psych scales
* Notes:
* - Assumes variables like M_education, M_marital_status, parity, Mode_of_delivery,
*   Child_sex, birth_weight, GA_birth, STAI/EPDS items, SDQ1–SDQ25, MSPSS items.
* - Adjust names if your dataset uses different ones.
* =============================================================================.

SET UNICODE=ON.

DATASET NAME MPATHs_COST_subset.
DATASET ACTIVATE MPATHs_COST_subset.

* ---------------------------
* IDs and cohort flag
* ---------------------------.
STRING ID_SG3_4 (A5).
VARIABLE LABELS ID_SG3_4 'ID variable with cohort identifier (e.g., d1..dN)'.
COMPUTE ID_SG3_4 = CONCAT('d', LTRIM(STRING($CASENUM, F4.0))).
EXECUTE.

COMPUTE Cohort_SG3_4 = 5.
VARIABLE LABELS Cohort_SG3_4 'Name of the cohort'.
VALUE LABELS Cohort_SG3_4
  1 'DREAM' 2 'Gen2' 3 'KuBiCo' 4 'MONA' 5 'M-PATHs'.

FREQUENCIES Cohort_SG3_4.

* ---------------------------
* Maternal age
* ---------------------------.
VARIABLE LABELS Maternal_age_SG3_4 'Age mother in years'.
FREQUENCIES Maternal_age_SG3_4.
DESCRIPTIVES VARIABLES=Maternal_age_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

* ---------------------------
* Maternal education (3-level and 2-level)
* ---------------------------.
FREQUENCIES M_education.

COMPUTE Maternal_edu_3_SG3_4 = $SYSMIS.
VARIABLE LABELS Maternal_edu_3_SG3_4 'Maternal education: 1=primary, 2=secondary, 3=higher'.
VALUE LABELS Maternal_edu_3_SG3_4
  1 'Primary' 2 'Secondary' 3 'Higher'.

* Primary.
DO IF (M_education = "Primary school certificate").
  COMPUTE Maternal_edu_3_SG3_4 = 1.
END IF.
* Secondary.
DO IF (M_education = "High School Leaving Certificate" OR
       M_education = "Lower middle school diploma").
  COMPUTE Maternal_edu_3_SG3_4 = 2.
END IF.
* Higher (keywords).
DO IF (CHAR.INDEX(M_education, "Bachelor") > 0 OR
       CHAR.INDEX(M_education, "Master")  > 0 OR
       CHAR.INDEX(M_education, "PhD")     > 0 OR
       CHAR.INDEX(M_education, "Postgraduate") > 0).
  COMPUTE Maternal_edu_3_SG3_4 = 3.
END IF.
EXECUTE.

COMPUTE Maternal_edu_2_SG3_4 = $SYSMIS.
VARIABLE LABELS Maternal_edu_2_SG3_4 'Maternal education: 0=no higher, 1=higher'.
VALUE LABELS Maternal_edu_2_SG3_4 0 'No higher' 1 'Higher'.
DO IF (Maternal_edu_3_SG3_4 = 1 OR Maternal_edu_3_SG3_4 = 2).
  COMPUTE Maternal_edu_2_SG3_4 = 0.
ELSE IF (Maternal_edu_3_SG3_4 = 3).
  COMPUTE Maternal_edu_2_SG3_4 = 1.
END IF.
EXECUTE.
FREQUENCIES Maternal_edu_2_SG3_4.

* ---------------------------
* Marital status (0/1)
* ---------------------------.
FREQUENCIES M_marital_status.
COMPUTE Marital_Status_2_SG3_4 = $SYSMIS.
VARIABLE LABELS Marital_Status_2_SG3_4 'Marital status: 0=single, 1=with partner'.
VALUE LABELS Marital_Status_2_SG3_4 0 'single' 1 'with partner'.

DO IF (M_marital_status = "Single" OR M_marital_status = "Divorced" OR M_marital_status = "Separated").
  COMPUTE Marital_Status_2_SG3_4 = 0.
END IF.
DO IF (M_marital_status = "Married" OR M_marital_status = "Cohabiting partner").
  COMPUTE Marital_Status_2_SG3_4 = 1.
END IF.
EXECUTE.
FREQUENCIES Marital_Status_2_SG3_4.

* ---------------------------
* Parity (0 primipara / 1 multipara)
* ---------------------------.
COMPUTE Parity_2_SG3_4 = 0.
IF (parity >= 1) Parity_2_SG3_4 = 1.
VARIABLE LABELS Parity_2_SG3_4 'Dichotomous: primipara=0, multipara=1'.
VALUE LABELS Parity_2_SG3_4 0 'primipara' 1 'multipara'.
FREQUENCIES Parity_2_SG3_4.

* ---------------------------
* Birth mode (2-level & 4-level)
* ---------------------------.
COMPUTE Birth_mode_2_SG3_4 = $SYSMIS.
VARIABLE LABELS Birth_mode_2_SG3_4 'Birth mode (0=vaginal, 1=C-section)'.
VALUE LABELS Birth_mode_2_SG3_4 0 'vaginal' 1 'C-section'.

DO IF (Mode_of_delivery = "Assisted vaginal delivery" OR Mode_of_delivery = "Unassisted vaginal delivery").
  COMPUTE Birth_mode_2_SG3_4 = 0.
END IF.
DO IF (Mode_of_delivery = "Emergency C-section" OR Mode_of_delivery = "Planned C-section").
  COMPUTE Birth_mode_2_SG3_4 = 1.
END IF.
EXECUTE.

COMPUTE Birth_mode_4_SG3_4 = $SYSMIS.
VARIABLE LABELS Birth_mode_4_SG3_4 'Birth mode (1 unassisted vag, 2 assisted vag, 3 planned CS, 4 emerg CS)'.
VALUE LABELS Birth_mode_4_SG3_4
  1 'Unassisted vaginal' 2 'Assisted vaginal (vacuum/forceps)' 3 'Planned C-section' 4 'Emergency C-section'.
DO IF Mode_of_delivery = "Unassisted vaginal delivery".
  COMPUTE Birth_mode_4_SG3_4 = 1.
ELSE IF Mode_of_delivery = "Assisted vaginal delivery".
  COMPUTE Birth_mode_4_SG3_4 = 2.
ELSE IF Mode_of_delivery = "Planned C-section".
  COMPUTE Birth_mode_4_SG3_4 = 3.
ELSE IF Mode_of_delivery = "Emergency C-section".
  COMPUTE Birth_mode_4_SG3_4 = 4.
END IF.
EXECUTE.
FREQUENCIES Birth_mode_4_SG3_4.

* ---------------------------
* Child sex (0 male / 1 female)
* ---------------------------.
COMPUTE Child_sex_2_SG3_4 = $SYSMIS.
VARIABLE LABELS Child_sex_2_SG3_4 'Child sex (0=male, 1=female)'.
VALUE LABELS Child_sex_2_SG3_4 0 'male' 1 'female'.
IF (Child_sex = 0) Child_sex_2_SG3_4 = 1.
IF (Child_sex = 1) Child_sex_2_SG3_4 = 0.
EXECUTE.
FREQUENCIES Child_sex_2_SG3_4.

* ---------------------------
* Birth weight & GA at birth
* ---------------------------.
COMPUTE Birth_weight_SG3_4 = birth_weight.
VARIABLE LABELS Birth_weight_SG3_4 'Birth weight (g)'.
FREQUENCIES Birth_weight_SG3_4.
DESCRIPTIVES VARIABLES=Birth_weight_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

COMPUTE Gestational_age_birth_SG3_4 = GA_birth.
VARIABLE LABELS Gestational_age_birth_SG3_4 'GA at birth (weeks)'.
FREQUENCIES Gestational_age_birth_SG3_4.
DESCRIPTIVES VARIABLES=Gestational_age_birth_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

* ---------------------------
* STAI — Prenatal State (20 items), reverse where needed
* ---------------------------.
COMPUTE STAI_S1_SG3_4  = 5 - stai01_t0.
COMPUTE STAI_S2_SG3_4  = 5 - stai02_t0.
COMPUTE STAI_S3_SG3_4  = stai03_t0.
COMPUTE STAI_S4_SG3_4  = stai04_t0.
COMPUTE STAI_S5_SG3_4  = 5 - stai05_t0.
COMPUTE STAI_S6_SG3_4  = stai06_t0.
COMPUTE STAI_S7_SG3_4  = stai07_t0.
COMPUTE STAI_S8_SG3_4  = 5 - stai08_t0.
COMPUTE STAI_S9_SG3_4  = stai09_t0.
COMPUTE STAI_S10_SG3_4 = 5 - stai10_t0.
COMPUTE STAI_S11_SG3_4 = 5 - stai11_t0.
COMPUTE STAI_S12_SG3_4 = stai12_t0.
COMPUTE STAI_S13_SG3_4 = stai13_t0.
COMPUTE STAI_S14_SG3_4 = stai14_t0.
COMPUTE STAI_S15_SG3_4 = 5 - stai15_t0.
COMPUTE STAI_S16_SG3_4 = 5 - stai16_t0.
COMPUTE STAI_S17_SG3_4 = stai17_t0.
COMPUTE STAI_S18_SG3_4 = stai18_t0.
COMPUTE STAI_S19_SG3_4 = 5 - stai19_t0.
COMPUTE STAI_S20_SG3_4 = 5 - stai20_t0.
EXECUTE.

* Count missing items (state).
COUNT MISS_state_SG3_4 = STAI_S1_SG3_4 TO STAI_S20_SG3_4 (MISSING).
FORMATS MISS_state_SG3_4 (F2.0).
VARIABLE LABELS MISS_state_SG3_4 "No. missing STAI-state items".

* If <3 missing, impute missings to 2 (midpoint).
DO IF (MISS_state_SG3_4 < 3).
  RECODE STAI_S1_SG3_4 TO STAI_S20_SG3_4 (1=1) (2=2) (3=3) (4=4) (MISSING=2).
END IF.
EXECUTE.

* Sum score (range 20–80).
COMPUTE STAI_S_SG3_4 =
  STAI_S1_SG3_4 + STAI_S2_SG3_4 + STAI_S3_SG3_4 + STAI_S4_SG3_4 + STAI_S5_SG3_4 +
  STAI_S6_SG3_4 + STAI_S7_SG3_4 + STAI_S8_SG3_4 + STAI_S9_SG3_4 + STAI_S10_SG3_4 +
  STAI_S11_SG3_4 + STAI_S12_SG3_4 + STAI_S13_SG3_4 + STAI_S14_SG3_4 + STAI_S15_SG3_4 +
  STAI_S16_SG3_4 + STAI_S17_SG3_4 + STAI_S18_SG3_4 + STAI_S19_SG3_4 + STAI_S20_SG3_4.
FORMATS STAI_S_SG3_4 (F3.0).
VARIABLE LABELS STAI_S_SG3_4 'STAI State (prenatal), 20–80'.
DESCRIPTIVES VARIABLES=STAI_S_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

* Timing (prenatal anxiety).
COMPUTE Prenatal_anx_time_SG3_4 = GA_t0_43_44.
VARIABLE LABELS Prenatal_anx_time_SG3_4 'Timing of prenatal anxiety (gestational weeks)'.
FREQUENCIES Prenatal_anx_time_SG3_4.

* ---------------------------
* STAI — Postnatal State (same logic)
* ---------------------------.
COMPUTE Post_STAI_S1_SG3_4  = 5 - stai01_t2.
COMPUTE Post_STAI_S2_SG3_4  = 5 - stai02_t2.
COMPUTE Post_STAI_S3_SG3_4  = stai03_t2.
COMPUTE Post_STAI_S4_SG3_4  = stai04_t2.
COMPUTE Post_STAI_S5_SG3_4  = 5 - stai05_t2.
COMPUTE Post_STAI_S6_SG3_4  = stai06_t2.
COMPUTE Post_STAI_S7_SG3_4  = stai07_t2.
COMPUTE Post_STAI_S8_SG3_4  = 5 - stai08_t2.
COMPUTE Post_STAI_S9_SG3_4  = stai09_t2.
COMPUTE Post_STAI_S10_SG3_4 = 5 - stai10_t2.
COMPUTE Post_STAI_S11_SG3_4 = 5 - stai11_t2.
COMPUTE Post_STAI_S12_SG3_4 = stai12_t2.
COMPUTE Post_STAI_S13_SG3_4 = stai13_t2.
COMPUTE Post_STAI_S14_SG3_4 = stai14_t2.
COMPUTE Post_STAI_S15_SG3_4 = 5 - stai15_t2.
COMPUTE Post_STAI_S16_SG3_4 = 5 - stai16_t2.
COMPUTE Post_STAI_S17_SG3_4 = stai17_t2.
COMPUTE Post_STAI_S18_SG3_4 = stai18_t2.
COMPUTE Post_STAI_S19_SG3_4 = 5 - stai19_t2.
COMPUTE Post_STAI_S20_SG3_4 = 5 - stai20_t2.
EXECUTE.

COUNT MISS_state_post_SG3_4 = Post_STAI_S1_SG3_4 TO Post_STAI_S20_SG3_4 (MISSING).
FORMATS MISS_state_post_SG3_4 (F2.0).
VARIABLE LABELS MISS_state_post_SG3_4 "No. missing STAI-state postnatal items".
DO IF (MISS_state_post_SG3_4 < 3).
  RECODE Post_STAI_S1_SG3_4 TO Post_STAI_S20_SG3_4 (1=1) (2=2) (3=3) (4=4) (MISSING=2).
END IF.
EXECUTE.

COMPUTE Post_STAI_S_SG3_4 =
  Post_STAI_S1_SG3_4 + Post_STAI_S2_SG3_4 + Post_STAI_S3_SG3_4 + Post_STAI_S4_SG3_4 +
  Post_STAI_S5_SG3_4 + Post_STAI_S6_SG3_4 + Post_STAI_S7_SG3_4 + Post_STAI_S8_SG3_4 +
  Post_STAI_S9_SG3_4 + Post_STAI_S10_SG3_4 + Post_STAI_S11_SG3_4 + Post_STAI_S12_SG3_4 +
  Post_STAI_S13_SG3_4 + Post_STAI_S14_SG3_4 + Post_STAI_S15_SG3_4 + Post_STAI_S16_SG3_4 +
  Post_STAI_S17_SG3_4 + Post_STAI_S18_SG3_4 + Post_STAI_S19_SG3_4 + Post_STAI_S20_SG3_4.
FORMATS Post_STAI_S_SG3_4 (F3.0).
VARIABLE LABELS Post_STAI_S_SG3_4 'STAI State (postnatal), 20–80'.
DESCRIPTIVES VARIABLES=Post_STAI_S_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

* ---------------------------
* EPDS — Prenatal and Postnatal (10 items each)
* ---------------------------.
* Prenatal items (reverse/scored 0–3).
COMPUTE EPDS1_SG3_4 = epds01_t0 - 1.
COMPUTE EPDS2_SG3_4 = epds02_t0 - 1.
COMPUTE EPDS3_SG3_4 = 3 - (epds03_t0 - 1).
COMPUTE EPDS4_SG3_4 = epds04_t0 - 1.
COMPUTE EPDS5_SG3_4 = 3 - (epds05_t0 - 1).
COMPUTE EPDS6_SG3_4 = 3 - (epds06_t0 - 1).
COMPUTE EPDS7_SG3_4 = 3 - (epds07_t0 - 1).
COMPUTE EPDS8_SG3_4 = 3 - (epds08_t0 - 1).
COMPUTE EPDS9_SG3_4 = 3 - (epds09_t0 - 1).
COMPUTE EPDS10_SG3_4 = 3 - (epds10_t0 - 1).
EXECUTE.

COMPUTE EPDS_SG3_4 = 10 * (MEAN.8(EPDS1_SG3_4, EPDS2_SG3_4, EPDS3_SG3_4, EPDS4_SG3_4,
                          EPDS5_SG3_4, EPDS6_SG3_4, EPDS7_SG3_4, EPDS8_SG3_4,
                          EPDS9_SG3_4, EPDS10_SG3_4)).
VARIABLE LABELS EPDS_SG3_4 'EPDS prenatal total (0–30; allows ≤20% missing)'.
DESCRIPTIVES VARIABLES=EPDS_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

COMPUTE Prenatal_dep_time_SG3_4 = GA_t0_43_44.
VARIABLE LABELS Prenatal_dep_time_SG3_4 'Timing of prenatal EPDS (gestational weeks)'.

* Postnatal items.
COMPUTE Post_EPDS1_SG3_4 = epds01_t2 - 1.
COMPUTE Post_EPDS2_SG3_4 = epds02_t2 - 1.
COMPUTE Post_EPDS3_SG3_4 = 3 - (epds03_t2 - 1).
COMPUTE Post_EPDS4_SG3_4 = epds04_t2 - 1.
COMPUTE Post_EPDS5_SG3_4 = 3 - (epds05_t2 - 1).
COMPUTE Post_EPDS6_SG3_4 = 3 - (epds06_t2 - 1).
COMPUTE Post_EPDS7_SG3_4 = 3 - (epds07_t2 - 1).
COMPUTE Post_EPDS8_SG3_4 = 3 - (epds08_t2 - 1).
COMPUTE Post_EPDS9_SG3_4 = 3 - (epds09_t2 - 1).
COMPUTE Post_EPDS10_SG3_4 = 3 - (epds10_t2 - 1).
EXECUTE.

COMPUTE Post_EPDS_SG3_4 = 10 * (MEAN.8(Post_EPDS1_SG3_4, Post_EPDS2_SG3_4, Post_EPDS3_SG3_4, Post_EPDS4_SG3_4,
                                 Post_EPDS5_SG3_4, Post_EPDS6_SG3_4, Post_EPDS7_SG3_4, Post_EPDS8_SG3_4,
                                 Post_EPDS9_SG3_4, Post_EPDS10_SG3_4)).
VARIABLE LABELS Post_EPDS_SG3_4 'EPDS postnatal total (0–30; allows ≤20% missing)'.
DESCRIPTIVES VARIABLES= Post_EPDS_SG3_4 /STATISTICS=MEAN STDDEV MIN MAX.

* ---------------------------
* SDQ — recode, reverse, subscales, composites
* ---------------------------.
RECODE SDQ1 TO SDQ25 (1=0) (2=1) (3=2) (ELSE=SYSMIS)
  INTO SDQ1_SG3_4 SDQ2_SG3_4 SDQ3_SG3_4 SDQ4_SG3_4 SDQ5_SG3_4
       SDQ6_SG3_4 SDQ7_SG3_4_rev SDQ8_SG3_4 SDQ9_SG3_4 SDQ10_SG3_4
       SDQ11_SG3_4_rev SDQ12_SG3_4 SDQ13_SG3_4 SDQ14_SG3_4_rev SDQ15_SG3_4
       SDQ16_SG3_4 SDQ17_SG3_4 SDQ18_SG3_4 SDQ19_SG3_4 SDQ20_SG3_4
       SDQ21_SG3_4_rev SDQ22_SG3_4 SDQ23_SG3_4 SDQ24_SG3_4 SDQ25_SG3_4_rev.
EXECUTE.

RECODE SDQ7_SG3_4_rev SDQ11_SG3_4_rev SDQ14_SG3_4_rev SDQ21_SG3_4_rev SDQ25_SG3_4_rev
  (0=2) (1=1) (2=0) INTO SDQ7_SG3_4 SDQ11_SG3_4 SDQ14_SG3_4 SDQ21_SG3_4 SDQ25_SG3_4.
EXECUTE.

COMPUTE SDQ_emotional_problems = 5 * (MEAN.3(SDQ3_SG3_4, SDQ8_SG3_4, SDQ13_SG3_4, SDQ16_SG3_4, SDQ24_SG3_4)).
COMPUTE SDQ_conduct_problems   = 5 * (MEAN.3(SDQ5_SG3_4, SDQ7_SG3_4, SDQ12_SG3_4, SDQ18_SG3_4, SDQ22_SG3_4)).
COMPUTE SDQ_hyperactivity      = 5 * (MEAN.3(SDQ2_SG3_4, SDQ10_SG3_4, SDQ15_SG3_4, SDQ21_SG3_4, SDQ25_SG3_4)).
COMPUTE SDQ_peer_problems      = 5 * (MEAN.3(SDQ6_SG3_4, SDQ11_SG3_4, SDQ14_SG3_4, SDQ19_SG3_4, SDQ23_SG3_4)).
VARIABLE LABELS SDQ_emotional_problems 'SDQ emotional (0–10)'
                SDQ_conduct_problems   'SDQ conduct (0–10)'
                SDQ_hyperactivity      'SDQ hyperactivity (0–10)'
                SDQ_peer_problems      'SDQ peer (0–10)'.

COMPUTE Internalizing_SG3_4 = SDQ_emotional_problems + SDQ_peer_problems.
COMPUTE Externalizing_SG3_4 = SDQ_conduct_problems + SDQ_hyperactivity.
VARIABLE LABELS Internalizing_SG3_4 'SDQ internalizing (0–20)'
                Externalizing_SG3_4 'SDQ externalizing (0–20)'.

* ---------------------------
* MSPSS — subscales and total
* ---------------------------.
COMPUTE Support1_SG3_4 = MEAN.3(mspss03_t1, mspss04_t1, mspss08_t1, mspss11_t1).  /* Family */
COMPUTE Support2_SG3_4 = MEAN.3(mspss06_t1, mspss07_t1, mspss09_t1, mspss12_t1).  /* Friends */
COMPUTE Support3_SG3_4 = MEAN.3(mspss01_t1, mspss02_t1, mspss05_t1, mspss10_t1).  /* Other */
COMPUTE Soc_Support_SG3_4 = MEAN.2(Support1_SG3_4, Support2_SG3_4, Support3_SG3_4).
VARIABLE LABELS Support1_SG3_4 'MSPSS family (mean)'
                Support2_SG3_4 'MSPSS friends (mean)'
                Support3_SG3_4 'MSPSS other (mean)'
                Soc_Support_SG3_4 'MSPSS total (mean of subscales)'.

* ---------------------------
* OPTIONAL: measurement timing from string "Y years, M months, D days"
* ---------------------------.
STRING child_age_clean_t4 (A100).
COMPUTE child_age_clean_t4 = LTRIM(RTRIM(Child_age_36m)).
COMPUTE pos_years_t4  = INDEX(child_age_clean_t4, " years").
COMPUTE pos_comma1    = INDEX(child_age_clean_t4, ",").
COMPUTE pos_months_t4 = INDEX(child_age_clean_t4, " months").
STRING after_c1 (A100).
COMPUTE after_c1 = SUBSTR(child_age_clean_t4, pos_comma1 + 1).
COMPUTE offset_c2 = INDEX(after_c1, ",").
COMPUTE pos_comma2 = pos_comma1 + offset_c2.
COMPUTE pos_days_t4 = INDEX(child_age_clean_t4, " days").
STRING years_str_t4 (A10) months_str_t4 (A10) days_str_t4 (A10).

DO IF (pos_years_t4 > 1).
  COMPUTE years_str_t4 = LTRIM(RTRIM(SUBSTR(child_age_clean_t4, 1, pos_years_t4 - 1))).
ELSE.
  COMPUTE years_str_t4 = "".
END IF.
DO IF (pos_months_t4 > pos_comma1 + 1).
  COMPUTE months_str_t4 = LTRIM(RTRIM(SUBSTR(child_age_clean_t4, pos_comma1 + 1, pos_months_t4 - (pos_comma1 + 1)))).
ELSE.
  COMPUTE months_str_t4 = "".
END IF.
DO IF (pos_days_t4 > pos_comma2 + 1 AND offset_c2 > 0).
  COMPUTE days_str_t4 = LTRIM(RTRIM(SUBSTR(child_age_clean_t4, pos_comma2 + 1, pos_days_t4 - (pos_comma2 + 1)))).
ELSE.
  COMPUTE days_str_t4 = "".
END IF.

NUMERIC child_age_years_t4 child_age_months_t4 child_age_days_t4 (F8.0).
COMPUTE child_age_years_t4  = NUMBER(years_str_t4 , F8.0).
COMPUTE child_age_months_t4 = NUMBER(months_str_t4, F8.0).
COMPUTE child_age_days_t4   = NUMBER(days_str_t4  , F8.0).

NUMERIC child_age_months_total_t4 (F8.2).
COMPUTE child_age_months_total_t4 = (child_age_years_t4*12) + child_age_months_t4 + (child_age_days_t4/30).
VARIABLE LABELS child_age_months_total_t4 "Child age at measurement (months)".

COMPUTE SDQ_age_SG3_4           = child_age_months_total_t4.
COMPUTE Postnatal_anx_time_SG3_4 = child_age_months_total_t4.
COMPUTE Postnatal_dep_time_SG3_4 = child_age_months_total_t4.

FREQUENCIES SDQ_age_SG3_4 Postnatal_anx_time_SG3_4 Postnatal_dep_time_SG3_4.

* ---------------------------
* Final: keep a tidy harmonised set (for export in secure env)
* ---------------------------.
MATCH FILES FILE=*
 /KEEP =
  ID_SG3_4 Cohort_SG3_4 Maternal_age_SG3_4 Maternal_edu_3_SG3_4 Maternal_edu_2_SG3_4
  Marital_Status_2_SG3_4 Parity_2_SG3_4 Birth_mode_2_SG3_4 Birth_mode_4_SG3_4
  Child_sex_2_SG3_4 Birth_weight_SG3_4 Gestational_age_birth_SG3_4
  STAI_S_SG3_4 Post_STAI_S_SG3_4 Prenatal_anx_time_SG3_4 Postnatal_anx_time_SG3_4
  EPDS_SG3_4 Post_EPDS_SG3_4 Prenatal_dep_time_SG3_4 Postnatal_dep_time_SG3_4
  SDQ_emotional_problems SDQ_conduct_problems SDQ_hyperactivity SDQ_peer_problems
  Internalizing_SG3_4 Externalizing_SG3_4
  Support1_SG3_4 Support2_SG3_4 Support3_SG3_4 Soc_Support_SG3_4.
EXECUTE.

* In secure environment you can SAVE TRANSLATE ... to .dta if needed.
* SAVE TRANSLATE OUTFILE='outputs\harmonised_subset.dta' /TYPE=STATA /VERSION=14 /REPLACE.
