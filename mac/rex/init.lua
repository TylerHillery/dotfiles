-- Rex config (https://www.superlogical.com/rex/docs/customize/config.md).
-- Symlinked to ~/.config/rex/init.lua by mise.macos.toml [dotfiles].
-- Reload with `rex config reload` or "Reload Config" in Rex; validate with `rex config check`.
--
-- App settings (font, theme, copy on select, pane style) live in macOS
-- preferences, not here: rex.set only supports resume rules today. They're
-- applied by mac/rex/apply-settings.sh (`mise run bootstrap:rex-settings`).
-- Still set by hand: Terminal > Keyboard > Option key sends Alt.

---------------------------------------------------------------------------
-- tmux (~/.tmux.conf), prefix ctrl+a
---------------------------------------------------------------------------

-- Let programs that use ctrl+a themselves still receive it.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

rex.bind("ctrl+a>r", "client.config.reload")

rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

rex.bind("ctrl+a>left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>down", "pane.resize", { amount = 5, direction = "down" })

-- tmux `bind -r` repeat: ctrl+a then ctrl+r enters, enter or escape leaves.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("repeat/k", "pane.focus", { direction = "up" })
rex.bind("repeat/j", "pane.focus", { direction = "down" })
rex.bind("repeat/h", "pane.focus", { direction = "left" })
rex.bind("repeat/l", "pane.focus", { direction = "right" })

rex.bind("repeat/left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/down", "pane.resize", { amount = 5, direction = "down" })

---------------------------------------------------------------------------
-- Ghostty vim key table (mac/vim.ghostty), entered with alt+v.
-- Ghostty's scroll actions have no Rex counterpart outside copy mode
-- (shift+cmd+c), so only search, copy, palette and exit carry over.
---------------------------------------------------------------------------

rex.mode("vim", { exclusive = true }) -- vim/catch_all=ignore
rex.bind("alt+v", "client.mode.enter", { name = "vim" })
rex.bind("vim//", "client.find.open")
rex.bind("vim/n", "client.find.next")
rex.bind("vim/v", "pane.copy")
rex.bind("vim/y", "pane.copy")
rex.bind("vim/shift+;", "client.palette.toggle")
rex.bind("vim/escape", "client.mode.exit")
rex.bind("vim/q", "client.mode.exit")
rex.bind("vim/i", "client.mode.exit")
