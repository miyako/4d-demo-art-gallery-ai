# Atelier Seven — gallery consignment desk

Atelier Seven is a 4D back-office desktop application for an independent gallery. It takes in artist consignments, puts works on an exhibition wall, records sales, and prints an exact commission statement. It is a single-user, offline application built with 4D 21.3 LTS.

The wall is the home screen: an image-led inventory on the left, the selected work's provenance and sale history on the right, live counts in the header, and focused modal actions. Everything shown is recomputed from the records in the data file, including after closing and reopening the application.

![Atelier Seven exhibition wall](docs/screenshots/wall.png)

The screenshots in `docs/screenshots/` are **runtime screenshots of the full 4D application** captured on 2026-12-25 with synthetic sample data. They are not static form previews.

## Run it

Requirement: 4D 21.3 LTS build 100719 (macOS). The project has compatibility version 2103; the submitted build compiles `arm64_macOS_lib` and `x86_64_generic`. Only the macOS arm64 runtime was exercised.

1. Open `Project/AtelierSeven.4DProject` in 4D and run it with **Run** (or Tool4D).
2. On a clean data file, `onStartup` calls `Gallery_Start`, which seeds the sample gallery and opens the wall. No network or external service is needed.
3. To see a clean first launch again, close the application and remove the generated `Data` folder. `Data` is not versioned and no in-app reset is offered, so user-recorded consignments are never wiped by a startup rule.
4. Press **Tutorial** for the in-application walk-through. It is never forced; it can be skipped, resumed and replayed.

The sample data is synthetic and uses relative dates. On a fresh seed it contains 3 artists, 6 artworks, 2 exhibitions, 1 placement and 1 historic sale: 5 available works, 1 work on the wall and 1 sold work.

### Acceptance walk-through

1. Select **Low Tide, Station IV** and press **Place in exhibition**. Choose **Winter Light**, enter a wall position such as `North wall - 04`, and press **Place work**. Repeat for **Night Orchard** (`East wall - 01`). Available works stays at 5; works on the wall rises from 1 to 3.
2. Select **Low Tide, Station IV** and press **Record sale**. Enter amount `1000.00`, commission `30`, and a buyer such as `Trial Buyer`. The preview shows **gallery commission $300.00** and **artist proceeds $700.00**. Press **Record sale**. The work is marked **SOLD**; available works falls to 4 and works on the wall falls to 2.
3. The **Record sale** button is now disabled for that work, and the engine rejects a second sale even when called directly.
4. Press **Statement**. Mira Okonkwo's total is **2 works**, **$3,400.00 gross**, **$1,020.00 gallery commission**, **$2,380.00 artist proceeds** (the historic USD 2,400 sale plus this USD 1,000 sale).
5. Close and reopen. The statement, stored split, sale, placements and available-work count are still correct because they are stored as records; nothing is cached in a form.

The six-step tutorial covers the wall, intake, placing and selling; the final step reads the statement. The walk-through is the acceptance demonstration in the UI.

## What it does

| Area | Behaviour |
|---|---|
| Exhibition wall | Image-led list of every artwork with title, artist, year, price and a text status (AVAILABLE / ON WALL / SOLD). Selecting a row fills the detail panel with the image, medium, dimensions, provenance, placements and sale history. The header counts are live. |
| Artwork intake | **Add artwork** opens a form for title, artist, year, medium, dimensions, list price, commission and provenance. Validation is in one engine method reused by tests. A new work is available immediately and receives a neutral placeholder image. |
| Exhibition placement | Choose an exhibition from a list with dates and current wall count, then type a wall label. A sold work cannot be placed; the same work cannot be placed twice in the same exhibition. Placement history is kept. |
| Recorded sale | Sale amount and commission can be confirmed against a live exact split preview. One sale per artwork is enforced in the engine, with an explicit error naming the work and original sale date. |
| Commission statement | Totals and per-artist rows, with the selected artist's individual sales below. Recomputed from persisted sales, never from cached figures. |
| Guided tutorial | Six steps covering the wall, intake, placement, the USD 1,000 / 30% sale, the rejected second sale and the statement. Progress lives in `/DATA/tutorial.json`, never in business tables. |
| Quit | The Close button asks for confirmation before quitting. |

## Money rules

