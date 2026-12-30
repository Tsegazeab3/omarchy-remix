-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Rebind Super + Tab to cycle monitors and warp mouse
-- (Previously bound to 'Next workspace' and 'Previous workspace')
hl.unbind("SUPER + TAB")
hl.unbind("SUPER + SHIFT + TAB")
-- Pointer jumps are off (cursor.no_warps, for Lan Mouse), but focus follows the pointer, so focus
-- sent to another monitor got pulled back. Bring the pointer along only when the monitor changes;
-- it lands mid-window, away from the screen edges Lan Mouse watches.
local function focus_with_pointer(target)
  hl.dispatch(hl.dsp.focus(target))
  local m, w = hl.get_active_monitor(), hl.get_active_window()
  if w and w.monitor then m = w.monitor end
  local under = hl.get_monitor_at_cursor()
  if not m or (under and under.name == m.name) then return end
  local x, y = m.x + m.width / m.scale / 2, m.y + m.height / m.scale / 2
  if w then x, y = w.at.x + w.size.x / 2, w.at.y + w.size.y / 2 end
  hl.dispatch(hl.dsp.cursor.move({ x = math.floor(x), y = math.floor(y) }))
end

-- Physical Alt+Tab (SUPER here, keys are swapped): with two or more monitors it toggles
-- between them; with only one it cycles windows like on Windows. Checked on every press, so it
-- works the same from the laptop keyboard and from the other PC's keyboard through Lan Mouse.
local function alt_tab(forward)
  return function()
    if #hl.get_monitors() > 1 then
      focus_with_pointer({ monitor = forward and "+1" or "-1" })
    elseif forward then
      hl.dispatch(hl.dsp.window.cycle_next())
      hl.dispatch(hl.dsp.window.bring_to_top())
    else
      hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom" }))
    end
  end
end
o.bind("SUPER + TAB", "Next monitor (or window)", alt_tab(true))
o.bind("SUPER + SHIFT + TAB", "Previous monitor (or window)", alt_tab(false))
-- Only physical Alt+Tab switches: take Omarchy's default physical Win+Tab
-- (ALT+TAB here) off. Switch monitors with Ctrl+Win+Tab (Omarchy default).
hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")

-- Tapping the physical Win key alone opens the Omarchy menu, but not after Win+Tab:
-- letting go of Win before Tab used to pop the menu (search bar) open.
omarchy_win_combo = false
local function mark_win_combo() omarchy_win_combo = true end
o.bind("ALT + TAB", nil, mark_win_combo, { non_consuming = true, transparent = true })
o.bind("ALT + SHIFT + TAB", nil, mark_win_combo, { non_consuming = true, transparent = true })
-- Reset only on a real new press of Win. A held key repeats its "pressed" event when it comes
-- from the Windows PC through Lan Mouse, and those repeats must not clear the Win+Tab mark.
omarchy_win_held = false
local function win_down()
  if not omarchy_win_held then omarchy_win_held = true; omarchy_win_combo = false end
end
local function win_up() omarchy_win_held = false end
local always = { non_consuming = true, transparent = true, ignore_mods = true }
o.bind("Alt_L", nil, win_down, always)
o.bind("Alt_R", nil, win_down, always)
o.bind("Alt_L", nil, win_up, { release = true, non_consuming = true, transparent = true, ignore_mods = true })
o.bind("Alt_R", nil, win_up, { release = true, non_consuming = true, transparent = true, ignore_mods = true })
local function menu_on_win_tap()
  if not omarchy_win_combo then hl.exec_cmd("omarchy-menu toggle") end
  omarchy_win_combo = false
end

-- Fuzzy window switcher (unbind default Quake console from grave)
hl.unbind("SUPER + grave")
hl.unbind("SUPER + GRAVE")
o.bind("SUPER + grave", "Window switcher", "omarchy-window-switcher")

-- Quake console (default agent / agy) moved to Super + comma (replaces notification action)
o.rebind("SUPER + comma", "Toggle Quake console", hl.dsp.workspace.toggle_special("qconsole"))

-- Unbind defaults on J, K, and L
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + L")

-- Vim-style pane navigation (Super + H/J/K/L)
o.bind("SUPER + H", "Focus on left window", function() focus_with_pointer({ direction = "l" }) end)
o.bind("SUPER + J", "Focus on below window", function() focus_with_pointer({ direction = "d" }) end)
o.bind("SUPER + K", "Focus on above window", function() focus_with_pointer({ direction = "u" }) end)
o.bind("SUPER + L", "Focus on right window", function() focus_with_pointer({ direction = "r" }) end)

-- Swap windows with Super + Shift + H/J/K/L
o.bind("SUPER + SHIFT + H", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))
o.bind("SUPER + SHIFT + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + L", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))

