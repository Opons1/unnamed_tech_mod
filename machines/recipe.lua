unnamed_tech_mod.recipe_types = {}
local blocker = unnamed_tech_mod.config.blocker_name
--
function unnamed_tech_mod.create_recipe_type(name, description, input_slots, output_slots)
    unnamed_tech_mod.recipe_types[name] = {
        description = description,
        recipes = {},
        input_slots = input_slots or 1,
        output_slots = output_slots or 1,
    }
end
--override means you are willing to override the existing recipe
function unnamed_tech_mod.add_recipe(recipe_type, input, output, time, process_type, process_info, override)
    local recipes = unnamed_tech_mod.recipe_types[recipe_type]
    assert(recipes, "Recipe type " .. recipe_type .. "does not exist!")
    assert(type(input) == "table", "Input must be a table!")
    assert(type(output) == "table", "Output must be a table!")
    assert(#input <= recipes.input_slots, "Number of inputs cannot exceed input slots!")
    assert(#output <= recipes.output_slots, "Number of outputs cannot exceed output slots!")

    local key = "none"
    local count = {}
    local items = {}

    for i, item in ipairs(input) do
        local itemstack = ItemStack(item)
        items[i] = itemstack:get_name()
        count[i] = itemstack:get_count()
    end

    key = table.concat(items, ",")

    --overriding needs to be explicitly stated
    assert(override or not unnamed_tech_mod.recipe_types[recipe_type].recipes[key], "Recipe already exists and override is not enabled!")
    
    core.log("action", "Adding recipe with key " .. key)
    unnamed_tech_mod.recipe_types[recipe_type].recipes[key] = {
        count = count, 
        output = output,
        items = items,
        time = time,
        process_type = process_type,
        process_info = process_info
    }
end
--tries to add items, and assumes dst is output.
function unnamed_tech_mod.attempt_add_items(inventory, items, rounds)
    local successcount = 0
    rounds = rounds or 1

    for i = 1, rounds do
        local backup = inventory:get_list("dst")
        for _, item in ipairs(items) do
            local leftover = inventory:add_item("dst", ItemStack(item))
            if not leftover:is_empty() then
                inventory:set_list("dst", backup)
                return successcount
            end
        end
        successcount = successcount + 1
    end

    return successcount
end
--takes items(assumes they are there, and called after attemp_add_items)
-- Takes items from "src" (assumes they are present, called after attempt_add_items)
function unnamed_tech_mod.remove_items(inventory, items, rounds)
    if rounds <= 0 then return end

    for _, item in ipairs(items) do
        local to_remove = ItemStack(item)
        to_remove:set_count(to_remove:get_count() * rounds)
        inventory:remove_item("src", to_remove)
    end
end 
--gets a recipe from a table(for multi input)
--order matters!
function unnamed_tech_mod.get_multi_recipe(items, recipe_type, time)
    local typedata = unnamed_tech_mod.recipe_types[recipe_type]

    local itemnames = {}
    local counts = {}

    for _, item in ipairs(items) do
        local name = item:get_name()
        if not item:is_empty() and name ~= blocker then
            table.insert(itemnames, name)
            table.insert(counts, item:get_count())
        end
    end

    local key = table.concat(itemnames, ",")
    local recipe = typedata.recipes[key]
    if not recipe then
        return false
    end
    --number of times machine can afford to process
    local rounds = time and math.floor(time / recipe.time) or 1
    for i, count in ipairs(counts) do
        local recipecount = recipe.count[i]
        if count < recipecount then
            return false
        end

        local mult = math.floor(count / recipecount)
        if mult < rounds then
            rounds = math.min(mult, 1000)
        end
    end

    return recipe, rounds, key
end
--for single input recipe
function unnamed_tech_mod.get_single_recipe(item, recipe_type, time)
    local typedata = unnamed_tech_mod.recipe_types[recipe_type]

    local key = item:get_name()
    local recipe = typedata.recipes[key]

    if not recipe then return false end
    
    --number of times machine can afford to process
    local rounds = math.min(math.floor(item:get_count() / recipe.count[1]), time and math.floor(time / recipe.time) or 1)
    
    return recipe, rounds, key
end


