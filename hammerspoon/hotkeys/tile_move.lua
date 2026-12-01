local MODIFIERS = { "ctrl", "alt", "cmd" }
local HELP, bindHotkey = require("lib.hotkeys").createHelpSection("Window Placement", MODIFIERS)

local function tileWindow(xPosition, yPosition, widthRatio, heightRatio)
  local window = hs.window.focusedWindow()

  if not window then
    return
  end

  local screen = window:screen()

  if not screen then
    return
  end

  local screenFrame = screen:frame()

  window:setFrame({
    x = screenFrame.x + screenFrame.w * xPosition,
    y = screenFrame.y + screenFrame.h * yPosition,
    w = screenFrame.w * widthRatio,
    h = screenFrame.h * heightRatio,
  })
end

bindHotkey("Left", "Left half", function() tileWindow(0, 0, 0.5, 1) end)
bindHotkey("Right", "Right half", function() tileWindow(0.5, 0, 0.5, 1) end)
bindHotkey("Up", "Top half", function() tileWindow(0, 0, 1, 0.5) end)
bindHotkey("Down", "Bottom half", function() tileWindow(0, 0.5, 1, 0.5) end)

bindHotkey("U", "Top-left quarter", function() tileWindow(0, 0, 0.5, 0.5) end)
bindHotkey("I", "Top-right quarter", function() tileWindow(0.5, 0, 0.5, 0.5) end)
bindHotkey("J", "Bottom-left quarter", function() tileWindow(0, 0.5, 0.5, 0.5) end)
bindHotkey("K", "Bottom-right quarter", function() tileWindow(0.5, 0.5, 0.5, 0.5) end)

return { help = HELP }
