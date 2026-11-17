local M = {}

function M.createHelpSection(title, modifiers)
  local help = {
    title = title,
    shortcuts = {},
  }

  local function bindHotkey(key, action, callback)
    table.insert(help.shortcuts, {
      modifiers = modifiers,
      key = key,
      action = action,
    })

    return hs.hotkey.bind(modifiers, key, action, callback)
  end

  return help, bindHotkey
end

return M
