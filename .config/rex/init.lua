-- Free Cmd+0..9 for AeroSpace workspaces (and Rex's default tab/font bindings).
for i = 0, 9 do
  rex.unbind("cmd+[Digit" .. i .. "]")
end

-- tmux-style prefix: Ctrl+Space then key.
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>p", "client.tab.previous")
-- FR AZERTY: digits live on the Shift layer, so bind physical keys with Shift.
for i = 1, 9 do
  rex.bind("ctrl+space>shift+[Digit" .. i .. "]", "client.tab.goto", { index = i })
end
rex.bind("ctrl+space>shift+[Digit0]", "client.navigate.back")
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
-- Split right: | = Option+Shift+L on FR Mac, % = Shift+Quote.
rex.bind("ctrl+space>alt+shift+[KeyL]", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+[Quote]", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>,", "client.tab.rename")
rex.bind("ctrl+space>s", "session.switch")
rex.bind("ctrl+space>v", "pane.paste")
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
