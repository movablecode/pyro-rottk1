-- tests/run_p97_manifest_sync.lua — P97: Manifest, Docs & Test-Count Sync Verification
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

local function read_all(path)
  local fh = io.open(path, "r")
  if not fh then return nil end
  local txt = fh:read("*a")
  fh:close()
  return txt
end

-- 1. Parse pyro-plugin.moon
local manifest = read_all("pyro-plugin.moon")
check("pyro-plugin.moon exists", type(manifest) == "string" and #manifest > 0)
local name = manifest and manifest:match('name:%s*"([^"]+)"')
local version = manifest and manifest:match('version:%s*"([^"]+)"')
local min_pyro = manifest and manifest:match('min_pyro:%s*"([^"]+)"')
local entry = manifest and manifest:match('entry:%s*"([^"]+)"')
check("manifest name == 'rottk-1'", name == "rottk-1", tostring(name))
check("manifest version matches 0.122.x", type(version) == "string" and version:match("^0%.122%.%d+$") ~= nil, tostring(version))
check("manifest min_pyro == '0.8.4'", min_pyro == "0.8.4", tostring(min_pyro))
check("manifest entry == 'init.lua'", entry == "init.lua", tostring(entry))
local entry_fh = entry and io.open(entry, "r")
check("manifest entry file exists", entry_fh ~= nil)
if entry_fh then entry_fh:close() end

-- 2. CHANGELOG.md top version matches pyro-plugin.moon
local changelog = read_all("CHANGELOG.md")
check("CHANGELOG.md exists", type(changelog) == "string" and #changelog > 0)
local top_ver = changelog and changelog:match("##%s*v([%d%.]+)")
check("CHANGELOG top version matches manifest", top_ver == version,
  string.format("changelog=%s manifest=%s", tostring(top_ver), tostring(version)))

-- 3. README.md exists, valid UTF-8, zero pyro.tui usage instructions
local readme = read_all("README.md")
check("README.md exists", type(readme) == "string" and #readme > 0)
check("README.md valid UTF-8", readme ~= nil and is_valid_utf8(readme))
local readme_tui_usage = false
if readme then
  for line in readme:gmatch("[^\n]+") do
    if line:find("pyro.tui", 1, true) and not line:lower():find("zero", 1, true) then
      readme_tui_usage = true
    end
  end
end
check("README.md has zero pyro.tui usage instructions", not readme_tui_usage)

-- 4. Every tests/run_*.lua suite compiles cleanly via loadfile
local suite_count = 0
local compile_errs = {}
local p = io.popen('ls -1 tests/run_*.lua 2>/dev/null')
if p then
  for path in p:lines() do
    suite_count = suite_count + 1
    local chunk, err = loadfile(path)
    if not chunk then
      compile_errs[#compile_errs + 1] = path .. ": " .. tostring(err)
    end
  end
  p:close()
end
check("tests/run_*.lua count >= 100", suite_count >= 100, tostring(suite_count))
check("all tests/run_*.lua compile cleanly", #compile_errs == 0, table.concat(compile_errs, "; "))

print(string.format("[p97] version=%s changelog=%s suites=%d compile_errs=%d",
  tostring(version), tostring(top_ver), suite_count, #compile_errs))
print(string.format("ROTTK-1 P97 manifest sync audit: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
