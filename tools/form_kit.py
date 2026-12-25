#!/usr/bin/env python3
"""Small helpers used by build_forms.py to emit .4DForm JSON for Atelier Seven.

Keeping the palette and type scale in one place makes the four forms visually
consistent. The generated forms are committed; this script is only the author's
tool, never needed at runtime.
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
FORMS = ROOT / "Project" / "Sources" / "Forms"

NAVY = "#14213C"
PAPER = "#F2ECE0"
CARD = "#FBF8F1"
INK = "#232019"
MUTED = "#6F6757"
ACCENT = "#B4512F"
GOLD = "#E3B566"
LINE = "#DED6C5"
WHITE = "#FDF9F0"
DISPLAY = "Georgia"
UI = "Avenir Next"


def form(window_title, width, height, events, min_width=None, min_height=None,
         sizing_x="fixed", sizing_y="fixed", margins=(0, 0)):
    """Return the form-level skeleton with an empty page 0 and page 1."""
    f = {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": sizing_x,
        "windowSizingY": sizing_y,
        "windowMinWidth": min_width if min_width is not None else width,
        "windowMinHeight": min_height if min_height is not None else height,
        "windowMaxWidth": width if sizing_x == "fixed" else 32767,
        "windowMaxHeight": 32767,
        "rightMargin": margins[0],
        "bottomMargin": margins[1],
        "events": events,
        "windowTitle": window_title,
        "destination": "detailScreen",
        "colorScheme": "light",
        "width": width,
        "height": height,
        "method": "method.4dm",
        "menuBar": "Menu Bar #1",
        "pages": [{"objects": {}}, {"objects": {}}],
    }
    return f


def rect(left, top, width, height, fill, stroke="transparent", radius=0,
         sx=None, sy=None, stroke_width=0):
    o = {"type": "rectangle", "left": left, "top": top, "width": width,
         "height": height, "fill": fill, "stroke": stroke}
    if stroke_width:
        o["strokeWidth"] = stroke_width
    if radius:
        o["borderRadius"] = radius
    if sx:
        o["sizingX"] = sx
    if sy:
        o["sizingY"] = sy
    return o


def text(left, top, width, height, value, size=12, color=INK, weight="normal",
         family=UI, align="left", valign="top", sx=None, sy=None, italic=False):
    o = {"type": "text", "left": left, "top": top, "width": width,
         "height": height, "text": value, "stroke": color,
         "fontFamily": family, "fontSize": size, "fontWeight": weight,
         "textAlign": align, "verticalAlign": valign}
    if italic:
        o["fontStyle"] = "italic"
    if sx:
        o["sizingX"] = sx
    if sy:
        o["sizingY"] = sy
    return o


def display(left, top, width, height, source, size=12, color=INK,
            weight="normal", family=UI, align="left", valign="top",
            fill=CARD, multiline="no", sx=None, sy=None, italic=False,
            wrap=False, bar="hidden"):
    """A read-only input that shows a Form expression (text objects cannot bind)."""
    o = {"type": "input", "left": left, "top": top, "width": width,
         "height": height, "dataSource": source, "dataSourceTypeHint": "text",
         "enterable": False, "focusable": False, "hideFocusRing": True,
         "borderStyle": "none", "fill": fill, "stroke": color,
         "fontFamily": family, "fontSize": size, "fontWeight": weight,
         "textAlign": align, "verticalAlign": valign, "multiline": multiline}
    if wrap:
        o["wordwrap"] = "normal"
        o["scrollbarVertical"] = bar
    if italic:
        o["fontStyle"] = "italic"
    if sx:
        o["sizingX"] = sx
    if sy:
        o["sizingY"] = sy
    return o


def entry(left, top, width, height, source, placeholder="", size=14,
          fill="#FFFDF8", events=None, align="left"):
    """An editable single-line input."""
    o = {"type": "input", "left": left, "top": top, "width": width,
         "height": height, "dataSource": source, "dataSourceTypeHint": "text",
         "multiline": "no", "enterable": True, "borderStyle": "solid",
         "fill": fill, "stroke": INK, "fontFamily": UI, "fontSize": size,
         "textAlign": align}
    if placeholder:
        o["placeholder"] = placeholder
    if events:
        o["events"] = events
    return o


def entry_multi(left, top, width, height, source, placeholder="", size=13,
                fill="#FFFDF8", events=None):
    """An editable multi-line input for longer notes such as provenance."""
    o = entry(left, top, width, height, source, placeholder=placeholder, size=size,
              fill=fill, events=events)
    o["multiline"] = "yes"
    o["scrollbarVertical"] = "automatic"
    return o


def button(left, top, width, height, title, style="flat", default=False,
           action=None, stroke=INK, size=13, weight="normal", sx=None, sy=None):
    o = {"type": "button", "left": left, "top": top, "width": width,
         "height": height, "text": title, "style": style,
         "fontFamily": UI, "fontSize": size, "fontWeight": weight,
         "stroke": stroke}
    if default:
        o["defaultButton"] = True
    if action:
        o["action"] = action
    if sx:
        o["sizingX"] = sx
    if sy:
        o["sizingY"] = sy
    return o


def picture_input(left, top, width, height, source, fill="#EDE6D8"):
    """Read-only picture display bound to a Form expression."""
    return {"type": "input", "left": left, "top": top, "width": width,
            "height": height, "dataSource": source,
            "dataSourceTypeHint": "picture", "enterable": False,
            "focusable": False, "hideFocusRing": True, "borderStyle": "none",
            "multiline": "no", "pictureFormat": "proportionalCenter", "fill": fill}


def column(name, source, width, title, min_width=None, hint=None,
           picture_format=None, header=True, align=None, method=None):
    c = {"name": name, "dataSource": source, "width": width,
         "minWidth": min_width if min_width is not None else width,
         "truncateMode": "none", "enterable": False}
    if hint:
        c["dataSourceTypeHint"] = hint
    if picture_format:
        c["pictureFormat"] = picture_format
    if align:
        c["textAlign"] = align
    if method:
        c["method"] = method
    if header:
        c["header"] = {"name": "hdr" + name, "text": title, "truncateMode": "none",
                       "stroke": MUTED, "fontFamily": UI, "fontSize": 10,
                       "fontWeight": "bold"}
    return c


def listbox(left, top, width, height, source, current, cols, row_height="28px",
            events=None, show_headers=True, header_height="26px",
            sx=None, sy=None, fill=CARD, alternate="#F4EEE2", trigger=None):
    o = {"type": "listbox", "left": left, "top": top, "width": width,
         "height": height, "listboxType": "collection", "dataSource": source,
         "currentItemSource": current, "selectionMode": "single",
         "rowHeight": row_height, "verticalAlign": "middle",
         "resizingMode": "legacy", "showHeaders": show_headers,
         "showFooters": False, "scrollbarHorizontal": "hidden",
         "scrollbarVertical": "automatic", "fill": fill,
         "alternateFill": alternate, "stroke": LINE, "columns": cols}
    if show_headers:
        o["headerHeight"] = header_height
    if events:
        o["events"] = events
    if sx:
        o["sizingX"] = sx
    if sy:
        o["sizingY"] = sy
    return o


def add(f, entries):
    """entries: list of (name, object) pairs added to page 1 in order."""
    page = f["pages"][1]["objects"]
    for name, obj in entries:
        page[name] = obj
    return f


def save(name, f):
    folder = FORMS / name
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / "form.4DForm"
    path.write_text(json.dumps(f, ensure_ascii=False, indent="\t") + "\n",
                    encoding="utf-8")
    print("wrote", path)
