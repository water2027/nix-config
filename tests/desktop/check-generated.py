"""Check the consumer-facing artifacts from a built current-host HM generation."""
import configparser
import json
import pathlib
import sys

root = pathlib.Path(sys.argv[1]) / "home-files/.config"
bars = json.loads((root / "waybar/config").read_text())
assert isinstance(bars, list) and bars, "Waybar expects bar objects, not a mainBar wrapper"
bar = bars[0]
assert bar["modules-left"] == ["hyprland/workspaces"], "workspace module lost to HM null defaults"
assert "clock" in bar["modules-right"] and "custom/power" in bar["modules-right"]
assert bar["modules-center"] == ["tray"]
assert bar["output"] == ["eDP-1", "Virtual-1"], "device override was lost"
assert isinstance(bar["custom/power"]["on-click"], str)

def check_plain_json(value):
    if isinstance(value, dict):
        assert "_type" not in value, "undischarged Nix module property in application JSON"
        for nested in value.values():
            check_plain_json(nested)
    elif isinstance(value, list):
        for nested in value:
            check_plain_json(nested)

check_plain_json(bars)
units = root / "systemd/user"
for unit in units.glob("desktop-*.service"):
    data = configparser.ConfigParser(interpolation=None, strict=False)
    data.read(unit)
    anchor = "niri.service" if unit.name.startswith("desktop-niri-") else "hyprland-session.target"
    assert data["Unit"]["PartOf"] == anchor
    assert data["Install"]["WantedBy"] == anchor
    assert "graphical-session.target" not in data["Install"]["WantedBy"]
print("generated Waybar JSON and session service boundaries: PASS")
