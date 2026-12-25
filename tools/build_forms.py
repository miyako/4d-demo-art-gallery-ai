#!/usr/bin/env python3
"""Generates the Atelier Seven .4DForm files. Run: python3 tools/build_forms.py

The four forms are a fixed-width, height-resizable desktop layout:
GalleryWall (the main event), GalleryPlace and GallerySale (modal actions),
GalleryStatement (the commission report) and GalleryTutorial (the guided tour).
"""
import sys
import pathlib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from form_kit import *  # noqa: E402,F401,F403


def build_wall():
    f = form("Atelier Seven - Exhibition Wall", 1360, 820,
             ["onLoad", "onSelectionChange", "onClick"],
             min_width=1360, min_height=800, sizing_x="fixed", sizing_y="variable")
    o = []
    # --- header -------------------------------------------------------------
    o.append(("bgPaper", rect(0, 0, 1360, 820, PAPER, sx="grow", sy="grow")))
    o.append(("bandTop", rect(0, 0, 1360, 100, NAVY, sx="grow")))
    o.append(("bandRule", rect(0, 100, 1360, 3, GOLD, sx="grow")))
    o.append(("brandName", text(30, 14, 420, 40, "ATELIER SEVEN", 27, WHITE, "bold", DISPLAY)))
    o.append(("brandSub", text(32, 58, 560, 20, "CONSIGNMENT DESK  /  EXHIBITION WALL", 10, "#BFC7D6", "bold")))
    o.append(("statAvailable", display(712, 16, 130, 42, "Form.stats.availableText", 30, GOLD,
                                       "bold", DISPLAY, fill=NAVY)))
    o.append(("statAvailableLabel", text(714, 60, 160, 18, "AVAILABLE WORKS", 9, "#BFC7D6", "bold")))
    o.append(("statOnWall", display(862, 16, 120, 42, "Form.stats.onWallText", 30, GOLD,
                                    "bold", DISPLAY, fill=NAVY)))
    o.append(("statOnWallLabel", text(864, 60, 140, 18, "ON THE WALL", 9, "#BFC7D6", "bold")))
    o.append(("statSold", display(992, 16, 80, 42, "Form.stats.soldText", 30, GOLD,
                                  "bold", DISPLAY, fill=NAVY)))
    o.append(("statSoldLabel", text(994, 60, 80, 18, "SOLD", 9, "#BFC7D6", "bold")))
    o.append(("btnTutorial", button(1082, 28, 84, 34, "Tutorial", "toolbar", stroke=WHITE)))
    o.append(("btnStatement", button(1172, 28, 98, 34, "Statement", "toolbar", stroke=WHITE)))
    o.append(("btnQuit", button(1276, 28, 62, 34, "Close", "toolbar", stroke=WHITE)))

    # --- the wall -----------------------------------------------------------
    o.append(("wallLabel", text(24, 108, 300, 18, "THE WALL", 10, MUTED, "bold")))
    o.append(("wallHint", text(520, 108, 294, 18, "SELECT A WORK TO READ ITS STORY", 9, MUTED,
                               "bold", UI, "right")))
    cols = [
        column("colThumb", "This.thumb", 122, "", hint="picture",
               picture_format="proportionalCenter"),
        column("colTitle", "This.title", 290, "TITLE"),
        column("colArtist", "This.artistLine", 190, "ARTIST"),
        column("colPrice", "This.priceLine", 173, "PRICE / STATUS"),
    ]
    o.append(("lbWall", listbox(24, 132, 790, 620, "Form.rows", "Form.selected", cols,
                                row_height="110px", events=["onSelectionChange"],
                                sy="grow")))
    o.append(("emptyHint", display(120, 360, 600, 40, "Form.emptyMessage", 14, MUTED,
                                   "normal", DISPLAY, "center", "middle", fill=PAPER)))

    # --- detail panel -------------------------------------------------------
    o.append(("detailCard", rect(830, 132, 506, 620, CARD, LINE, 14, sy="grow")))
    o.append(("detailAccent", rect(830, 132, 506, 4, ACCENT, radius=2)))
    o.append(("detailPhoto", picture_input(848, 146, 470, 200, "Form.detail.thumb")))
    o.append(("detailStatus", display(1088, 152, 214, 22, "Form.detail.statusLabel", 10, ACCENT,
                                      "bold", UI, "right", "middle")))
    o.append(("detailTitle", display(848, 354, 470, 44, "Form.detail.title", 20, NAVY, "bold",
                                     DISPLAY, multiline="yes", wrap=True)))
    o.append(("detailArtist", display(848, 400, 470, 20, "Form.detail.artistLine", 13, "#4C463A",
                                      italic=True)))
    o.append(("detailMedium", display(848, 424, 470, 20, "Form.detail.mediumLine", 11, MUTED)))
    o.append(("detailPrice", display(848, 450, 240, 32, "Form.detail.priceText", 21, NAVY, "bold",
                                     DISPLAY)))
    o.append(("detailCommission", display(1054, 458, 264, 22, "Form.detail.commissionLine", 11,
                                          MUTED, align="right")))
    o.append(("detailStatusLine", display(848, 486, 470, 20, "Form.detail.statusLine", 11, "#4C463A")))
    o.append(("detailRule", rect(848, 512, 470, 1, LINE)))
    o.append(("detailProvLabel", text(848, 520, 300, 16, "PROVENANCE", 9, "#9A8A6E", "bold")))
    o.append(("detailProv", display(848, 538, 470, 34, "Form.detail.provenance", 11, INK,
                                    multiline="yes", wrap=True)))
    o.append(("detailHistLabel", text(848, 578, 300, 16, "PLACEMENT & SALE", 9, "#9A8A6E", "bold")))
    o.append(("detailHistory", display(848, 596, 470, 64, "Form.detail.historyText", 11, INK,
                                       multiline="yes", wrap=True)))
    o.append(("btnPlace", button(848, 704, 232, 34, "Place in exhibition", "flat", stroke=NAVY,
                                 weight="bold", sy="move")))
    o.append(("btnSell", button(1092, 704, 226, 34, "Record sale", "regular", stroke=WHITE,
                                weight="bold", sy="move")))

    # --- footer -------------------------------------------------------------
    o.append(("statusMessage", display(24, 766, 1040, 24, "Form.statusMessage", 12, "#4C463A",
                                       fill=PAPER, sy="move")))
    o.append(("statusHint", text(1070, 768, 266, 20, "Click a work or use the arrow keys", 10, MUTED,
                                 align="right", sy="move")))
    return f, o


