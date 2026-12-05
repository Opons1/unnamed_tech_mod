local components = unnamed_tech_mod.components
local utils = unnamed_tech_mod.utils

--turns the texture basically pure white
local function blank(tile)
    return "(".. tile.. "^[brighten^[brighten^[brighten)"
end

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
    end
})

components.register_craftitem("plastic_spool_with_wire", {
    description = "",
    texture = "unnamed_tech_mod_spooled_wire.png",
    func = function(_, def, material_name, _, _, _)
        def.description = "Plastic Spool with " .. def.description .. "Wire"
        def.inventory_image = "unnamed_tech_mod_empty_spool_plastic.png^(" .. def.inventory_image .. ")"
        def.groups[material_name .. "_spooled"] = 1
    end
})

components.register_node("block", {
    description = "Block",
    texture = "unnamed_tech_mod_block.png"
})
--vary the ore texture

--list of ore skeletons to use
local usableoretextures = {
	blank("default_mineral_coal.png"),
	blank("default_mineral_iron.png"),
    blank("default_mineral_copper.png"),
	blank("default_mineral_tin.png"),
	blank("default_mineral_mese.png"),
	blank("default_mineral_diamond.png"),
}

components.register_node("ore", {
    description = "Ore",
    func = function(_, def, material_name, material_def, _, _)
        local color = material_def.color
        --yet another back broken for the sake of luacheck
        --this is overlaying a noise-like texture(variator) over the skeleton and coloring it
        local tile = "default_stone.png^((unnamed_tech_mod_variator.png^[multiply:" .. color .. ")^[mask:"
        .. utils.random_from_table(usableoretextures, material_def.seed or 1234) .. ")"
        def.tiles = {tile}
        def.drop = components.get_material_item(material_name, "lump")
    end
})
