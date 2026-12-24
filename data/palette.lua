-- ROTTK-1 fixed 64-color retro strategy palette (0-indexed: [0]..[63])
-- Shared between Popup TUI rendering (init.lua) and portrait generator (tools/gen_portraits.py).

local colors = {
  -- [0..7] UI Backgrounds, Borders & Neutrals
  [0]  = "#0f1118", -- deep ink / shadow
  [1]  = "#1a1d28", -- panel bg dark
  [2]  = "#272c3c", -- panel bg mid
  [3]  = "#3a4054", -- border muted
  [4]  = "#586078", -- slate gray
  [5]  = "#8890a4", -- text muted
  [6]  = "#c8ccd8", -- text light
  [7]  = "#f6f2e4", -- parchment white / highlight

  -- [8..15] Terrain: Water, Plains, Forests, Mountains
  [8]  = "#142a48", -- deep river
  [9]  = "#1e426c", -- river mid
  [10] = "#306494", -- river shallow
  [11] = "#3e4e28", -- forest dark
  [12] = "#586c36", -- forest mid
  [13] = "#7a8848", -- plains olive
  [14] = "#a49c64", -- highland ochre
  [15] = "#5c4c3c", -- mountain rock

  -- [16..23] Faction Colors (7 active + 1 neutral/independent)
  [16] = "#2c8a4e", -- Shu-Han (jade green)
  [17] = "#345cb8", -- Wei (imperial blue)
  [18] = "#c83834", -- Wu (crimson)
  [19] = "#c89c28", -- Yuan Shao (gold)
  [20] = "#7e3a8c", -- Dong Zhuo (purple)
  [21] = "#288c98", -- Liu Biao (teal)
  [22] = "#b86428", -- Ma Teng (ochre orange)
  [23] = "#7c7a72", -- neutral / rebel

  -- [24..31] Skin Tones & Blush
  [24] = "#4e3024", -- skin shadow deep
  [25] = "#7a4c36", -- skin shadow warm
  [26] = "#a46c4e", -- skin tanned
  [27] = "#c88e6c", -- skin mid warm
  [28] = "#e0ac84", -- skin base
  [29] = "#f0cca4", -- skin highlight
  [30] = "#b85c48", -- lip / cheek warm
  [31] = "#9c3e32", -- reddish face (e.g. Guan Yu)

  -- [32..39] Hair, Beards & Dark Inks
  [32] = "#16141a", -- ink black
  [33] = "#28242e", -- charcoal black
  [34] = "#3e3844", -- dark slate hair
  [35] = "#58483c", -- dark brown hair
  [36] = "#7a6450", -- chestnut brown
  [37] = "#9c8c78", -- graying hair
  [38] = "#c4beb4", -- silver gray
  [39] = "#e8e4dc", -- white beard/hair

  -- [40..47] Armor, Metals & Gold Accents
  [40] = "#2c3440", -- iron dark
  [41] = "#4c5666", -- iron mid
  [42] = "#748094", -- steel bright
  [43] = "#a8b2c0", -- steel highlight
  [44] = "#684818", -- bronze dark
  [45] = "#a47420", -- bronze / antique gold
  [46] = "#d8a82e", -- gold bright
  [47] = "#f4dc6c", -- gold highlight

  -- [48..55] Robes, Fabrics & Silk (Warm/Cool)
  [48] = "#6c1c20", -- dark crimson robe
  [49] = "#9c282c", -- crimson silk
  [50] = "#1a3c28", -- dark green robe
  [51] = "#245c38", -- jade silk
  [52] = "#1c2c58", -- dark navy robe
  [53] = "#2c4688", -- royal blue silk
  [54] = "#58285c", -- plum robe
  [55] = "#88448c", -- violet silk

  -- [56..63] Additional Robes, Earth, Jade & Glow
  [56] = "#8c3c1c", -- rust robe
  [57] = "#d47c38", -- amber sash / flame
  [58] = "#4c7880", -- slate cyan
  [59] = "#78a8a4", -- pale jade
  [60] = "#c4a878", -- bamboo / scroll
  [61] = "#685844", -- earth brown
  [62] = "#a83848", -- rose accent (female ornaments)
  [63] = "#f8f4e8", -- crisp ivory
}

return {
  count = 64,
  indexed_from = 0,
  colors = colors,
  get = function(idx)
    return colors[idx] or colors[0]
  end,
}
