"""The bar's pop-ups: a small card under the bar's right end.

Shared by ~/.local/bin/weather, hardware and calendar. Running a pop-up
again closes it, as do Escape and a click anywhere outside the card, like
swaync's panel. The look follows the bar's (~/.config/waybar/style.css).
"""

import os
import sys

BASE_CSS = """
window { background-color: transparent; }
.card { background-color: #323232; color: #ffffff; font-family: monospace; font-size: 10pt;
        border: 1px solid #666666; margin: 24px 8px 0 0; }
.big { font-size: 18pt; }
.dim { color: #aaaaaa; }
.heading { font-weight: bold; margin-top: 8px; }
.footer { color: #aaaaaa; margin-top: 8px; }
"""


def _preload_layer_shell():
    """gtk4-layer-shell must be loaded before libwayland, so Python needs a preload."""
    lib = "libgtk4-layer-shell.so.0"  # no folder, since it differs per distro
    if lib not in os.environ.get("LD_PRELOAD", ""):
        os.environ["LD_PRELOAD"] = ":".join(filter(None, [lib, os.environ.get("LD_PRELOAD")]))
        os.execv(sys.executable, [sys.executable] + sys.argv)


def run(app_id, build, css="", on_key=None):
    """Open the pop-up, or close it if it's already open.

    build(box) fills the card's vertical box; GTK is loaded by then.
    on_key(keyval) handles keys other than Escape, returning True if used.
    """
    _preload_layer_shell()

    import gi
    gi.require_version("Gtk", "4.0")
    gi.require_version("Gdk", "4.0")
    gi.require_version("Gtk4LayerShell", "1.0")
    from gi.repository import Gdk, Gtk
    from gi.repository import Gtk4LayerShell as LayerShell

    def activate(app):
        # A second run reaches this instance instead of opening a second pop-up.
        if app.get_windows():
            app.quit()
            return
        provider = Gtk.CssProvider()
        provider.load_from_string(BASE_CSS + css)
        Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(), provider,
                                                  Gtk.STYLE_PROVIDER_PRIORITY_USER)
        win = Gtk.ApplicationWindow(application=app)
        LayerShell.init_for_window(win)
        LayerShell.set_namespace(win, app_id.rsplit(".", 1)[-1].lower())
        LayerShell.set_layer(win, LayerShell.Layer.TOP)
        # A transparent layer over the whole screen holds the card in the
        # top-right corner, so a click anywhere else closes it; it has the
        # keyboard while open, so Escape closes it.
        for edge in (LayerShell.Edge.TOP, LayerShell.Edge.BOTTOM,
                     LayerShell.Edge.LEFT, LayerShell.Edge.RIGHT):
            LayerShell.set_anchor(win, edge, True)
        LayerShell.set_exclusive_zone(win, -1)
        LayerShell.set_keyboard_mode(win, LayerShell.KeyboardMode.EXCLUSIVE)

        def key_pressed(controller, keyval, keycode, state):
            if keyval == Gdk.KEY_Escape:
                app.quit()
                return True
            return bool(on_key and on_key(keyval))
        keys = Gtk.EventControllerKey()
        keys.connect("key-pressed", key_pressed)
        win.add_controller(keys)

        def clicked(gesture, n, x, y):
            target = win.pick(x, y, Gtk.PickFlags.DEFAULT)
            if target is win or target is None:
                app.quit()
        click = Gtk.GestureClick()
        click.connect("pressed", clicked)
        win.add_controller(click)

        card = Gtk.Box(halign=Gtk.Align.END, valign=Gtk.Align.START)
        card.add_css_class("card")
        win.set_child(card)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        for side in ("top", "bottom", "start", "end"):
            getattr(box, f"set_margin_{side}")(14)
        card.append(box)

        build(box)
        win.present()

    app = Gtk.Application(application_id=app_id)
    app.connect("activate", activate)
    app.run([sys.argv[0]])


def label(text="", *classes, xalign=0.0):
    """A label with CSS classes; call only from inside build()."""
    from gi.repository import Gtk
    w = Gtk.Label(label=text, xalign=xalign)
    for c in classes:
        w.add_css_class(c)
    return w
