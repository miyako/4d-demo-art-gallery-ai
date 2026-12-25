# Trial notes — 2026-12-25-art-gallery

These notes follow the learning-and-feedback protocol: what was tried, what was observed, what was inferred, and what remains unverified. They are not a claim that the product has been reviewed by the actual user or a 4D developer; those reviews are pending.

## Environment and starting point

- Workspace: `/Users/miyako/Documents/GitHub/4d-brief-challenges/2026-12-25/apps/art-gallery`
- 4D 21.3 LTS build 100719, ARM64 macOS. `tool4d` build 21.100719 used for compile, interpreted runtime tests and the headless part of the screenshot chain. The full 4D application was used for the runtime screenshots.
- Skillset (read-only): `.../4d-skills` at pinned commit `449dad8f341018fc8cea612004401faccf2012d1`.
- Inherited baseline commit: `ebaabde` (catalog, ORDA business methods, seed data, original vector artwork). The challenge work built on it.
- No image-generation provider was called. No credentials were read. Artwork and the neutral placeholder were created locally; the application needs no network.
- No other agent, model or service was used for code or design.

## What exists

- An image-led main form, five focused modal forms (Add artwork, Place, Record sale, Statement, Tutorial), original local artwork, and a hidden self-test.
- The full brief is covered: intake, placement, recorded sale, commission statement and visual browsing of provenance/financial detail. The explicit deferrals (payment capture, tax filing, authenticity claims) remain out of scope.
- The baseline schema and ORDA rules were retained. The pre-existing `Gallery_*` business methods were extended rather than replaced; new intake methods are additive.

## Validation log and outcomes

| Gate | Method | Outcome |
|---|---|---|
| 4D LSP | `tool4d-lsp-stdio validate` over all project methods and form methods after the final edits | 0 diagnostics per file |
| Form schema | 4dform `boon` against `schemas/4dform/formsSchema.json` for all six forms | all pass |
| Form audits | pinned `form_audit.py --project .`, `check_object_methods.py`, `check_documented_rules.py` | 0 findings; 0 orphaned object methods; defaultButton review flags are intentional confirm-style modals |
| Real compile | `Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})` from a scratch copy | `success: true`, 0 errors |
| Acceptance regression | `Gallery_SelfTest` on a fresh empty data file | **53 / 53 checks passed** (empty state, idempotent seed, invalid inputs, accepted sale split, second sale rejected, statement totals, tutorial state, intake) |
| Reopen | second process over the self-test data file | `pass: true`; available 5, on wall 2, sold 2; statement works 2, gross $3,400.00, commission $1,020.00, proceeds $2,380.00; the sold work remains unsellable; the added work persists |
| Runtime GUI | Full 4D application, forms opened with `DIALOG`, captured with `FORM SCREENSHOT` after `On Load` | six runtime PNGs in `docs/screenshots/`; no crash, data visible |
| Static form previews | `project_form_to_image` with Tool4D | used during design; clearly labelled here as previews, not runtime evidence |

The exact tested commit is the submitted commit shown by `git log -1`; the hash is copied to the evidence directory in `commit.txt`. Evidence holds raw reports for the compile, form audits, self-test, reopen and LSP, plus the runtime screenshots.

## Failures, diagnostics and fixes