def build_place():
    f = form("Place in an exhibition", 700, 560, ["onLoad", "onSelectionChange", "onClick"])
    o = []
    o.append(("bgPaper", rect(0, 0, 700, 560, PAPER)))
    o.append(("bandTop", rect(0, 0, 700, 84, NAVY)))
    o.append(("bandRule", rect(0, 84, 700, 3, GOLD)))
    o.append(("heading", text(28, 14, 500, 28, "PLACE IN AN EXHIBITION", 18, WHITE, "bold", DISPLAY)))
    o.append(("pArtTitle", display(28, 48, 644, 24, "Form.artworkTitle", 12, "#BFC7D6", fill=NAVY)))
    o.append(("lblChoose", text(28, 102, 400, 18, "1. CHOOSE AN EXHIBITION", 10, MUTED, "bold")))
    cols = [
        column("colTitle", "This.title", 248, "EXHIBITION"),
        column("colDates", "This.datesText", 190, "DATES"),
        column("colPlaced", "This.placedText", 171, "ON THE WALL"),
    ]
    o.append(("lbExhibitions", listbox(28, 124, 644, 210, "Form.exhibitions", "Form.selected",
                                       cols, row_height="36px", events=["onSelectionChange"])))
    o.append(("lblWall", text(28, 348, 400, 18, "2. NAME THE WALL POSITION", 10, MUTED, "bold")))
    o.append(("inpWall", entry(28, 368, 360, 32, "Form.wallLabel",
                               placeholder="e.g. North wall - 03")))
    o.append(("wallHint", text(404, 368, 268, 42,
                               "Free text printed on the wall label. Leave blank for 'Wall unassigned'.",
                               11, MUTED)))
    o.append(("message", display(28, 420, 644, 52, "Form.message", 12, ACCENT, "normal",
                                 multiline="yes", wrap=True, fill=PAPER)))
    o.append(("btnCancel", button(28, 500, 130, 34, "Cancel", "flat", action="cancel", stroke=NAVY)))
    o.append(("btnPlaceWork", button(528, 500, 144, 34, "Place work", "regular", default=True,
                                     stroke=WHITE, weight="bold")))
    return f, o


