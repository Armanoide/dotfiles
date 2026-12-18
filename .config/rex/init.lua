-- Free Cmd+0..9 for AeroSpace workspaces (and Rex's default tab/font bindings).
for i = 0, 9 do
  rex.unbind("cmd+[Digit" .. i .. "]")
end

-- tmux-style prefix: Ctrl+Space then key.
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>p", "client.tab.previous")
for i = 1, 9 do
  rex.bind("ctrl+space>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+space>0", "client.navigate.back")
rex.bind("ctrl+space>space", "client.navigate.back")
rex.bind("ctrl+space>ctrl+h", "client.tab.previous")
rex.bind("ctrl+space>ctrl+l", "client.tab.next")
rex.bind("ctrl+space>x", "pane.close")
rex.bind("ctrl+space>z", "pane.zoom")
rex.bind("ctrl+space>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+space>left", "pane.resize", { direction = "left", amount = 5 })
rex.bind("ctrl+space>right", "pane.resize", { direction = "right", amount = 5 })
rex.bind("ctrl+space>up", "pane.resize", { direction = "up", amount = 5 })
rex.bind("ctrl+space>down", "pane.resize", { direction = "down", amount = 5 })
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
