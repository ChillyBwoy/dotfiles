local modules = {
  (require("hotkeys.input_sources")),
  (require("hotkeys.tile_move")),
  (require("hotkeys.tile_windows")),
  (require("hotkeys.move")),
  (require("hotkeys.resize")),
}

require("hotkeys.help").setup(modules)
