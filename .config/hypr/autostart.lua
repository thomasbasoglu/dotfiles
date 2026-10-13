local vars = require("variables")
local quickshell = vars.quickshell

hl.on("hyprland.start", function ()
    hl.exec_cmd(quickshell)
end)
