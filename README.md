# CAUTI Prevention Assistant

A rule-based expert system that decides whether an indwelling urinary (Foley) catheter is appropriate for a hospitalized medical patient. It is written in CLIPS and run from Python with [clipspy](https://github.com/noxdafox/clipspy).

The rules come from the Ann Arbor Criteria for Appropriate Urinary Catheter Use (Meddings et al., 2015). This was the final project for BMIN 5200 (Fall 2026).

- Report: [bmin5200_report_bholleck.pdf](bmin5200_report_bholleck.pdf)
- Presentation video: [bmin5200_presentation_bholleck.mp4](bmin5200_presentation_bholleck.mp4)

## Install

```
pip install -r requirements.txt
```

## Run

```
python cauti_assistant.py                    # every patient in patients/
python cauti_assistant.py patients/P03.clp   # one patient
python cauti_assistant.py --ask              # answer questions about a new patient (clinician mode)
python -m pytest tests                       # test suite
```

## How it works

1. Each patient is a `deffacts` file in `patients/`, with one fact per input template, such as `patient`, `foley`, `retention` and `incontinence`. Python loads the rules and the patient file, then calls `env.reset()`. A slot the file doesn't fill takes the template default, usually `unknown`.
2. **Phase 1 (`env.run()`):** every Ann Arbor rule that matches asserts a `finding` fact: appropriate (A1–A12), uncertain (U1–U5) or inappropriate (N1–N14). Each finding carries an explanation and an alternative; appropriate findings also carry a stop condition saying when the indication ends. Inputs describe the patient today, so "continue" means the indication is still present now. If a core screening question is `unknown`, one rule asserts `(missing_data)`.
3. **Phase 2:** Python asserts the control fact `(phase conclude)` and runs again. One conclusion rule sets `foley_status` to a single verdict, in this order of precedence: defer to urology, appropriate, uncertain, indeterminate (missing data), inappropriate. Action rules then turn that verdict, plus whether a Foley is in place, into a recommendation. A separate rule flags any Foley in place more than 2 days as being in the NHSN CAUTI surveillance window.
4. Python prints the fact base, grouped: the patient's input facts, then every `finding` with its explanation and alternative, any `(missing_data)` or `(urology_hold)` control facts, the verdict (`foley_status`), the `recommendation`, and the CAUTI `surveillance_note` if there is one.


**Clinician mode (`--ask`):** `clips/foley_questions.clp` is loaded in place of a patient file. It asks the questions in the terminal with `(read)` and asserts the same input facts a patient file contains.

## Files

| Path | Contents |
|---|---|
| `clips/cauti_templates.clp` | Input and conclusion templates (deftemplates) |
| `clips/foley_questions.clp` | Question rules for clinician mode (`--ask`) |
| `clips/foley_appropriateness.clp` | Finding, missing-data, conclusion, action and surveillance rules (46) |
| `cauti_assistant.py` | clipspy runner: loads, runs both phases, prints the facts |
| `patients/P01.clp` … `P09.clp` | 9 synthetic test patients, one `deffacts` each. Together they fire every A, U and N rule, every conclusion and action, and the CAUTI note |
| `tests/test_foley_appropriateness.py` | pytest suite: checks each patient's verdict, action and exact set of fired rules |

## Sources

- Meddings J, Saint S, Fowler KE, et al. The Ann Arbor Criteria for Appropriate Urinary Catheter Use in Hospitalized Medical Patients: Results Obtained by Using the RAND/UCLA Appropriateness Method. *Ann Intern Med.* 2015;162(9 Suppl):S1–S34.
- Gould CV, Umscheid CA, Agarwal RK, et al. Guideline for Prevention of Catheter-Associated Urinary Tract Infections 2009. HICPAC/CDC.
- CDC/NHSN Patient Safety Component Manual, Chapter 7: Urinary Tract Infection.

All patients are synthetic. This is a teaching project, not clinical guidance.
