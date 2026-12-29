#!/bin/bash
# usage: LUANTI_BUILD=dir determinism_probe.sh NAME SEED THREADS
# needs GNU time and a copy of VoxeLibre in luanti-src/games/VoxeLibre; compare $B/t/NAME/nodes.txt between runs
B=${LUANTI_BUILD:?set to the folder that holds luanti-src}; W=$B/t/$1
case "$1" in ""|*[!A-Za-z0-9_-]*) echo "bad NAME"; exit 1;; esac
rm -rf "$W"; mkdir -p $W/worldmods/probe
printf 'gameid = VoxeLibre\nbackend = sqlite3\n' > $W/world.mt
printf 'name = probe\n' > $W/worldmods/probe/mod.conf
cat > $W/worldmods/probe/init.lua <<'LUA'
local p1, p2 = vector.new(-80,-32,-80), vector.new(79,79,79)
core.after(1, function()
  local t0 = core.get_us_time()
  core.emerge_area(p1, p2, function(_, _, remaining)
    if remaining ~= 0 then return end
    local secs = (core.get_us_time() - t0) / 1e6
    core.after(8, function()
      local vm = core.get_voxel_manip(); local a, b = vm:read_from_map(p1, p2)
      local area = VoxelArea:new({MinEdge=a, MaxEdge=b}); local d = vm:get_data()
      local t, names, n = {}, {}, 0
      for i in area:iterp(p1, p2) do
        local c = d[i]; names[c] = names[c] or core.get_name_from_content_id(c)
        n = n + 1; t[n] = names[c]
      end
      local f = io.open(core.get_worldpath().."/nodes.txt", "w"); f:write(table.concat(t, "\n")); f:close()
      print(("PROBE nodes=%d emerge_seconds=%.2f"):format(n, secs))
      core.request_shutdown()
    end)
  end)
end)
LUA
printf 'mg_name = v7\nfixed_map_seed = %s\nnum_emerge_threads = %s\nserver_announce = false\nenable_ipv6 = false\nipv6_server = false\nsecure.trusted_mods = probe\n' $2 $3 > $W/conf
cd $B/luanti-src
/usr/bin/time -f "max_rss_kb=%M wall=%es" timeout 400 ./bin/luantiserver --world $W --config $W/conf --gameid VoxeLibre --port 30123 > $W/log 2>&1
grep -E "PROBE|max_rss" $W/log; grep -m3 ERROR $W/log
