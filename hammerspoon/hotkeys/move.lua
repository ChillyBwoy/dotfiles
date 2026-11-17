local MOVE_STEP = 50
local MODIFIERS = { "ctrl", "alt", "cmd" }
local HELP, bindHotkey = require("lib.hotkeys").createHelpSection("Move Window", MODIFIERS)

local function moveWindow(xDirection, yDirection)
  local window = hs.window.focusedWindow()

  if not window then
    return
  end

  local frame = window:frame()
  frame.x = frame.x + xDirection * MOVE_STEP
  frame.y = frame.y + yDirection * MOVE_STEP
  window:setFrame(frame)
end

bindHotkey("Y", "Move window up-left", function() moveWindow(-1, -1) end)
bindHotkey("K", "Move window up", function() moveWindow(0, -1) end)
bindHotkey("U", "Move window up-right", function() moveWindow(1, -1) end)
bindHotkey("H", "Move window left", function() moveWindow(-1, 0) end)
bindHotkey("L", "Move window right", function() moveWindow(1, 0) end)
bindHotkey("B", "Move window down-left", function() moveWindow(-1, 1) end)
bindHotkey("J", "Move window down", function() moveWindow(0, 1) end)
bindHotkey("N", "Move window down-right", function() moveWindow(1, 1) end)

return { help = HELP }
