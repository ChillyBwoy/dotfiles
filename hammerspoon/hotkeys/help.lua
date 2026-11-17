local MODIFIERS = { "ctrl", "alt", "cmd" }
local HELP, bindHotkey = require("lib.hotkeys").createHelpSection("General", MODIFIERS)
local M = { help = HELP }
local helpWindow
local escapeHotkey
local html

local MODIFIER_LABELS = {
  cmd = "⌘",
  alt = "⌥",
  ctrl = "⌃",
  shift = "⇧",
}

local KEY_LABELS = {
  Left = "←",
  Right = "→",
  Up = "↑",
  Down = "↓",
  ["-"] = "−",
}

local HTML_HEAD = [[
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <style>
    :root {
      color-scheme: dark;
      font-family: -apple-system, sans-serif;
    }

    * { box-sizing: border-box; }

    body {
      margin: 0;
      padding: 24px;
      color: #eee;
      background: #1b1b1b;
    }

    header {
      display: flex;
      align-items: baseline;
      justify-content: space-between;
      margin-bottom: 20px;
    }

    h1 {
      margin: 0;
      font-size: 24px;
    }

    .hint {
      color: #999;
      font-size: 13px;
    }

    .grid {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 20px 28px;
    }

    section {
      padding-top: 12px;
      border-top: 1px solid #444;
    }

    h2 {
      margin: 0 0 8px;
      color: #aaa;
      font-size: 13px;
      letter-spacing: 0.5px;
      text-transform: uppercase;
    }

    .shortcut {
      display: grid;
      grid-template-columns: 140px 1fr;
      align-items: center;
      min-height: 30px;
      gap: 12px;
    }

    .keys {
      display: flex;
      gap: 3px;
      white-space: nowrap;
    }

    kbd {
      display: inline-flex;
      min-width: 23px;
      height: 22px;
      padding: 0 6px;
      align-items: center;
      justify-content: center;
      border: 1px solid #555;
      border-radius: 4px;
      background: #2b2b2b;
      font: 13px -apple-system, sans-serif;
    }

    .action {
      color: #ccc;
      font-size: 13px;
    }
  </style>
</head>
<body>
  <header>
    <h1>Hammerspoon Hotkeys</h1>
    <div class="hint">Press Esc to close</div>
  </header>
  <div class="grid">
]]

local HTML_FOOT = [[
  </div>
</body>
</html>
]]

local function escapeHtml(value)
  return tostring(value)
    :gsub("&", "&amp;")
    :gsub("<", "&lt;")
    :gsub(">", "&gt;")
    :gsub('"', "&quot;")
    :gsub("'", "&#39;")
end

local function renderKey(value)
  return string.format("<kbd>%s</kbd>", escapeHtml(KEY_LABELS[value] or value))
end

local function renderShortcut(shortcut)
  local keys = {}

  for _, modifier in ipairs(shortcut.modifiers or {}) do
    table.insert(keys, renderKey(MODIFIER_LABELS[modifier] or modifier))
  end

  table.insert(keys, renderKey(shortcut.key))

  return string.format(
    '<div class="shortcut"><div class="keys">%s</div><div class="action">%s</div></div>',
    table.concat(keys),
    escapeHtml(shortcut.action)
  )
end

local function renderSection(section)
  local shortcuts = {}

  for _, shortcut in ipairs(section.shortcuts or {}) do
    table.insert(shortcuts, renderShortcut(shortcut))
  end

  return string.format(
    "<section><h2>%s</h2>%s</section>",
    escapeHtml(section.title),
    table.concat(shortcuts)
  )
end

local function buildHtml(modules)
  local sections = {}

  for _, module in ipairs(modules) do
    if module.help then
      table.insert(sections, renderSection(module.help))
    end
  end

  table.insert(sections, renderSection(HELP))

  return HTML_HEAD .. table.concat(sections, "\n") .. HTML_FOOT
end

local function windowFrame()
  local focusedWindow = hs.window.focusedWindow()
  local screen = focusedWindow and focusedWindow:screen() or hs.screen.mainScreen()
  local screenFrame = screen:frame()
  local width = math.min(900, screenFrame.w * 0.9)
  local height = math.min(740, screenFrame.h * 0.9)

  return {
    x = screenFrame.x + (screenFrame.w - width) / 2,
    y = screenFrame.y + (screenFrame.h - height) / 2,
    w = width,
    h = height,
  }
end

local function hideHelp()
  if helpWindow then
    helpWindow:hide()
  end

  if escapeHotkey then
    escapeHotkey:disable()
  end
end

local function toggleHelp()
  if helpWindow and helpWindow:isVisible() then
    hideHelp()
    return
  end

  if not helpWindow then
    local windowStyle = hs.webview.windowMasks.utility
      | hs.webview.windowMasks.HUD
      | hs.webview.windowMasks.titled
      | hs.webview.windowMasks.closable

    helpWindow = hs.webview.new(windowFrame())
      :windowStyle(windowStyle)
      :windowTitle("Hammerspoon Hotkeys")
      :closeOnEscape(true)
      :deleteOnClose(false)
      :windowCallback(function(action)
        if action == "closing" then
          escapeHotkey:disable()
        end
      end)
      :html(html)
  else
    helpWindow:frame(windowFrame())
  end

  helpWindow:show():bringToFront()
  helpWindow:hswindow():focus()
  escapeHotkey:enable()
end

function M.setup(modules)
  escapeHotkey = hs.hotkey.new({}, "escape", hideHelp)
  bindHotkey("/", "Toggle this reference", toggleHelp)
  html = buildHtml(modules)
end

return M
