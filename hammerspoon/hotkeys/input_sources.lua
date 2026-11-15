local MODIFIERS = { "cmd", "alt" }

local INPUT_SOURCES = {
  en = "com.apple.keylayout.US",
  ru = "com.apple.keylayout.Russian",
  ja = "com.apple.inputmethod.Kotoeri.RomajiTyping.Japanese",
}

local function switchInputSource(language)
  local previousApp = hs.application.frontmostApplication()
  local previousWindow = hs.window.focusedWindow()

  -- macOS can leave the old input source attached to a focused text field.
  -- Switching while Hammerspoon has focus and then restoring the window
  -- forces the field to recreate its input context with the new source.
  hs.focus()

  hs.timer.doAfter(0.05, function()
    local switched = hs.keycodes.currentSourceID(INPUT_SOURCES[language])

    hs.timer.doAfter(0.05, function()
      if previousWindow then
        previousWindow:focus()
      elseif previousApp then
        previousApp:activate()
      end

      if not switched then
        hs.alert.show(string.format("入力ソースを切り替えられませんでした: %s", language))
      end
    end)
  end)
end

hs.hotkey.bind(MODIFIERS, "1", function() switchInputSource("en") end)
hs.hotkey.bind(MODIFIERS, "2", function() switchInputSource("ru") end)
hs.hotkey.bind(MODIFIERS, "3", function() switchInputSource("ja") end)
