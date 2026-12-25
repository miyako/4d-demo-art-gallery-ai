# Design notes — Atelier Seven

## The operator and the job

The operator is a gallery manager or registrar at a small independent gallery. They are not an accountant, but they are accountable for every consignment, every wall label and every split of a sale. Their daily jobs are:

- knowing what is physically in the gallery, what is promised to a show, and what is still available;
- telling an artist or a buyer the story of a work — where it has hung, who consigned it, what it costs;
- recording a sale honestly, with a commission split both parties can see and trust;
- producing a statement that adds up to the cent.

The old way is usually a spreadsheet plus a folder of images and a separate notes file. The risk is not only arithmetic: it is losing the connection between the object on the wall, its provenance and the money.

## Assumptions

- One gallery, one operator, one data file. Single-user desktop software.
- All consignments are in USD; commission is agreed per work and does not change for a sale once recorded.
- A sale is final. One work can have at most one sale.
- A work may hang in several exhibitions over time; the same work cannot be placed twice in the same exhibition. Placement is history and is not removed by a sale.
- A work is available when it has no sale, whether or not it hangs on a wall. "On the wall" is a subset of available works.
- Images are for recognition and atmosphere. The source of truth is the record; the image never carries the only copy of a price or status.

## Concept A — Ledger first

A dense, spreadsheet-like table of artworks, with a right-hand inspector and modal actions.

```
┌ Gallery inventory ───────────────────────────────┐
│ Search: [____________]   [+ Artwork] [Statement] │
├────┬──────────────┬────────────┬───────┬─────────┤
│ ID │ Title        │ Artist     │ Price │ Status  │
├────┼──────────────┼────────────┼───────┼─────────┤
│ 1  │ Tidal Memory │ M. Okonkwo │ 2,400 │ SOLD    │
│ 2  │ Low Tide IV  │ M. Okonkwo │ 1,000 │ ON WALL │
│ …  │              │            │       │         │
├────┴──────────────┴────────────┴───────┴─────────┤
│ Selected: Low Tide, Station IV  [Place] [Sell]   │
└──────────────────────────────────────────────────┘
```

Strengths: fast for a registrar who already knows the inventory, compact, easy to scan by title or status. Weaknesses: the gallery is a visual business, and this treats the images as secondary; the screen would look like an inventory system rather than an exhibition. It also gives no natural home to a selected work's story.

## Concept B — The exhibition wall (selected)

A picture-first wall, with the selected work's story and exact numbers in the same view and a small set of focused actions.

```
┌ Atelier Seven ───────── 4 available   2 on wall   2 sold ──────────┐
│                             [Add artwork] [Tutorial] [Statement] [Close] │
├───────────────────────────────┬───────────────────────────────────────┤
│ THE WALL                      │         ┌───────────────────┐           │
│ ┌───┬──────────────┬─────────┐│         │                   │           │
│ │IMG│ Aurora Archive│ T. Beck ││         │      artwork      │           │
│ ├───┼──────────────┼─────────┤│         │                   │           │
│ │IMG│ Harbour Study │ T. Beck ││         └───────────────────┘           │
│ │IMG│ Low Tide IV   │ M. ...  ││  AVAILABLE / ON WALL / SOLD  $1,000…   │
│ │IMG│ Night Orchard │ L. ...  ││  Provenance …                          │
│ │   │              │         ││  Placement & sale …                    │
│ └───┴──────────────┴─────────┘│  [Place in exhibition] [Record sale]   │
└───────────────────────────────┴───────────────────────────────────────┘
```

Strengths: the inventory is recognisable at a glance because works look like works, the story and the numbers belong to the same object, and the three counts are always in the header. The wall is the product. The modals keep the day-to-day forms short and let the wall stay visible underneath.

### Why B

The brief's learning focus is visual browsing backed by real state and exact money. Concept B makes that the literal structure of the screen: image first, but every picture is a row from the database, and every price and status is rebuilt from records. Concept A would have made the images decorative; B makes the records visible through the object.

B also exposes the concept that matters most for trust: the sale preview. The operator sees the exact split before committing, then sees the same split in the statement afterwards. That loop — wall, detail, action, statement — is what the interface is designed around.

## Distinctive interaction: the live exhibition wall

- The left list uses a fixed-height picture column and text columns for title, artist-year and "price / status". A work's state is always readable in words as well as colour.
- The selected work fills a right-hand story panel: image, title, artist and year, medium and dimensions, provenance, placement history and sale history.
- The header's three counts recompute from the records on every reload. They are not stored counters.
- Action buttons disappear when they do not apply: a work with a sale has **Record sale** and **Place in exhibition** disabled. The work cannot be sold twice from the UI, and the engine enforces it as a second line of defence.
- The sale modal previews `$300.00` and `$700.00` live for the acceptance values. It is the same exact integer arithmetic written to the record.
- The add-artwork modal follows the same pattern: the wall updates immediately, with the new work selected, so there is no "where did it go?" moment.
- The statement is a modal view, not a separate report generator: one artist row per consignor with totals, and the selected artist's individual sale lines below.

## States and edge cases

| State | Interface response |
|---|---|
| Empty data file | Empty wall with a friendly line; counters all 0; empty statement. |
| Seed already exists | Nothing is rewritten or duplicated. |
| Available work | AVAILABLE; both actions enabled; price and commission shown. |
| Work on one or more walls | ON WALL; both actions still enabled. |
| Sold work | SOLD with date and buyer; both write actions disabled; history shows exact split. |
| Invalid intake or sale | The modal stays open and shows the reason; no record is written. |
| Second sale attempt | Disabled in the UI; explicitly rejected by `Gallery_RecordSale` if called directly. |
| Duplicate placement | Rejected with a message naming the exhibition. |
| Missing image | The detail picture is simply empty; price and status are still present. Intake uses a neutral placeholder image. |
| Tutorial not finished | The wall opens normally; progress is in `/DATA/tutorial.json`. |
| Data file moved | Opening the project with the data file reopens the same state. |

## Visual identity

- **Palette:** deep navy `#14213C`, warm paper `#F2ECE0`, card `#FBF8F1`, ink `#232019`, muted `#6F6757`, terracotta accent `#B4512F`, gold `#E3B566`, fine rule `#DED6C5`.
- **Type:** Georgia for the brand and figures (the read of a letterpress catalogue), Avenir Next for labels and UI copy.
- **Layout:** a navy header band with a gold rule, a large paper field, a card with a terracotta top accent and fine rule. The modal forms repeat the same header, paper and accent language so they feel like the same desk.
- **Tone:** quiet, editorial, specific. Sample artist names, works and buyer names are invented. No external brand marks or stock photography.
- **Accessibility:** state is written in words, not colour alone; buttons are disabled or enabled with the state; form fields have explicit labels and placeholders; the list supports arrow-key navigation; a default button accepts Return only inside a confirm-style modal.

## What I would do next

1. Externalise all display strings through XLIFF and add locale-aware date and money formatting (the current limitation is intentional and recorded in README).
2. Add artwork editing and image upload; the intake flow already stores a neutral placeholder.
3. Add a printable/exportable statement (PDF) and a search/filter on the wall for larger inventories.
4. Add a unique database constraint on `Sales.artworkID` and a multi-user conflict strategy. The engine check is correct for the single-user product, but a constraint would make the rule structural.
5. Add an "undo last placement" or unplace action if gallery practice needs it; currently placement is append-only history.
