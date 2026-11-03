
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@74.97",
    position = "0x0",
    scale    = 1,
})

hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "1920x0",
    scale    = 1,
})

-- Monitor watcher
hl.on("hyprland.start", function()
    hl.exec_cmd(
        "python3 " .. os.getenv("HOME")
        .. "/.config/hypr/scripts/monitor-watch.py"
    )
end)
