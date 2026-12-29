local components = unnamed_tech_mod.components

-- register materials
components.register_material("copper", {
    description = "Copper",
    color = "#965110",
    groups = {metal = 1},
    node_groups = {cracky = 1},
    node_level = 2,
    existing_components = {
        ingot = "default:copper_ingot",
        lump = "default:copper_lump",
        block = "default:copperblock",
        ore = "default:stone_with_copper"
    },
    seed = 1000
})

components.register_material("tin", {
    description = "Tin",
    color = "#A6A6A6",
    groups = {metal = 1},
    node_groups = {cracky = 1},
    node_level = 2,
    existing_components = {
        ingot = "default:tin_ingot",
        lump = "default:tin_lump",
        block = "default:tinblock",
        ore = "default:stone_with_tin"
    },
    seed = 1001
})

components.register_material("steel", {
    description = "Steel",
    color = "#777777",
    groups = {metal = 1},
    node_groups = {cracky = 1},
    node_level = 2,
    existing_components = {
        ingot = "default:steel_ingot",
        lump = "default:iron_lump",
        block = "default:steelblock",
        ore = "default:stone_with_iron"
    },
    seed = 1002
})

components.register_material("bronze", {
    description = "Bronze",
    color = "#CD853F",
    groups = {metal = 1},
    node_groups = {cracky = 1},
    node_level = 2,
    existing_components = {
        ingot = "default:bronze_ingot",
        block = "default:bronzeblock"
    },
    exclude = {
        lump = true,
        ore = true
    },
    seed = 1003
})

components.register_material("gold", {
    description = "Gold",
    color = "#FFD700",
    groups = {metal = 1},
    node_groups = {cracky = 1},
    existing_components = {
        ingot = "default:gold_ingot",
        lump = "default:gold_lump",
        block = "default:goldblock",
        ore = "default:stone_with_gold"
    },
    seed = 1004
})

components.register_material("mese", {
    description = "Mese",
    color = "#E6D600",
    groups = {crystal = 1},
    node_groups = {cracky = 1},
    node_level = 2,
    existing_components = {
        ingot = "default:mese_crystal",
        block = "default:mese",
        ore = "default:stone_with_mese"
    },
    exclude = {
        lump = true
    },
    seed = 1005
})

components.register_material("diamond", {
    description = "Diamond",
    color = "#55FFFF",
    groups = {crystal = 1},
    node_groups = {cracky = 1},
    node_level = 3,
    existing_components = {
        ingot = "default:diamond",
        block = "default:diamondblock",
        ore = "default:stone_with_diamond"
    },
    exclude = {
        lump = true
    },
    seed = 1006
})