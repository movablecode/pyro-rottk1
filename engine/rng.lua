-- engine/rng.lua — Deterministic seeded PRNG (Park-Miller Lehmer LCG)
-- Pure IEEE-754 double-exact arithmetic (a=48271, m=2147483647; a*(m-1) < 2^53)
-- Compatible with LuaJIT and Lua 5.1+.

local M = {}

local MOD = 2147483647
local MUL = 48271

local Rng = {}
Rng.__index = Rng

local function normalize_seed(seed)
  local s = math.floor(tonumber(seed) or 1)
  s = s % MOD
  if s <= 0 then
    s = s + MOD - 1
  end
  if s <= 0 then
    s = 1
  end
  return s
end

function M.new(seed)
  return setmetatable({
    seed = normalize_seed(seed),
    state = normalize_seed(seed),
  }, Rng)
end

-- Returns an integer in [1, 2147483646]
function Rng:next_u32()
  self.state = (self.state * MUL) % MOD
  return self.state
end

-- Returns a float in [0, 1)
function Rng:float()
  return (self:next_u32() - 1) / (MOD - 1)
end

-- Returns an integer in [min, max] (inclusive)
function Rng:range(min_v, max_v)
  min_v = math.floor(min_v)
  max_v = math.floor(max_v)
  if max_v <= min_v then
    return min_v
  end
  local span = max_v - min_v + 1
  return min_v + (self:next_u32() % span)
end

-- Picks one element uniformly from a non-empty array, or nil if empty
function Rng:pick(arr)
  if type(arr) ~= "table" or #arr == 0 then
    return nil
  end
  return arr[self:range(1, #arr)]
end

return M
