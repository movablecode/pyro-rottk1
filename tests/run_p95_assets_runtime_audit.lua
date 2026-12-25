-- tests/run_p95_assets_runtime_audit.lua — P95: Full Assets, Portraits & Lua Bytecode Compilation Audit
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local function list_lua_files(dir)
  local out = {}
  local p = io.popen('ls -1 "' .. dir .. '" 2>/dev/null')
  if not p then return out end
  for name in p:lines() do
    if name:match("%.lua$") then
      out[#out + 1] = dir .. "/" .. name
    end
  end
  p:close()
  table.sort(out)
  return out
end

-- 1. Every .lua file under engine/, src/, data/, and root init.lua compiles cleanly via loadfile
local lua_files = { "init.lua" }
for _, d in ipairs({ "engine", "src", "data" }) do
  for _, f in ipairs(list_lua_files(d)) do
    lua_files[#lua_files + 1] = f
  end
end

local compile_errs = {}
local tui_refs = {}
for _, path in ipairs(lua_files) do
  local chunk, err = loadfile(path)
  if not chunk then
    compile_errs[#compile_errs + 1] = path .. ": " .. tostring(err)
  end
  -- Check non-comment pyro.tui references only in init.lua, src/, engine/
  if path == "init.lua" or path:match("^src/") or path:match("^engine/") then
    local fh = io.open(path, "r")
    if fh then
      for line in fh:lines() do
        local code = line:gsub("%-%-.*$", "")
        if code:find("pyro.tui", 1, true) then
          tui_refs[#tui_refs + 1] = path
          break
        end
      end
      fh:close()
    end
  end
end
check("all lua files compiled cleanly via loadfile", #compile_errs == 0, table.concat(compile_errs, "; "))
check("zero pyro.tui references in init.lua/src/engine", #tui_refs == 0, table.concat(tui_refs, ", "))

-- 2. All 528 officers' portrait PNG files exist, non-empty, valid PNG magic bytes
local PNG_MAGIC = "\137PNG\r\n\26\n"
local generals = require("data.generals")
local ok_png, missing_png, bad_png = 0, 0, 0
local missing_sample = {}
for _, g in ipairs(generals) do
  local pid = g.portrait_id or g.id
  local path = "assets/portraits/" .. tostring(pid) .. ".png"
  local fh = io.open(path, "rb")
  if not fh then
    missing_png = missing_png + 1
    if #missing_sample < 5 then missing_sample[#missing_sample + 1] = path end
  else
    local hdr = fh:read(8)
    local size = fh:seek("end")
    fh:close()
    if hdr ~= PNG_MAGIC or (size or 0) <= 8 then
      bad_png = bad_png + 1
    else
      ok_png = ok_png + 1
    end
  end
end
check("all 528 officer portraits exist", missing_png == 0,
  string.format("missing=%d sample=%s", missing_png, table.concat(missing_sample, ",")))
check("all 528 officer portraits valid non-empty PNG", bad_png == 0 and ok_png == #generals,
  string.format("ok=%d bad=%d total=%d", ok_png, bad_png, #generals))

-- 3. Asset paths referenced by src/render.lua exist and are non-empty
local tile_path = "assets/tiles/world_tiles.png"
local tfh = io.open(tile_path, "rb")
local tile_ok = false
if tfh then
  local hdr = tfh:read(8)
  local sz = tfh:seek("end")
  tfh:close()
  tile_ok = (hdr == PNG_MAGIC and (sz or 0) > 8)
end
check("assets/tiles/world_tiles.png exists and is valid PNG", tile_ok)

-- 4. Traits count & immutability
local traits_data = require("data.traits")
local famous_count = 0
for _ in pairs(traits_data.FAMOUS or {}) do famous_count = famous_count + 1 end
check("data.traits FAMOUS count == 129", famous_count == 129, tostring(famous_count))

print(string.format("[p95] lua_files=%d portraits=%d/%d tiles_ok=%s tui_refs=%d",
  #lua_files, ok_png, #generals, tostring(tile_ok), #tui_refs))
print(string.format("ROTTK-1 P95 assets & runtime audit: %d passed, %d failed (traits=%d)",
  pass, fail, famous_count))
os.exit(fail == 0 and 0 or 1)
