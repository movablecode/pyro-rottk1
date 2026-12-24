{
  name: "rottk-1"
  version: "0.115.0"
  description: "ROTTK-1: Three Kingdoms retro grand strategy game (Popup TUI, 64-color pixel art)"
  author: "movablecode"
  min_pyro: "0.6.0"
  entry: "init.lua"
  vm: "main"
  standalone: true

  activation: {
    on_command: {
      "rottk1:play"
    }
  }

  commands: {
    { id: "rottk1:play", desc: "ROTTK-1: Play" }
  }

  permissions: {}
}
