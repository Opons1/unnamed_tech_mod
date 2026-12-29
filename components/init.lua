local utils = unnamed_tech_mod.utils

unnamed_tech_mod.components = {}

local components = unnamed_tech_mod.components

components.materials = {}

components.types = {
    craftitems = {},
    nodes = {},
    tools = {}
}

components.material_items = {}

local function register_material_component(material_name, material_def, component_name, component_def)
    components.material_items[material_name] =
        components.material_items[material_name] or {}

    --check if it exists
    if components.material_items[material_name][component_name] then
        return
    end

    local name = "unnamed_tech_mod:" .. material_name .. "_" .. component_name

    local def = {}
    def.description = material_def.description .. " " .. component_def.description
    def.groups = utils.table_merge(material_def.groups, component_def.groups)
    def.inventory_image = component_def.texture .. "^[multiply:" .. material_def.color

    local can_make = true
    if component_def.func then
        can_make = component_def.func(name, def, material_name, material_def, component_name, component_def)
    end
    if can_make then
        core.register_craftitem(":" .. name, def)
        components.material_items[material_name][component_name] = name
    end
end

local function register_material_node(material_name, material_def, component_name, component_def)
    components.material_items[material_name] =
        components.material_items[material_name] or {}

    --check if it exists
    if components.material_items[material_name][component_name] then
        return
    end

    local name = "unnamed_tech_mod:" .. material_name .. "_" .. component_name

    local def = {}
    def.description = material_def.description .. " " .. component_def.description
    def.groups = utils.table_merge(utils.table_merge(material_def.groups, component_def.groups), material_def.node_groups)

    if not def.groups.level then
        def.groups.level = material_def.node_level
    end

    def.tiles = {component_def.texture .. "^[multiply:" .. material_def.color}
    local can_make = true
    if component_def.func then
        can_make = component_def.func(name, def, material_name, material_def, component_name, component_def)
    end
    if can_make then
        core.register_node(":" .. name, def)
        components.material_items[material_name][component_name] = name
    end

end

local function register_recipe(material, component, recipe_def)
    local output = components.get_material_item(material, component)

    if not output then
        return
    end

    local input = {}

    for i, ingredient in ipairs(recipe_def.recipe) do
        if ingredient == "" then
            input[i] = ""
        elseif ingredient:find(":", 1, true) then
            input[i] = ingredient
        else
            input[i] = components.get_material_item(material, ingredient)

            if not input[i] then
                core.log("warning",
                    "[unnamed_tech_mod] Missing ingredient '" ..
                    ingredient .. "' for " .. output
                )
                return
            end
        end
    end

    unnamed_tech_mod.add_recipe(
        recipe_def.type,
        input,
        {output .. " " .. (recipe_def.output_amount or 1)},
        recipe_def.time,
        recipe_def.process_type,
        recipe_def.process_info
    )
end

function components.register_material(name, data)
    local def = {}

    def.description = data.description or name
    def.color = data.color or "#FFFFFF"
    def.mask = data.mask
    def.groups = data.groups or {}
    def.exclude = data.exclude or {}
    def.func = data.func
    def.seed = data.seed
    def.extdata = data.extdata or {}
    def.node_level = data.node_level
    def.node_groups = data.node_groups or {}

    components.materials[name] = def
    components.material_items[name] = {}

    --store what exists
    for component_name, item_name in pairs(data.existing_components or {}) do
        components.material_items[name][component_name] = item_name
    end

    --create the rest
    for component_name, component_def in pairs(components.types.craftitems) do
        if not def.exclude[component_name] then
            register_material_component(name, def, component_name, component_def)
        end
    end

    for component_name, component_def in pairs(components.types.nodes) do
        if not def.exclude[component_name] then
            register_material_node(name, def, component_name, component_def)
        end
    end
end

function components.register_node(name, data)
    local def = {}

    def.description = data.description or name
    def.texture = data.texture or "blank.png"
    def.groups = data.groups or {}
    def.recipe = data.recipe
    def.func = data.func

    components.types.nodes[name] = def

    for material_name, material_def in pairs(components.materials) do
        if not material_def.exclude[name] then
            register_material_node(material_name, material_def, name, def)
        end
    end
end

function components.register_craftitem(name, data)
    local def = {}

    def.description = data.description or name
    def.texture = data.texture or "blank.png"
    def.groups = data.groups or {}
    def.recipe = data.recipe
    def.func = data.func

    components.types.craftitems[name] = def

    for material_name, material_def in pairs(components.materials) do
        if not material_def.exclude[name] then
            register_material_component(material_name, material_def, name, def)
        end
    end
end

function components.get_material_item(material, component)
    local material_items = components.material_items[material]

    if not material_items then
        return nil
    end

    return material_items[component]
end

core.register_on_mods_loaded(function()
    for material_name, material_def in pairs(components.materials) do
        for component_name, component_def in pairs(components.types.craftitems) do
            if not material_def.exclude[component_name] and component_def.recipe then
                register_recipe(material_name, component_name, component_def.recipe)
            end
        end
    end
end)

local df = utils.getdf("components")
df("basic_craftitems.lua")
df("nodes.lua")
df("mtg.lua")
df("materials.lua")
df("components.lua")


