-- Rex config (https://www.superlogical.com/rex/docs/customize/config.md).
-- Symlinked to ~/.config/rex/init.lua by mise.macos.toml [dotfiles].
-- Reload with `rex config reload` or "Reload Config" in Rex; validate with `rex config check`.
--
-- App settings (font, theme, copy on select, pane style) live in macOS
-- preferences, not here: rex.set only supports resume rules today. They're
-- applied by mac/rex/apply-settings.sh (`mise run bootstrap:rex-settings`).
-- Still set by hand: Terminal > Keyboard > Option key sends Alt.

---------------------------------------------------------------------------
-- Split resizing, matching Ghostty's defaults (cmd+ctrl+arrows, cmd+ctrl+=)
---------------------------------------------------------------------------

rex.bind("ctrl+cmd+left", "pane.resize", { direction = "left" })
rex.bind("ctrl+cmd+right", "pane.resize", { direction = "right" })
rex.bind("ctrl+cmd+up", "pane.resize", { direction = "up" })
rex.bind("ctrl+cmd+down", "pane.resize", { direction = "down" })
rex.bind("ctrl+cmd+=", "pane.balance")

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
