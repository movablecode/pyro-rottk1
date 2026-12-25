{
  name: "rottk-1"
  version: "0.122.135"
  description: "ROTTK-1: Three Kingdoms 2D grand strategy game (pyro.game 640x480 pixel renderer)"
  author: "movablecode"
  min_pyro: "0.8.4"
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
