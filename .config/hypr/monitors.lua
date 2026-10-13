hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "auto",
    scale    = "auto",
})

-- Monitor watcher
hl.on("hyprland.start", function()
    hl.exec_cmd(
        "python3 " .. os.getenv("HOME")
        .. "/.config/hypr/scripts/monitor-watch.py"
    )
end)
