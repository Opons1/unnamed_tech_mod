local components = unnamed_tech_mod.components

--register component types
components.register_craftitem("ingot", {
    description = "Ingot",
    texture = "unnamed_tech_mod_ingot.png"
})

components.register_craftitem("lump", {
    description = "Lump",
    texture = "unnamed_tech_mod_lump.png"
})

components.register_node("block", {
    description = "Block",
    texture = "unnamed_tech_mod_block.png"
})

components.register_node("ore", {
    description = "Ore",
    texture = "unnamed_tech_mod_ore.png"
})

--register materials
components.register_material("copper", {
    description = "Copper",
    color = "#965110",
    groups = {metal = 1},
    existing_components = {
        ingot = "default:copper_ingot",
        lump = "default:copper_lump",
        block = "default:copperblock",
        ore = "default:stone_with_copper"
    }
})

components.register_material("tin", {
    description = "Tin",
    color = "#A6A6A6",
    groups = {metal = 1},
    existing_components = {
        ingot = "default:tin_ingot",
        lump = "default:tin_lump",
        block = "default:tinblock",
        ore = "default:stone_with_tin"
    }
})

components.register_material("steel", {
    description = "Steel",
    color = "#777777",
    groups = {metal = 1},
    existing_components = {
        ingot = "default:steel_ingot",
        block = "default:steelblock"
    },
    exclude = {
        lump = true,
        ore = true
    }
})

components.register_material("bronze", {
    description = "Bronze",
    color = "#CD853F",
    groups = {metal = 1},
    existing_components = {
        ingot = "default:bronze_ingot",
        block = "default:bronzeblock"
    },
    exclude = {
        lump = true,
        ore = true
    }
})

components.register_material("gold", {
    description = "Gold",
    color = "#FFD700",
    groups = {metal = 1},
    existing_components = {
        ingot = "default:gold_ingot",
        lump = "default:gold_lump",
        block = "default:goldblock",
        ore = "default:stone_with_gold"
    }
})

components.register_material("mese", {
    description = "Mese",
    color = "#E6D600",
    groups = {crystal = 1},
    existing_components = {
        ingot = "default:mese_crystal",
        block = "default:mese",
        ore = "default:stone_with_mese"
    },
    exclude = {
        lump = true
    }
})

components.register_material("diamond", {
    description = "Diamond",
    color = "#55FFFF",
    groups = {crystal = 1},
    existing_components = {
        ingot = "default:diamond",
        block = "default:diamondblock",
        ore = "default:stone_with_diamond"
    },
    exclude = {
        lump = true
    }
})