-- Move displaced actions to physical Windows key (which sends ALT)
o.bind("ALT + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("ALT + K", "Keybindings", "omarchy-menu-keybindings")
o.bind("ALT + L", "Toggle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("ALT + T", "Toggle Materialgram", "toggle-telegram")
o.bind("ALT + SHIFT + T", "Toggle Samsung Tab", "tab-toggle")
o.bind("ALT + D", "Toggle Screen Drawing", "wayscriber --daemon-toggle")
o.bind("SUPER + D", "Toggle Screen Drawing", "wayscriber --daemon-toggle")

-- Wayland Keyboard Pointer (P for Pointer, O for Drag)
o.bind("ALT + P", "Keyboard mouse pointer", "hypr-kbptr")
o.bind("ALT + O", "Keyboard mouse drag", "hypr-kbptr -d")

-- Unbind default Super + Space (which was triggered by Alt + Space)
hl.unbind("SUPER + SPACE")
-- Toggle keyboard layout (English / Amharic) with Space + Alt/Win
o.bind("SUPER + SPACE", "Switch keyboard layout", "hyprctl switchxkblayout current next")
o.bind("ALT + SPACE", "Switch keyboard layout", "hyprctl switchxkblayout current next")

-- Tap physical Windows key alone to toggle Omarchy menu
o.bind("ALT + Alt_L", "Omarchy menu", menu_on_win_tap, { release = true })
o.bind("ALT + Alt_R", "Omarchy menu", menu_on_win_tap, { release = true })

-- Local AI Scratchpad (SUPER + A)
o.bind("SUPER + A", "AI Scratchpad", "omarchy-launch-or-focus-tui --app-id=org.omarchy.ai-scratchpad ai-scratchpad")
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "AI File Editor", "omarchy-launch-or-focus-tui --app-id=org.omarchy.agy-scratchpad $HOME/.local/bin/super-fast-order")


-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Quick Order Scratchpad
o.bind("SUPER + Q", "Quick Order", "omarchy-launch-or-focus-tui --app-id=org.omarchy.agy-quick-order agy-quick-order")

-- Unbind Google Maps from SUPER + SHIFT + S
hl.unbind("SUPER + SHIFT + S")

-- Bind SUPER + SHIFT + S to move the current window to the scratchpad
o.bind("SUPER + SHIFT + S", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

-- Screenshot
o.bind("ALT + SHIFT + S", "Screenshot", "omarchy-capture-screenshot")
o.bind("ALT + S", "Extract text (OCR) from screenshot", "omarchy-capture-text")

-- flea --default: begin. Written by `flea --default`; `flea --default off` removes the block whole.
hl.unbind("SUPER + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", { launch = 'flea --gui' })
hl.unbind("SUPER + ALT + SHIFT + F")
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { launch = 'flea --gui "$(omarchy-cmd-terminal-cwd)"' })
-- flea --default: end.

-- flea --picker: begin. Written by `flea --picker`; `flea --picker off` removes the block whole.
o.window("com.thisisgm.flea.picker", { tag = "+floating-window" })
-- flea --picker: end.

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.bind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- Lid close: run through lid-close-handler so `lid-close-toggle` can make it do nothing.
-- (Replaces the default omarchy-system-lid-close binding.)
o.rebind("switch:on:Lid Switch", nil, "lid-close-handler", { locked = true })
o.rebind("switch:on:Apple SMC power/lid events", nil, "lid-close-handler", { locked = true })


-- Media track navigation (Alt + , / Alt + .)
o.bind("ALT + comma", "Previous track", { ipc = "media.previous" }, { locked = true })
o.bind("ALT + period", "Next track", { ipc = "media.next" }, { locked = true })

-- After a keyboard switch (workspace change or Alt+Tab), put the pointer in the middle of the
-- window that now has focus, so focus and pointer agree. Mid-window keeps it away from the screen
-- edges Lan Mouse watches. Skipped when the pointer is already inside that window.
local function pointer_to_active()
  local w = hl.get_active_window()
  if not w or not w.at or not w.size then return end
  local c = hl.get_cursor_pos and hl.get_cursor_pos()
  local cx, cy = c and (c.x or c[1]), c and (c.y or c[2])
  if cx and cy and cx >= w.at.x and cx < w.at.x + w.size.x and cy >= w.at.y and cy < w.at.y + w.size.y then return end
  hl.dispatch(hl.dsp.cursor.move({ x = math.floor(w.at.x + w.size.x / 2), y = math.floor(w.at.y + w.size.y / 2) }))
end
local function pointer_to_active_soon()
  hl.timer(pointer_to_active, { type = "oneshot", timeout = 30 })
end
hl.on("workspace.active", pointer_to_active_soon)
local function alt_tab_with_pointer(forward)
  local run = alt_tab(forward)
  return function() run(); pointer_to_active_soon() end
end
o.rebind("SUPER + TAB", "Next monitor (or window)", alt_tab_with_pointer(true))
o.rebind("SUPER + SHIFT + TAB", "Previous monitor (or window)", alt_tab_with_pointer(false))

-- MindGate Habits: type goals, get tasks in the Obsidian daily note
o.bind("SUPER + N", "MindPad", "$HOME/.local/bin/mindgate-habits --pad")
o.bind("SUPER + ALT + N", "Split goals into tasks", "$HOME/.local/bin/mindgate-habits --ask")
o.window({ class = "^mindgate-pad$", title = "^MindPad$" }, { float = true, center = true, size = { 1000, 660 } })
o.window({ class = "^mindgate-habits$", title = "^New tasks$" }, { float = true, center = true, size = { 620, 150 } })

-- Ctrl+W deletes the previous word in Brave/Chromium/Obsidian instead of closing the tab (close tabs with
-- Ctrl+Q). The bind is switched on only while a browser is focused, so other apps get the real Ctrl+W.
local ctrl_w_word = hl.bind("CTRL + W", function()
  hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "BackSpace", state = "down" }))
  hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "BackSpace", state = "up" }))
end, { description = "Delete word (browser)", repeating = true })
-- Ctrl+Q closes the tab (sends the browser its own Ctrl+W).
local ctrl_q_tab = hl.bind("CTRL + Q", function()
  hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "W", state = "down" }))
  hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "W", state = "up" }))
end, { description = "Close tab (browser)" })
local function ctrl_w_for_focused()
  local w = hl.get_active_window()
  local class = w and w.class and w.class:lower() or ""
  local browser = class:match("^brave") ~= nil or class:match("^chromium") ~= nil or class:match("obsidian") ~= nil
  ctrl_w_word:set_enabled(browser)
  ctrl_q_tab:set_enabled(browser)
end
hl.on("window.active", ctrl_w_for_focused)
ctrl_w_for_focused()