def build_sale():
    f = form("Record a sale", 700, 640, ["onLoad", "onDataChange", "onClick"])
    o = []
    o.append(("bgPaper", rect(0, 0, 700, 640, PAPER)))
    o.append(("bandTop", rect(0, 0, 700, 84, NAVY)))
    o.append(("bandRule", rect(0, 84, 700, 3, GOLD)))
    o.append(("heading", text(28, 14, 500, 28, "RECORD A SALE", 18, WHITE, "bold", DISPLAY)))
    o.append(("pArtTitle", display(28, 48, 644, 24, "Form.artworkTitle", 12, "#BFC7D6", fill=NAVY)))
    o.append(("lblGross", text(28, 102, 260, 18, "SALE AMOUNT (USD)", 10, MUTED, "bold")))
    o.append(("inpGross", entry(28, 122, 240, 36, "Form.grossText", placeholder="1000.00",
                               size=18, events=["onDataChange"])))
    o.append(("lblComm", text(292, 102, 260, 18, "GALLERY COMMISSION (%)", 10, MUTED, "bold")))
    o.append(("inpCommission", entry(292, 122, 150, 36, "Form.commissionText",
                                     placeholder="30", size=18, events=["onDataChange"])))
    o.append(("commHint", text(462, 122, 210, 40, "30 means 30%. The split is rounded half-up to the cent.",
                               10, MUTED)))
    o.append(("lblBuyer", text(28, 174, 400, 18, "BUYER OR COLLECTION", 10, MUTED, "bold")))
    o.append(("inpBuyer", entry(28, 194, 644, 32, "Form.buyerName",
                                placeholder="e.g. Trial Buyer")))
    o.append(("previewCard", rect(28, 244, 644, 152, CARD, LINE, 12)))
    o.append(("lblSplit", text(48, 256, 400, 16, "THE SPLIT - EXACT TO THE CENT", 10, MUTED, "bold")))
    o.append(("lblGallery", text(48, 280, 260, 18, "Gallery commission", 12, INK)))
    o.append(("previewCommission", display(48, 300, 270, 36, "Form.previewCommission", 24, ACCENT,
                                           "bold", DISPLAY, fill=CARD)))
    o.append(("lblArtist", text(356, 280, 260, 18, "Artist proceeds", 12, INK)))
    o.append(("previewProceeds", display(356, 300, 290, 36, "Form.previewProceeds", 24, "#1F6F5C",
                                         "bold", DISPLAY, fill=CARD)))
    o.append(("previewNote", display(48, 352, 604, 24, "Form.previewNote", 11, MUTED, fill=CARD)))
    o.append(("message", display(28, 414, 644, 48, "Form.message", 12, ACCENT, "normal",
                                 multiline="yes", wrap=True, fill=PAPER)))
    o.append(("btnCancel", button(28, 540, 130, 34, "Cancel", "flat", action="cancel", stroke=NAVY)))
    o.append(("btnRecord", button(528, 540, 144, 34, "Record sale", "regular", default=True,
                                  stroke=WHITE, weight="bold")))
    return f, o