- All money is stored as integer cents (`listPriceCents`, `grossCents`, `commissionCents`, `proceedsCents`). Commission is stored as basis points (`commissionBps`), so 30% is `3000`.
- Commission is computed once, at sale time, with integer arithmetic rounded half up to the nearest cent: `(gross * bps + 5000) \ 10000`. Proceeds are `gross - commission`. No floating-point money is stored.
- The UI accepts amounts such as `1000.00` or `$1,000.00`, and commission as a percentage such as `30`. Display is USD with a `$` symbol.
- Deferred by direction: payment capture, tax filing and authenticity claims.

## Schema

The catalog (`Project/Sources/catalog.4DCatalog`) defines five tables with ORDA relations:

| Table | Purpose | Key fields |
|---|---|---|
| `Artists` | Consignor | `name`, `country`, `bio` |
| `Artworks` | Consigned work | `title`, `year`, `medium`, `dimensions`, `listPriceCents`, `commissionBps`, `provenance`, `imageName`, `createdDate`, N→1 `artist` |
| `Exhibitions` | Show | `title`, `venue`, `startDate`, `endDate`, `note` |
| `Placements` | Work on an exhibition wall | `wallLabel`, `placedDate`, N→1 `artwork`, N→1 `exhibition` |
| `Sales` | Recorded sale | `buyerName`, `saleDate`, `grossCents`, `commissionBps`, `commissionCents`, `proceedsCents`, N→1 `artwork` |

The catalog is unchanged from the inherited baseline. `Artworks.artistID`, `Placements.artworkID`, `Placements.exhibitionID` and `Sales.artworkID` have reject-integrity relations. Relations are not auto-loaded; methods load the related records they need.

## Architecture

- `Project/Sources/DatabaseMethods/onStartup.4dm` calls `Gallery_Start`.
- `Gallery_Start` ensures seed data exists, opens the wall as a plain window at its own size, and holds it in a non-blocking `DIALOG` while the modal actions run.
- `Project/Sources/Forms/GalleryWall/method.4dm` is the main event dispatcher. It opens small modal forms for Add artwork, Place, Record sale, Statement and Tutorial, then reloads the wall after a successful action.
- Business rules live in plain methods, so every path shares them:
  - `Gallery_CreateArtwork`, `Gallery_PlaceArtwork`, `Gallery_RecordSale` — the three write authorities.
  - `Gallery_Stats`, `Gallery_WallRows`, `Gallery_Detail`, `Gallery_StatementData`, `Gallery_ExhibitionRows`, `Gallery_ArtistRows` — read models rebuilt from persisted rows.
  - `Gallery_MoneyToCents`, `Gallery_CentsText`, `Gallery_MoneyInputText`, `Gallery_BpsText`, `Gallery_DateText` — exact money and display helpers.
- `Gallery_Bootstrap` seeds only when the data file is empty and the `/DATA/gallery_seed.json` marker is absent or old. It never overwrites existing records and does not duplicate on a second launch. The seed runs in one transaction; a failure rolls back.
- Forms are committed `.4DForm` files. They were authored with the small script in `tools/build_forms.py`; that script is an authoring aid and is not needed at runtime. `tools/form_kit.py` holds the shared palette and typography.
- `Gallery_SelfTest` is an invisible regression method for a fresh, empty data file, described below.

### Design choices

The visual language is navy, paper, terracotta and gold, with a serif display face (Georgia) and Avenir Next for UI copy. State is always written out (AVAILABLE, ON WALL, SOLD), not encoded only by color. The wall's picture-first rows, live counters and exact sale preview are the distinctive interactions. [DESIGN.md](DESIGN.md) records the two interaction concepts, the selected one and why.

## Validation

Run from the workspace root. The compiled evidence is the **real 4D compiler**, not an LSP diagnostic.

### Syntax and forms

```sh
# 4D LSP diagnostics for project methods and form methods
tools/4dlsp/tool4d-lsp-stdio validate --workspace Project/ \
  $(cd Project && find Sources -name '*.4dm' | sort)

# JSON-schema validation of each .4DForm
SCHEMA=/Users/miyako/.copilot/repos/copilot-worktrees/skills/miyako-probable-sniffle/4d-skills/schemas/4dform/formsSchema.json
for f in GalleryWall GalleryPlace GallerySale GalleryIntake GalleryStatement GalleryTutorial; do
  tools/4dform/boon "$SCHEMA" "Project/Sources/Forms/$f/form.4DForm"
done

# Form wiring and documented-rule audits (scripts live in the pinned skillset)
SK=/Users/miyako/.copilot/repos/copilot-worktrees/skills/miyako-probable-sniffle/4d-skills
python3 "$SK/skills/4dform/scripts/form_audit.py" --project . Project/Sources/Forms/*/form.4DForm
python3 "$SK/skills/4dform/scripts/check_object_methods.py" Project/Sources/Forms
python3 "$SK/skills/4dform/scripts/check_documented_rules.py" Project/Sources/Forms
```

