-- monitor settings
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@180",
    position = "0x0",
    scale    = 1,
})
-- layout
hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:alt_shift_toggle",
    },
})
-- binds
hl.bind("SUPER + T", hl.dsp.exec_cmd("Throne"))
hl.bind("SUPER + O", hl.dsp.exec_cmd("/opt/Antigravity-x64/antigravity"))
hl.bind("SUPER + I", hl.dsp.exec_cmd("steam"))
hl.bind("SUPER + U", hl.dsp.exec_cmd("telegram"))
hl.bind("SUPER + Y", hl.dsp.exec_cmd("legcord-bin"))







hl.env("QML2_IMPORT_PATH", "/home/zhenya/.local/lib64/qt6/qml")
hl.env("LD_LIBRARY_PATH", "/home/zhenya/.local/lib64")
-- autimatical start on turn on hyprland
hl.on("hyprland.start", function()
    hl.exec_cmd("gentoo-pipewire-launcher restart")
    hl.exec_cmd("/home/zhenya/.local/bin/caelestia-we-hook")
    hl.exec_cmd("sh -c 'i=0; while [ $i -lt 150 ]; do if qs -c caelestia ipc call lock lock >/dev/null 2>&1; then break; fi; i=$((i+1)); sleep 0.1; done'")
end)