def build_statement():
    f = form("Atelier Seven - Commission Statement", 1000, 640,
             ["onLoad", "onSelectionChange", "onClick"])
    o = []
    o.append(("bgPaper", rect(0, 0, 1000, 640, PAPER)))
    o.append(("bandTop", rect(0, 0, 1000, 88, NAVY)))
    o.append(("bandRule", rect(0, 88, 1000, 3, GOLD)))
    o.append(("heading", text(30, 14, 600, 32, "COMMISSION STATEMENT", 20, WHITE, "bold", DISPLAY)))
    o.append(("sub", text(30, 48, 600, 20, "Every recorded sale, by artist. Amounts in USD.", 11,
                          "#BFC7D6")))
    o.append(("asOf", display(740, 46, 232, 22, "Form.asOf", 11, "#BFC7D6", align="right",
                              fill=NAVY)))
    totals = [
        ("lblTotalWorks", "WORKS SOLD", "Form.totalWorks", 30, 140),
        ("lblTotalGross", "GROSS SALES", "Form.totalGross", 190, 210),
        ("lblTotalComm", "GALLERY COMMISSION", "Form.totalCommission", 420, 240),
        ("lblTotalProc", "ARTIST PROCEEDS", "Form.totalProceeds", 680, 290),
    ]
    for name, label, source, x, w in totals:
        o.append((name + "Label", text(x, 104, w, 16, label, 9, MUTED, "bold")))
        o.append((name, display(x, 120, w, 36, source, 24, NAVY, "bold", DISPLAY, fill=PAPER)))
    o.append(("lblByArtist", text(30, 168, 400, 16, "BY ARTIST", 10, MUTED, "bold")))
    acols = [
        column("colName", "This.name", 250, "ARTIST"),
        column("colWorks", "This.worksText", 100, "WORKS"),
        column("colGross", "This.grossText", 130, "GROSS"),
        column("colComm", "This.commissionText", 210, "COMMISSION"),
        column("colProc", "This.proceedsText", 235, "PROCEEDS"),
    ]
    o.append(("lbArtists", listbox(30, 188, 940, 148, "Form.rows", "Form.selected", acols,
                                   row_height="30px", events=["onSelectionChange"])))
    o.append(("lblSales", text(30, 348, 500, 16, "SALES FOR THE SELECTED ARTIST", 10, MUTED, "bold")))
    scols = [
        column("colWork", "This.title", 260, "WORK"),
        column("colDate", "This.saleDateText", 100, "DATE"),
        column("colBuyer", "This.buyer", 190, "BUYER"),
        column("colGross2", "This.grossText", 110, "GROSS"),
        column("colComm2", "This.commissionText", 140, "COMMISSION"),
        column("colProc2", "This.proceedsText", 125, "PROCEEDS"),
    ]
    o.append(("lbSales", listbox(30, 368, 940, 160, "Form.sales", "Form.selectedSale", scols,
                                 row_height="28px")))
    o.append(("note", display(30, 542, 940, 24, "Form.note", 11, MUTED, fill=PAPER)))
    o.append(("btnRefresh", button(30, 580, 130, 34, "Refresh", "flat", stroke=NAVY)))
    o.append(("btnClose", button(840, 580, 130, 34, "Close", "regular", stroke=WHITE,
                                 weight="bold")))
    return f, o


def build_tutorial():
    f = form("Atelier Seven - Guided Walk-through", 760, 560, ["onLoad", "onClick"])
    o = []
    o.append(("bgPaper", rect(0, 0, 760, 560, PAPER)))
    o.append(("bandTop", rect(0, 0, 760, 76, NAVY)))
    o.append(("bandRule", rect(0, 76, 760, 3, GOLD)))
    o.append(("heading", text(28, 14, 500, 26, "GUIDED WALK-THROUGH", 16, WHITE, "bold", DISPLAY)))
    o.append(("progress", display(540, 28, 192, 22, "Form.progress", 12, "#BFC7D6", "bold", UI,
                                  "right", fill=NAVY)))
    o.append(("stepTitle", display(28, 94, 704, 38, "Form.stepTitle", 20, NAVY, "bold", DISPLAY,
                                   fill=PAPER)))
    o.append(("cardBody", rect(24, 136, 712, 296, CARD, LINE, 12)))
    o.append(("stepBody", display(44, 152, 672, 264, "Form.stepBody", 13, INK, "normal", UI,
                                  multiline="yes", wrap=True, fill=CARD, bar="automatic")))
    o.append(("tip", display(28, 444, 704, 26, "Form.tip", 11, MUTED, "normal", UI,
                             fill=PAPER)))
    o.append(("btnReplay", button(28, 492, 110, 34, "Replay", "flat", stroke=NAVY)))
    o.append(("btnBack", button(146, 492, 110, 34, "Back", "flat", stroke=NAVY)))
    o.append(("btnSkip", button(264, 492, 120, 34, "Skip tour", "flat", stroke=ACCENT)))
    o.append(("btnNext", button(624, 492, 110, 34, "Next", "regular", default=True,
                                stroke=WHITE, weight="bold")))
    return f, o


if __name__ == "__main__":
    for name, builder in (("GalleryWall", build_wall), ("GalleryPlace", build_place),
                          ("GallerySale", build_sale), ("GalleryStatement", build_statement),
                          ("GalleryTutorial", build_tutorial)):
        f, o = builder()
        add(f, o)
        save(name, f)
