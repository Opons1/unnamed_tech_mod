local components = unnamed_tech_mod.components
local utils = unnamed_tech_mod.utils

--turns the texture basically pure white
--commented to luacheck doesnt complain
--[[
local function blank(tile)
    return "(".. tile.. "^[brighten^[brighten^[brighten)"
end
]]
local BASE_INGOT = "default_steel_ingot.png"
--register component types
components.register_craftitem("ingot", {
    description = "Ingot",
    texture = BASE_INGOT,
})

components.register_craftitem("lump", {
    description = "Lump",
    texture = "unnamed_tech_mod_lump.png"
})

components.register_craftitem("gear", {
    description = "Gear",
    texture = "unnamed_tech_mod_basic_gear.png"
})

components.register_craftitem("plate", {
    description = "Plate",
    texture = "unnamed_tech_mod_plate.png"
})

components.register_craftitem("dust", {
    description = "Dust",
    texture = "unnamed_tech_mod_dust.png"
})

components.register_craftitem("rod", {
    description = "Rod",
    texture = "unnamed_tech_mod_rod.png"
})

components.register_craftitem("piece", {
    description = "Piece",
    texture = "unnamed_tech_mod_piece.png"
})

components.register_craftitem("ring", {
    description = "Ring",
    texture = "unnamed_tech_mod_ring.png"
})

core.register_craftitem("unnamed_tech_mod:empty_iron_spool", {
    description = "Empty Iron Spool",
    inventory_image = "unnamed_tech_mod_empty_spool_iron.png"
})

core.register_craftitem("unnamed_tech_mod:empty_plastic_spool", {
    description = "Empty Plastic Spool",
    inventory_image = "unnamed_tech_mod_empty_spool_plastic.png"
})

components.register_craftitem("iron_spool_with_wire", {
    description = "",
    texture = "unnamed_tech_mod_spooled_wire.png",
    func = function(_, def, material_name, _, _, _)
        def.description = "Iron Spool with " .. def.description .. "Wire"
        def.inventory_image = "unnamed_tech_mod_empty_spool_iron.png^(" .. def.inventory_image .. ")"
        def.groups[material_name .. "_spooled"] = 1
        return true
    end
})

components.register_craftitem("plastic_spool_with_wire", {
    description = "",
    texture = "unnamed_tech_mod_spooled_wire.png",
    func = function(_, def, material_name, _, _, _)
        def.description = "Plastic Spool with " .. def.description .. "Wire"
        def.inventory_image = "unnamed_tech_mod_empty_spool_plastic.png^(" .. def.inventory_image .. ")"
        def.groups[material_name .. "_spooled"] = 1
        return true
    end
})

components.register_node("block", {
    description = "Block",
    texture = "unnamed_tech_mod_block.png",
    hardness = 1
})
--vary the ore texture

--list of ore skeletons to use
local usableoretextures = {
    "unnamed_tech_mod_ore_1.png",
    "unnamed_tech_mod_ore_2.png",
    "unnamed_tech_mod_ore_3.png",
    "unnamed_tech_mod_ore_4.png",
    "unnamed_tech_mod_ore_5.png",
}
--will send to the mapgen thread
--some history:
--i used core.register_ore as a scatter before
--but for some reason only zinc, aluminum, and nickel ever showed up
--so now i will use mapgen thread

local registered_ores = {}

components.register_node("ore", {
    description = "Ore",
    func = function(name, def, material_name, material_def, _, _)
        local color = material_def.color
        --yet another back broken for the sake of luacheck
        --this is overlaying a noise-like texture(variator) over the skeleton and coloring it
        local tile = "default_stone.png^((unnamed_tech_mod_variator.png^[multiply:" .. color .. ")^[mask:"
        .. utils.random_from_table(usableoretextures, material_def.seed or 1234) .. ")"
        def.tiles = {tile}
        def.drop = components.get_material_item(material_name, "lump")

        local extdata = material_def.extdata.ores
        --default of 1 in 200
        local scarcity = 200
        local max_y = -100
        local min_y = -30000
        --ore spawning
        if extdata then
            if extdata.scarcity then scarcity = extdata.scarcity end
            if extdata.max_y then max_y = extdata.max_y end
            if extdata.min_y then min_y = extdata.min_y end
        end

        local oredata = {
            --one in how many mapblocks have it?
            scarcity = scarcity,
            --max y level
            max_y = max_y,
            --min y level
            min_y = min_y,
            --name of the node to spawn
            name = name
        }
        table.insert(registered_ores, oredata)
        return true
    end
})
core.register_on_mods_loaded(function()
    core.ipc_set("unnamed_tech_mod:ores", registered_ores)
end)

components.register_node("anvil", {
    description = "Anvil",
    texture = "unnamed_tech_mod_block.png^[colorize:#000000:40",
    hardness = 1,

    func = function(_, def, _, _, _, _)
        def.drawtype = "nodebox"
        def.paramtype = "light"
        def.paramtype2 = "facedir"

        def.node_box = {
            type = "fixed",
            fixed = {
                {-0.2500, -0.5000, -0.4375, 0.2500, -0.3125, 0.4375},
                {-0.1875, -0.3125, -0.3125, 0.1875, -0.0625, 0.3125},
                {-0.2500, -0.0625, -0.3750, 0.2500, 0.0625, 0.3750}
            }
        }

        def.selection_box = def.node_box
        def.collision_box = def.node_box
    end
})