1. **`Elsif` is not 4D syntax.** LSP flagged the wall reload helper. Replaced with nested `Else`/`If`; zero diagnostics afterwards.
2. **Compiled mode requires return declarations on baseline methods.** Compiling the inherited methods failed with "The parameter $0 has not been explicitly declared". Added `#DECLARE() -> $out : Type` to the seven methods that return values. This was a real compile gate, not an LSP gate.
3. **`Open form window` is a function, not a procedure.** The compiler rejected four calls with "This function has been called as a procedure." The calls now assign to a `$win : Integer` declared once at the top of the form method. (Declaring it inside each `Case` branch produced "not explicitly declared" later in the same method.)
4. **4D collections are zero-based.** This was caught by reading the first runtime screenshot: the detail showed the second row while the first row was meant to be selected. `Gallery_W_Reload` had been iterating `1..length` and assigning `Form.rows[$pos]`; corrected to `0..length-1`, with `LISTBOX SELECT ROW` still taking its 1-based row number (`$pos+1`). The statement's first artist selection was fixed the same way. This is exactly the class of defect that LSP and compilation cannot see; the runtime screenshot review found it.
5. **Tutorial count was stale after the sale.** The step said "on the wall falls to 1"; with the seeded work already hanging and two works placed, the correct number after the sale is 2. Corrected in `Gallery_TutorialSteps`.
6. **`Open form window` in the intake modal uses the same established pattern.** The first attempt at the modal would have repeated the earlier compile issue; it was written with the hoisted window variable from the start.
7. **Listbox heading overflow.** The pinned audit found the intake artist list's column widths summed to 692 against a 689 useful width. Changed to 256 + 196 + 228 = 680; re-audit is clean.
8. **Test harness, not product:** a scratch verification method that wrapped `Gallery_Detail` in `Try/Catch` with a locally declared `var` produced an "Unknown member method" abort. The same call and reopened data succeeded in a plain method and in the GUI; the harness was simplified and the reopened checks passed. I did not attribute this to the product without reproduction.

## Facts vs hypotheses

- **Observed:** compilation result, runtime reports, screenshots, form audits and LSP diagnostics were produced by the tools and are stored. The 53 checks are real assertions over a fresh data file, including failure paths.
- **Observed:** the full 4D app opened the six forms and rendered data for each runtime screenshot.
- **Not observed:** an actual user's or a 4D developer's review; performance with thousands of records; behaviour on Windows or an x86_64 build; a multi-user conflict; localisation in another language.
- **Hypothesis / design intent:** the picture-first wall improves recognition and confidence compared with a ledger. This is a design rationale, not a measured usability result.

## Interaction coverage details

- The actions behind buttons are unit-level tested through their engine methods. The modal forms were opened in the full app with data; their On Load and initial state were rendered. No automated driver clicked every modal button, so the click wiring itself is verified by code review and the form audit, not by a click-through test.
- Tutorial progress was exercised via `Gallery_TutorialSet` / `Gallery_TutorialGet`. The tutorial modal was opened in the app at its first step.
- The tutorial is not shown automatically. It is opened from the header and can be skipped or replayed.
- A clean first launch and a second launch over the same data were exercised in separate processes. Note: the first launch in that test used `Gallery_SelfTest` as the entry method, which seeds the data and performs the scenario; the second process rendered nothing but read the same data. The full app's `On Startup` path was separately exercised in the screenshot runs.

## Skill routes consulted

- `create-new-application-from-brief` (assignment, acceptance, checkpoints, evidence expectations, learning-and-feedback).
- `4dform` (form schema, binding rules, non-enterable display inputs, form audits).
- `4dlang` and `4dlsp` (syntax details and diagnostics).
- `4dcompile-errors` / `4dcli` (real compile and headless runtime patterns, screenshot chain).
- `4dlocalise` guidance was read as a requirement; implementation of externalized strings was not completed and is recorded as a limitation.
- `demo-shareable-repo` guidance informed the clone/run documentation and the absence of demo-only splash requirements.

## Elapsed and stop reason

Work began at the challenge start, `2026-12-25T06:55:00Z`. This note was written at about 07:35Z, well before the `2026-12-25T10:55:00Z` deadline. The intended stop reason is completion of the scoped MVP and its validation, not a timeout. The final report records the actual stop time.

## Next reproducible action

The first action for a follow-up iteration would be to address the localisation gap (XLIFF display strings, locale-aware date/currency formatting) and then add the database-level unique constraint on `Sales.artworkID`. The current engine check is correct for the single-user product but is not a substitute for a structural constraint under concurrent writers.
