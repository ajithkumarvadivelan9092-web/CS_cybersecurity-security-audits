# Cybersecurity & Security Audits student starter kit

This kit fills the practical setup and starter-file gaps in the Classroom project. Read it with assignment 00 and the editable student workbook. It contains learning inputs and blank templates, not a finished submission.

## Start in 30 to 60 minutes

Use only your own dummy files and a local mock. A small standard-library Python unit test harness is supplied so no web server, scanner or vulnerable download is needed.

1. Download and extract this ZIP into your own project folder. Open student-workbook.docx in a compatible editor or upload your own copy to Google Docs. Open CSVs using Excel, Calc or your chosen data tool; preserve an untouched raw copy. Open this README in a text editor, or use student-guide.html in a browser.
2. Read starter-brief.txt and the clarifications below. Create Brief, Research, Build, Test and Final folders.
3. Record your tool/version, one learning goal and a realistic 6–8 hours/week schedule. Complete one tiny example before scaling up.
4. Use worksheet-01.csv through worksheet-06.csv for the matching checkpoint; CSVs are blank, expandable templates and do not contain formulas. Calculate in your own working file. The DOCX has the worked examples and room for narrative.
5. Keep evidence-log.csv and file-index.csv throughout. A blank or not-run test is not a pass.

## Project rules and worked checks

The supplied mock is intentionally incomplete teaching code. Run python -m unittest -v in its folder. It initially reproduces three weaknesses using harmless strings: viewer export allowed, unlimited login attempts and unrestricted filename extension. The initial tests assert the current weak behaviour; for remediation create a revised copy and new desired-behaviour assertions, then show that the changed tests fail before the fix and pass after. Two additional findings can use direct file observations of DEBUG=true and the dummy backup/config; label impact as unverified unless demonstrated safely. Never execute invoice.exe, use real passwords, scan a real site or disable security. The mock does not establish that a real application is vulnerable. Keep observed evidence separate from assumed impact.

## Six checkpoints

### 01 Set scope and threat model

Target: project Day 7.

Task: Define assets,trust boundaries,authorised methods,exclusions.

Hand in: Rules of engagement,data-flow sketch and threat model.

Worked method: Only inspect your own dummy files and local mock. The fictional export log is a clue to investigate, not proof of a breach.

Acceptance check: Explicitly exclude external/private/destructive testing.

### 02 Build an evidence checklist

Target: project Day 14.

Task: Map clues to risks and evidence requests.

Hand in: Checklist,rating method and evidence register.

Worked method: DEBUG=true suggests verbose error exposure. Check a dummy local error response before claiming sensitive data leaks.

Acceptance check: Separate observed weakness from assumed impact.

### 03 Demonstrate safe checks

Target: project Day 21.

Task: Create local mock/config tests for three issues.

Hand in: Reproduction notes,screenshots and findings.

Worked method: Create a mock viewer role and verify a privileged action is denied server-side; UI hiding alone is insufficient.

Acceptance check: Dummy data only;no external scanning or invented scanner results.

### 04 Communicate findings

Target: project Day 28.

Task: Write five findings with evidence,impact,likelihood,remediation.

Hand in: Report draft and prioritised plan.

Worked method: Rate likelihood and impact on a stated 1–3 scale. Explain the scores instead of treating multiplication as precise risk measurement.

Acceptance check: Reproducible observation and proportionate recommendation per finding.

### 05 Fix and retest

Target: project Day 35.

Task: Remediate three local examples and repeat checks.

Hand in: Before/after evidence,retests and residual-risk register.

Worked method: After restricting upload types, repeat the same harmless dummy-file check and record the rejection result.

Acceptance check: Verify behaviour,not merely changed configuration.

### 06 Deliver responsibly

Target: project Day 45.

Task: Prepare executive summary and safe technical appendix.

Hand in: Report,test assets,tracker and reflection.

Worked method: Remove dummy passwords from presentation screenshots where unnecessary; explicitly label unverified impact scenarios.

Acceptance check: No secrets;clear scope,limitations and remaining risks.

## Submission and feedback

Day 1 is the learner start date agreed with the mentor. The Classroom targets are relative; no fixed calendar deadline is imposed by this master class. Complete 00, checkpoints 01–06 and the final handover. Checkpoint 07 is optional and needs an agreed extension scope. There is no automatic completion/certificate threshold; the mentor reviews the evidence against the published criteria. No response-time guarantee is specified; confirm review timing with your mentor.

In the matching assignment, choose Add or create, attach your own completed worksheet and required project files or viewable links, then Turn in. Include editable source and a PDF or README explaining how to inspect it. A screenshot alone cannot replace working code/model where required. Use CS_Track_Wxx_YourName_v1 and increase the version after feedback. Check reviewer access without making private work publicly editable.

If blocked, spend 20 minutes reducing the problem, record expected/actual results and attempts, then ask one focused question in a private comment. If peers are unavailable, use the stated self-review/role-play alternative and label it. A real runnable environment is required for coding tracks; resolve access before committing. Do not present a simulation as a real test or claim measured improvements without evidence. Credit external work and AI assistance and explain your own checks. No purchase, public deployment or real outreach is required.

## Final handover checklist

- Editable source opens from a fresh extracted copy.
- README gives exact setup, start, reset and test steps where relevant.
- Raw and working data, assumptions and units are distinguishable.
- Every required deliverable is in the file index.
- Tests have actual evidence, including failures and unresolved limits.
- Rights, sources and AI assistance are disclosed.
- Final reflection states one limitation and a next step.

## Official learning references

- python: https://docs.python.org/3/tutorial/

Use the current official setup instructions and record your actual versions. These references supplement the self-contained project brief.
