# Changelog

## v1.0.0-beta.1 — O2-A4 / BASELINE-02

First public beta of the frozen O2-A4 repair. Packaging revision: removed all source comments (including disabled code in comments), preserved all non-comment lines, retained author attribution in NOTICE.md, and refreshed source checksums. No rendering logic changes; the comment-free package has not been separately game-tested.

- O2-A4: shared VS candidate alongside the previous PS anchor; one common HDR composition command list, single-color-target guard for the new VS route. Prior shield and other reported scene issues visually resolved in user tests.
- O2-A3: HDR and depth descriptor matching added while retaining the original exact hashes. Visual tests passed after changing game resolution/render scale.
- O2-A2: separate capture-width and capture-height tracking, dynamic matching and buffer rebuild condition. Logs showed the size checks passed, but fixed resource hashes prevented early composition at changed sizes.
- O2-A1: early HDR composition with current-depth snapshot, linear output path and binding restoration. Visual and single-frame log verification obtained.
- O1/V18: historical depth refresh and conditional color encoding; these changes remain part of the baseline and fallback implementation.

Known limitations: fixed VS/PS identities, format/binding assumptions and existing capture layout remain. No exhaustive testing or complete order-independent transparency. A3/A4 successful-frame logs are pending. No integration with ORFix-Repair.
