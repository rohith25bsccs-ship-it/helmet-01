# 30 AI Prompts for HelmetCheck

Use these prompts to plan, build, test, and improve HelmetCheck. Replace bracketed
details with your project choices. Keep safety advice aligned with helmet-manufacturer
and local certification guidance; the app must not claim to verify a helmet unless it
uses an authoritative verification service.

## Product and design

1. **Product brief** — Turn the HelmetCheck description into a concise product brief
   for two-wheeler riders, including goals, non-goals, assumptions, and success
   measures.
2. **Rider personas** — Create three realistic rider personas and map their needs to
   helmet setup, inspection, impact logging, and replacement reminders.
3. **User journey** — Map the first-use journey from adding a helmet through checking
   its label and completing a fit inspection.
4. **Information architecture** — Propose a simple navigation structure for a mobile
   HelmetCheck app and explain what belongs on each screen.
5. **Dashboard design** — Design a calm, accessible dashboard that shows the saved
   helmet record, next useful action, and important safety caveats.
6. **Visual system** — Define a Material 3 color, typography, spacing, and component
   system that communicates safety without using misleading “certified safe” states.
7. **Accessibility review** — Review the app UI for screen-reader labels, contrast,
   touch-target sizes, text scaling, and keyboard navigation; provide actionable fixes.
8. **Empty and error states** — Write helpful UI copy for missing helmet details,
   unreadable labels, failed saves, and an empty impact history.

## Helmet records and labels

9. **Helmet data model** — Design a typed model for helmet name, purchase date,
   certification label text, inspection history, and impact events, including validation.
10. **Add helmet form** — Implement a Flutter form to enter helmet details with input
    validation, date selection, cancellation, and clear saving feedback.
11. **Edit helmet flow** — Add an edit flow that pre-fills the current values and
    preserves data when the user cancels.
12. **Label capture UX** — Design a certification-label capture flow with manual
    entry fallback and explicit wording that recording a number does not authenticate it.
13. **Camera scanning plan** — Propose a privacy-conscious camera/OCR integration for
    reading a label, with permission handling and a manual correction step.
14. **Certification source integration** — Specify how an authoritative certification
    lookup could be integrated, including source attribution, unavailable results, and
    clear separation between “not found” and “invalid.”
15. **Multiple helmets** — Extend the data model and UI to let a household manage
    multiple helmets without mixing their impact or inspection histories.

## Inspection, fit, and impacts

16. **Inspection checklist** — Create a practical shell, visor, padding, strap, buckle,
    and fit checklist with concise instructions and no unsupported safety claims.
17. **Checklist persistence** — Save inspection results with timestamps and the
    associated helmet; handle app restarts and partially completed checklists.
18. **Fit guide** — Write a step-by-step fit guide covering level placement, snug fit,
    movement checks, and strap adjustment, with a reminder to follow maker instructions.
19. **Impact logging** — Implement a typed impact record with date, severity, notes, and
    helmet association; show an appropriate manufacturer-guidance warning after saving.
20. **Damage report** — Add optional damage notes and photos to an impact event, with
    consent, local-storage controls, and a way to remove attachments.
21. **Safety escalation copy** — Review impact and visible-damage messaging to avoid
    minimizing risk or diagnosing a helmet remotely.
22. **History timeline** — Build a chronological activity timeline that groups events
    by helmet and presents dates in the rider’s locale.

## Reminders, storage, and reliability

23. **Replacement guidance** — Design a replacement-date workflow based on the
    manufacturer’s stated service life, clearly distinguishing user-entered guidance
    from a universal estimate.
24. **Local notifications** — Add opt-in inspection and replacement reminders with
    timezone changes, permission denial, editing, and cancellation handled correctly.
25. **Offline-first storage** — Add local persistence for helmet records and histories;
    cover schema versioning, migration, data deletion, and save failures.
26. **Privacy controls** — Add a clear explanation of what is stored, where it is stored,
    and a user-controlled export and delete flow.
27. **Localization** — Prepare strings and date formatting for [target languages] while
    keeping certification standards and guidance region-specific.
28. **Widget tests** — Write focused Flutter tests for adding a helmet, saving a label
    as unverified, logging an impact, and completing an inspection.
29. **Accessibility tests** — Add automated checks for semantic labels and text scaling,
    then document the manual screen-reader test cases.
30. **Release readiness** — Review HelmetCheck for build health, privacy, permissions,
    safety disclaimers, offline behavior, and release-specific configuration; report
    findings without claiming regulatory approval.
