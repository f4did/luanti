-- World backup, restore, export and import (.afworld)
-- SPDX-License-Identifier: LGPL-2.1-or-later
-- An .afworld file is an uncompressed zip holding only the world data below.
-- World mods and world settings from an imported file are never used.
local D = DIR_DELIM
local T = {}

local DATA = { "map.sqlite", "players.sqlite", "mod_storage.sqlite", "map_meta.txt", "env_meta.txt", "force_loaded.txt" }
local PRIVATE = { "auth.sqlite" } -- password hashes: kept in backups, never exported
for _, list in ipairs({ DATA, PRIVATE }) do
	for i = 1, #list do
		if list[i]:find("%.sqlite$") then
			list[#list + 1] = list[i] .. "-journal"
			list[#list + 1] = list[i] .. "-wal"
		end
	end
end
local ALLOWED = { ["afworld.txt"] = true }
for _, n in ipairs(DATA) do ALLOWED[n] = true end
local MAX_BYTES = 2 * 1024 * 1024 * 1024

function T.dir(name)
	local p = core.get_user_path() .. D .. name
	core.create_dir(p)
	return p
end

local function exists(path)
	local f = io.open(path, "rb")
	if f then f:close() return true end
	return false
end

local crc_table = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		c = bit.band(c, 1) == 1 and bit.bxor(bit.rshift(c, 1), 0xEDB88320) or bit.rshift(c, 1)
	end
	crc_table[i] = c
end

local function le(n, bytes)
	local out = {}
	for i = 1, bytes do
		out[i] = string.char(n % 256)
		n = math.floor(n / 256)
	end
	return table.concat(out)
end

local function num(s, at, bytes)
	local n = 0
	for i = bytes - 1, 0, -1 do n = n * 256 + s:byte(at + i) end
	return n
end

local function copy_stream(src, out)
	local input = io.open(src, "rb")
	if not input then return nil end
	local crc, size = bit.bnot(0), 0
	while true do
		local chunk = input:read(65536)
		if not chunk then break end
		for i = 1, #chunk do
			crc = bit.bxor(crc_table[bit.band(bit.bxor(crc, chunk:byte(i)), 255)], bit.rshift(crc, 8))
		end
		size = size + #chunk
		if not out:write(chunk) then input:close() return nil end
	end
	input:close()
	return bit.bnot(crc) % 4294967296, size
end

local function write_zip(path, files)
	local out = io.open(path, "wb")
	if not out then return false end
	local central, total = {}, 0
	for _, f in ipairs(files) do
		local offset = out:seek()
		out:write("PK\3\4", le(20, 2), le(0, 8), le(0, 12), le(#f.name, 2), le(0, 2), f.name)
		local crc, size = copy_stream(f.src, out)
		if not crc then out:close() return false end
		total = total + size
		if total > MAX_BYTES then out:close() return false end
		local after = out:seek()
		out:seek("set", offset + 14)
		out:write(le(crc, 4), le(size, 4), le(size, 4))
		out:seek("set", after)
		central[#central + 1] = "PK\1\2" .. le(20, 2) .. le(20, 2) .. le(0, 8) .. le(crc, 4) .. le(size, 4) ..
			le(size, 4) .. le(#f.name, 2) .. le(0, 12) .. le(offset, 4) .. f.name
	end
	local start = out:seek()
	local dir = table.concat(central)
	out:write(dir, "PK\5\6", le(0, 4), le(#files, 2), le(#files, 2), le(#dir, 4), le(start, 4), le(0, 2))
	return out:close() and true or false
end

-- check the list of files inside an archive before anything is unpacked
local function inspect(path)
	local f = io.open(path, "rb")
	if not f then return "Cannot open that file" end
	local len = f:seek("end")
	f:seek("set", math.max(0, len - 65557))
	local tail = f:read("*a") or ""
	local at
	for i = #tail - 21, 1, -1 do
		if tail:sub(i, i + 3) == "PK\5\6" then at = i break end
	end
	if not at then f:close() return "Not an .afworld file" end
	local count, size, start = num(tail, at + 10, 2), num(tail, at + 12, 4), num(tail, at + 16, 4)
	if count < 1 or count > 32 or size > 65536 or start + size > len then f:close() return "Not an .afworld file" end
	f:seek("set", start)
	local dir = f:read(size) or ""
	f:close()
	local pos, total, seen = 1, 0, {}
	for _ = 1, count do
		if dir:sub(pos, pos + 3) ~= "PK\1\2" or pos + 45 > #dir then return "The file is damaged" end
		local usize, n, extra, comment = num(dir, pos + 24, 4), num(dir, pos + 28, 2), num(dir, pos + 30, 2), num(dir, pos + 32, 2)
		local name = dir:sub(pos + 46, pos + 45 + n)
		if not ALLOWED[name] or seen[name] then return "Refused: the file contains unexpected content" end
		seen[name] = true
		total = total + usize
		pos = pos + 46 + n + extra + comment
	end
	if total > MAX_BYTES then return "Refused: the world is too large" end
	if not seen["afworld.txt"] then return "Not an .afworld file" end
end

local function clean_name(s)
	s = (s or ""):gsub("[^%w _%-]", ""):gsub("^%s+", ""):sub(1, 40):gsub("%s+$", "")
	return s ~= "" and s or "Imported world"
end

local function free_name(name)
	local taken = {}
	for _, w in ipairs(core.get_worlds()) do taken[w.name:lower()] = true end
	local try, n = name, 1
	while taken[try:lower()] do
		n = n + 1
		try = name .. " " .. n
	end
	return try
end

local function info_of(worldpath)
	local s = Settings(worldpath .. D .. "world.mt")
	local backend = s:get("backend")
	if backend and backend ~= "sqlite3" then return nil end
	return { creative = s:get_bool("creative_mode", false), damage = s:get_bool("enable_damage", true) }
end

local function copy_files(from, to, lists)
	for _, list in ipairs(lists) do
		for _, n in ipairs(list) do
			if exists(from .. D .. n) then
				local out = io.open(to .. D .. n, "wb")
				if not out then return false end
				local ok = copy_stream(from .. D .. n, out)
				out:close()
				if not ok then return false end
			end
		end
	end
	return true
end

-- always a new world, never written over an existing one
local function make_world(name, source, info, lists)
	name = free_name(clean_name(name))
	local err = core.create_world(name, "afcraft", { mg_name = "v7" })
	if err then return nil, err end
	for _, w in ipairs(core.get_worlds()) do
		if w.name == name then
			if not copy_files(source, w.path, lists) then return nil, "Could not copy the world files" end
			local s = Settings(w.path .. D .. "world.mt")
			s:set_bool("creative_mode", info.creative)
			s:set_bool("enable_damage", info.damage)
			s:write()
			return name
		end
	end
	return nil, "Could not create the world"
end

local function meta_text(name, info)
	return ("format = 1\nname = %s\ncreative_mode = %s\nenable_damage = %s\n"):format(
		clean_name(name), tostring(info.creative), tostring(info.damage))
end

local function write_text(path, text)
	local f = io.open(path, "wb")
	if not f then return false end
	f:write(text)
	f:close()
	return true
end

local function stamp() return os.date("%Y-%m-%d_%H-%M-%S") end

function T.export(world)
	local info = info_of(world.path)
	if not info then return nil, "This world uses a database type that cannot be exported" end
	local exports = T.dir("exports")
	local meta = exports .. D .. ".meta.txt"
	write_text(meta, meta_text(world.name, info))
	local files = { { name = "afworld.txt", src = meta } }
	for _, n in ipairs(DATA) do
		if exists(world.path .. D .. n) then files[#files + 1] = { name = n, src = world.path .. D .. n } end
	end
	local path = exports .. D .. clean_name(world.name) .. "_" .. stamp() .. ".afworld"
	local ok = write_zip(path .. ".part", files) and os.rename(path .. ".part", path)
	os.remove(meta)
	if not ok then
		os.remove(path .. ".part")
		return nil, "Export failed. Check free space."
	end
	return path
end

function T.import_list()
	local out = {}
	for _, folder in ipairs({ "imports", "exports" }) do
		local dir = T.dir(folder)
		for _, n in ipairs(core.get_dir_list(dir, false)) do
			if n:lower():find("%.afworld$") then out[#out + 1] = { name = n, path = dir .. D .. n, folder = folder } end
		end
	end
	return out
end

function T.import(path)
	local err = inspect(path)
	if err then return nil, err end
	local staging = T.dir("cache") .. D .. "afworld_import"
	core.delete_dir(staging)
	core.create_dir(staging)
	local name
	if core.extract_zip(path, staging) then
		local s = Settings(staging .. D .. "afworld.txt")
		if s:get("format") ~= "1" then
			err = "This file was made by a newer AFCRAFT"
		else
			name, err = make_world(s:get("name"), staging,
				{ creative = s:get_bool("creative_mode", false), damage = s:get_bool("enable_damage", true) }, { DATA })
		end
	else
		err = "The file is damaged"
	end
	core.delete_dir(staging)
	return name, err
end

local function backup_root(world)
	T.dir("backups")
	return T.dir("backups" .. D .. clean_name(world.name))
end

function T.backups(world)
	local list = core.get_dir_list(backup_root(world), true)
	table.sort(list, function(a, b) return a > b end)
	local out = {}
	for _, n in ipairs(list) do
		if exists(backup_root(world) .. D .. n .. D .. "afworld.txt") then out[#out + 1] = n end
	end
	return out
end

function T.backup(world, suffix)
	local info = info_of(world.path)
	if not info then return nil, "This world uses a database type that cannot be backed up" end
	local dir = backup_root(world) .. D .. stamp() .. (suffix or "")
	core.create_dir(dir)
	-- the marker is written last, so a half-finished backup is never listed
	if not copy_files(world.path, dir, { DATA, PRIVATE }) or
			not write_text(dir .. D .. "afworld.txt", meta_text(world.name, info)) then
		return nil, "Backup failed. Check free space."
	end
	return dir
end

-- Taken before playing: once a day, and whenever AFCRAFT itself was updated.
-- Only the three newest automatic backups are kept; ones you made are never removed.
local AUTO_LIMIT = 300 * 1024 * 1024
function T.auto_backup(world, version)
	local map = io.open(world.path .. D .. "map.sqlite", "rb")
	if not map then return end
	local size = map:seek("end")
	map:close()
	local settings = Settings(world.path .. D .. "world.mt")
	local today = os.date("%Y-%m-%d")
	local newest
	for _, n in ipairs(T.backups(world)) do
		if n:find("_auto$") then newest = n break end
	end
	if newest and newest:sub(1, 10) == today and settings:get("afcraft_version") == version then return end
	if size > AUTO_LIMIT then return "large" end
	if not T.backup(world, "_auto") then return "failed" end
	settings:set("afcraft_version", version)
	settings:write()
	local seen = 0
	for _, n in ipairs(T.backups(world)) do
		if n:find("_auto$") then
			seen = seen + 1
			if seen > 3 then core.delete_dir(backup_root(world) .. D .. n) end
		end
	end
	return "saved"
end

function T.restore(world, when)
	local dir = backup_root(world) .. D .. when
	local s = Settings(dir .. D .. "afworld.txt")
	return make_world(world.name .. " restored", dir,
		{ creative = s:get_bool("creative_mode", false), damage = s:get_bool("enable_damage", true) }, { DATA, PRIVATE })
end

return T
