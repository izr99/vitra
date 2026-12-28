# -*- coding: utf-8 -*-
"""Configuracion de dmgbuild para generar el instalador visual .dmg de VITRA."""

import os

app_path = defines.get("app", "build/macos/Build/Products/Release/VITRA.app")
app_name = os.path.basename(app_path)

format = "UDZO"
compression_level = 9
size = None

files = [app_path]
symlinks = {"Applications": "/Applications"}

# Fondo limpio nativo con flecha centrada (VITRA.app -> Applications).
background = "builtin-arrow"

# Icono del volumen montado usando el AppIcon compilado si existe.
icns_path = os.path.join(app_path, "Contents", "Resources", "AppIcon.icns")
if os.path.exists(icns_path):
    badge_icon = icns_path

show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
sidebar_width = 0

window_rect = ((200, 200), (640, 300))
default_view = "icon-view"
arrange_by = None
grid_offset = (0, 0)
grid_spacing = 100
scroll_position = (0, 0)
label_pos = "bottom"
text_size = 13
icon_size = 112

icon_locations = {
    app_name: (155, 130),
    "Applications": (485, 130),
}