### Compile

The compile helper is not committed to the application. In a scratch copy that includes the project and resources, add `Project/Sources/Methods/compileTest.4dm` and run it:

```4d
MESSAGES OFF
var $r : Object:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})
File("/PACKAGE/compile.json").setText(JSON Stringify($r; *))
QUIT 4D
```

```sh
TOOL="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"
"$TOOL" --project "$PWD/output/compile/Project/AtelierSeven.4DProject" \
        --startup-method=compileTest --dataless --skip-onstartup
```

The final run in this trial returned `"success": true` with zero errors. `/PACKAGE` is the folder that contains `Project/`.

### Acceptance regression

`Gallery_SelfTest` must run against a **fresh, empty** data file (it records a real sale and adds a work). It covers empty state, idempotent seeding, invalid input, the acceptance sale, rejection of a second sale, the statement, and tutorial state. It writes `selftest.json` next to the project.

```sh
rm -rf output/selftest && mkdir -p output/selftest/Data
rsync -a Project Resources output/selftest/
"$TOOL" --project "$PWD/output/selftest/Project/AtelierSeven.4DProject" \
        --startup-method=Gallery_SelfTest \
        --data "$PWD/output/selftest/Data/AtelierSeven.4DD" --create-data --skip-onstartup
```

The final run passed **53 of 53 checks**. The second-process reopen check in evidence uses the same data file and returns `"pass": true`.

### GUI

The application was launched with the full 4D application. The six forms were captured through 4D's own runtime screenshot chain after `On Load`, at 1360×820 (wall), 1000×640 (statement), 700×640 (sale), 700×560 (place), 760×640 (intake) and 760×560 (tutorial). The images in `docs/screenshots/` are those captures. Keyboard navigation, the default buttons and disabled sold-work actions are wired in the forms and exercised by the engine tests; no automated click-through driver was available.

## Current limits and deferred scope

- **English only.** UI copy, tutorial text, validation messages and report labels are inline English strings and are not externalized through XLIFF. Currency display is USD with `$`; dates are ISO. This is the largest gap against the skill's localisation-ready standard.
- **One operator, one process.** No authentication, roles or concurrent-writer locking. The one-sale-per-artwork rule is checked inside `Gallery_RecordSale`; a unique database constraint is not present.
- **No retrospective editing.** Once an artwork, placement or sale is saved there is no edit or delete screen. Artwork images for new intake records are the neutral placeholder; there is no image upload in this MVP.
- **No payment capture, tax, authenticity claims, shipping or buyer contact management** — explicitly deferred by the brief.
- **Runtime coverage.** Runtime checks were macOS arm64 only. The compile targets include generic x86_64 but no Windows or x86_64 run was performed. The actual user and 4D developer reviews are pending and were not simulated.
- **No in-app demo reset.** Resetting sample data is a deliberate filesystem action on the unversioned `Data` folder, which protects user-created records.

## Assets and provenance

All artwork in `Resources/artwork/` is original vector art generated locally for this trial by `tools/assets/make_artwork.py`, plus a locally generated neutral placeholder (`placeholder.svg` / `placeholder.svg.png`). The raster `.png` files are Quick Look renderings of those SVGs. No external image provider, stock library, brand or identifiable person was used, and no image-generation credential was requested, read or needed. The app works offline. The interface uses system fonts (Georgia, Avenir Next); no font files are redistributed.

## Repository layout

```
Project/                4D project, catalog, forms, methods and On Startup
Resources/artwork/      Original local SVG/PNG artwork
docs/screenshots/       Runtime captures from the full 4D app
tools/                  Author-time form generator, assets maker, validation helpers
tools/4d*               Provisioned validators (git-ignored; not app runtime)
output/                 Git-ignored scratch validation and generated data
DESIGN.md               Two concepts, selected concept and rationale
NOTES.md                Trial notes, failures, fixes, skill routes and evidence
```

`ASSIGNMENT.md` is the organizer's brief, kept unchanged.

## Evidence

Sanitized evidence is also copied to `/Users/miyako/Documents/GitHub/4d-brief-challenges/2026-12-25/evidence/art-gallery` as required. It includes the compile result, form checks, the self-test report, the reopen report, runtime screenshots, LSP output, and the notes with the tested commit.
