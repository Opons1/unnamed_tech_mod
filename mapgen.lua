unnamed_tech_mod = {}
local mp = core.get_modpath("unnamed_tech_mod")
dofile(mp .. "/utils.lua")
local utils = unnamed_tech_mod.utils


--OREGEN
--i set this up because for some reason ore wasnt spawning when i used core.register_ore
--decided to set it up to be mapblock aligned
local ores = core.ipc_get("unnamed_tech_mod:ores")
--sort it so i can do pairs for loops i think
--i spent a long while figuring out why mod code was not deterministic, and sorting fixed it so yeah
table.sort(ores, function(a, b) return a.name < b.name end)
--apparently it is convention for constants to be all caps
local scarcities = {}
--get the highest rarity item
for _, ore in ipairs(ores) do
    table.insert(scarcities, ore.scarcity)
end
--get the lcm, will be the max of math.random
local LCM = utils.lcm(scarcities)
--now turn it into a easily math.random'd table
local ore_spawn = {}
local cid_to_data = {}
for _, ore in ipairs(ores) do
    local diff = LCM / ore.scarcity
    local cid = core.get_content_id(ore.name)
    local data = {}
    data.min_y = ore.min_y
    data.max_y = ore.max_y
    cid_to_data[cid] = data
    for _ = 1, diff do
        table.insert(ore_spawn, cid)
    end
end
--to preserve randomness for other mods using math.random

local function get_random_ore(seed)
    local random = PcgRandom(seed)
    local index = random:next(1, LCM)
    return ore_spawn[index], random
end
--gets a seed from a position
local floor = math.floor
--just use pcgrandom atp
local function get_seed_from_pos(pos)
    local x = floor(pos.x / 16) + 2048
    local y = floor(pos.y / 16) + 2048
    local z = floor(pos.z / 16) + 2048
    return x + y * 4096 + z * 16777216
end

local c_stone = core.get_content_id("default:stone")
core.register_on_generated(function(vm, minp, maxp)
	local x0, y0, z0 = minp.x, minp.y, minp.z
	local x1, y1, z1 = maxp.x, maxp.y, maxp.z
	local emin, emax = vm:get_emerged_area()
	local area = VoxelArea:new({
		MinEdge = emin,
		MaxEdge = emax
	})
	local data = vm:get_data()
    --iterate over 16x16x16 areas first
    for min_x = x0, x1, 16 do
        for min_y = y0, y1, 16 do
            for min_z = z0, z1, 16 do
                local ore, random = get_random_ore(get_seed_from_pos({x = min_x, y = min_y, z = min_z}))
                local max_x = min_x + 15
                local max_y = min_y + 15
                local max_z = min_z + 15

                if ore and cid_to_data[ore].min_y <= max_y and cid_to_data[ore].max_y >= min_y then


                    for x = min_x, max_x do
                        for y = min_y, max_y do
                            for z = min_z, max_z do

                                local vi = area:index(x, y, z)

                                if data[vi] == c_stone then
                                    local chance = random:next(1, 2)

                                    if chance == 1 then
                                        data[vi] = ore
                                    end
                                end

                            end
                        end
                    end
                end
            end
        end
    end

	vm:set_data(data)
	vm:calc_lighting()
end)