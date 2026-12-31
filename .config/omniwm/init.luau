--!strict
local wm = omniwm

-- b is workspace 10 (numeric IDs only).
for n = 1, 9 do
    wm.keymap.set("Command+" .. n, wm.cmd.switchWorkspace(n))
    wm.keymap.set("Command+Shift+" .. n, wm.cmd.moveToWorkspace(n))
end
wm.keymap.set("Command+B", wm.cmd.switchWorkspace(10))
wm.keymap.set("Command+Shift+B", wm.cmd.moveToWorkspace(10))
wm.keymap.set("Command+0", wm.cmd.switchWorkspace("back-and-forth"))
wm.keymap.set("Command+Shift+0", function(ctx)
    local p, m = ctx.placement, ctx.monitors
    if p and p.display and m and #m >= 2 and ctx.workspace then
        local direction = p.display == m[1].id and "right" or "left"
        wm.dispatch("workspace", "move-to-monitor", ctx.workspace, direction, { force = true })
    end
end, { reads = { "placement", "monitors" } })

wm.keymap.set("Command+H", wm.cmd.focus("left"))
wm.keymap.set("Command+J", wm.cmd.focus("down"))
wm.keymap.set("Command+K", wm.cmd.focus("up"))
wm.keymap.set("Command+L", wm.cmd.focus("right"))
wm.keymap.set("Command+Shift+H", wm.cmd.move("left"))
wm.keymap.set("Command+Shift+J", wm.cmd.move("down"))
wm.keymap.set("Command+Shift+K", wm.cmd.move("up"))
wm.keymap.set("Command+Shift+L", wm.cmd.move("right"))

-- Resize: Niri changes container span ±5%, Dwindle resizes the focused window.
local function resize(change: string, operation: "grow" | "shrink")
    return function(ctx)
        if ctx.layout == "dwindle" then
            wm.dispatch(wm.cmd.resizeFocused(operation))
        else
            wm.dispatch(wm.cmd.setContainerPrimarySpan(change))
        end
    end
end
wm.keymap.set("Command+Equal", resize("-5%", "shrink"))
wm.keymap.set("Command+Slash", resize("+5%", "grow"))

-- One-shot: each service action returns to normal mode.
local service = wm.keymap.mode("service", { oneShot = true })
wm.keymap.set("Command+Option+S", service)
wm.keymap.set("T", wm.cmd.setWorkspaceLayout("dwindle"), { mode = "service" })
wm.keymap.set("A", function(ctx)
    if ctx.layout ~= "niri" then
        wm.dispatch(wm.cmd.setWorkspaceLayout("niri"))
    end
    wm.dispatch(wm.cmd.toggleColumnTabbed())
end, { mode = "service" })
wm.keymap.set("R", wm.cmd.balanceSizes(), { mode = "service" })
wm.keymap.set("F", wm.cmd.toggleFocusedWindowFloating(), { mode = "service" })
wm.keymap.set("Down Arrow", wm.cmd.volumeDown(), { mode = "service" })
wm.keymap.set("Up Arrow", wm.cmd.volumeUp(), { mode = "service" })
wm.keymap.set("Shift+Down Arrow", wm.cmd.volumeMute(), { mode = "service" })

wm.on("workspace.active", function()
    wm.launch({ "/opt/homebrew/bin/sketchybar", "--trigger", "aerospace_workspace_change" })
end)

-- OmniWM does not launch sketchybar at login.
wm.timer({ afterSeconds = 3 }, function()
    wm.launch({ "/opt/homebrew/bin/sketchybar" })
end)
