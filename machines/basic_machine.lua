--constants
local check_inverval = 20 --the interval the machine checks its inventory, when not driven by notify_change
local timer_interval = 4 --how often the timer goes off

local function centered(size, origin)
    return origin + (5 - (size * 1.25 - 0.25)) / 2
end

local function make_formspec(input_slots, output_slots)
    local input_size = input_slots > 4 and 3 or input_slots > 1 and 2 or 1
    local output_size = output_slots > 4 and 3 or output_slots > 1 and 2 or 1

    return [[
        formspec_version[4]
        size[10,10]
        bgcolor[#000000]
    ]]
    .. "list[context;src;"
    .. centered(input_size, 0) .. "," .. centered(input_size, 0)
    .. ";" .. input_size .. "," .. input_size .. ";]"
    .. "list[context;dst;"
    .. centered(output_size, 5) .. "," .. centered(output_size, 0)
    .. ";" .. output_size .. "," .. output_size .. ";]"
    .. "list[current_player;main;0.125,5.125;8,4;]"
end

--functions to make this respect protections
local function allow_metadata_inventory_move(pos, _, _, to_list, _, count, player)
    if core.is_protected(pos, player:get_player_name()) or to_list == "dst" then
        return 0
    end

    return count
end

local function allow_metadata_inventory_take(pos, _, _, stack, player)
    if core.is_protected(pos, player:get_player_name()) then
        return 0
    end

    return stack:get_count()
end

local function allow_metadata_inventory_put(pos, listname, _, stack, player)
    if core.is_protected(pos, player:get_player_name()) or listname == "dst" then
        return 0
    end
    return stack:get_count()
end

local function can_dig(pos)
    local inv = core.get_meta(pos):get_inventory()
    if inv:is_empty("src") and inv:is_empty("dst") then
        return true
    end
    return false
end

--notify when something is put in or out
local function notify_change(pos)
    core.get_meta(pos):set_int("changed", 1)
end

local function on_metadata_inventory_put(pos, _, _, _, _)
    notify_change(pos)
end

local function on_metadata_inventory_take(pos, _, _, _, _)
    notify_change(pos)
end

--registers a machine that takes x input, x power, and gives x output
--
--{power draw, type, recipe type, name, description, tiles, active tiles, speed}
function unnamed_tech_mod.register_basic_machine(name, data)
    local recipe_type = data.recipe_type
    data.recipe_type = nil
    local demand = data.demand or 100
    data.demand = nil

    local recipedata = unnamed_tech_mod.recipe_types[recipe_type]
    local input_slots = recipedata.input_slots
    local output_slots = recipedata.output_slots

    data.on_construct = function(pos)
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        inv:set_size("src", input_slots)
        inv:set_size("dst", output_slots)
        core.get_meta(pos):set_string("formspec", make_formspec(input_slots, output_slots))

        local timer = core.get_node_timer(pos)
        timer:start(timer_interval)
    end

    data.on_timer = function(pos, elapsed)
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local hash = core.hash_node_position(pos)

        elapsed = elapsed or timer_interval

        --has anything changed
        local changed = meta:get_int("changed") == 1
        local check_elapsed = meta:get_float("check_elapsed") + elapsed

        if changed then
            meta:set_int("changed", 0)
            meta:set_float("progress", 0)
            meta:set_string("active_recipe", "")
            check_elapsed = check_inverval
        end

        local active_recipe = meta:get_string("active_recipe")

        --check for recipe
        if changed or check_elapsed >= check_inverval or active_recipe == "" then
            check_elapsed = 0

            local recipe, _, key

            if input_slots == 1 then
                recipe, _, key = unnamed_tech_mod.get_single_recipe(
                    inv:get_stack("src", 1),
                    recipe_type
                )
            else
                recipe, _, key = unnamed_tech_mod.get_multi_recipe(
                    inv:get_list("src"),
                    recipe_type
                )
            end

            if recipe then
                meta:set_string("active_recipe", key)
            else
                meta:set_string("active_recipe", "")
                meta:set_float("progress", 0)
                unnamed_tech_mod.set_node_power(hash, 0, 0)
                meta:set_float("check_elapsed", check_elapsed)
                return true
            end
        end

        meta:set_float("check_elapsed", check_elapsed)

        --request power
        unnamed_tech_mod.set_node_power(
            hash,
            0,
            demand,
            timer_interval + 1
        )

        --check network
        local _, network = unnamed_tech_mod.get_network_at(pos)

        if not network or network.supply < network.demand then
            return true
        end

        --progress
        local time = meta:get_float("progress")
        local speed = data.speed or 1

        time = time + elapsed * speed

        --get recipe
        local recipe, rounds

        if input_slots == 1 then
            recipe, rounds = unnamed_tech_mod.get_single_recipe(
                inv:get_stack("src", 1),
                recipe_type,
                time
            )
        else
            recipe, rounds = unnamed_tech_mod.get_multi_recipe(
                inv:get_list("src"),
                recipe_type,
                time
            )
        end

        if not recipe or rounds <= 0 then
            meta:set_float("progress", time)
            return true
        end

        --produce items
        local completed = unnamed_tech_mod.attempt_add_items(
            inv,
            recipe.output,
            rounds
        )

        if completed > 0 then
            --remove ingredients
            for i, item in ipairs(recipe.items) do
                local stack = ItemStack(item)
                stack:set_count(recipe.count[i] * completed)
                inv:remove_item("src", stack)
            end

            time = time - completed * recipe.time
        end

        meta:set_float("progress", time)

        return true
    end

    --protection stuff
    data.allow_metadata_inventory_put = allow_metadata_inventory_put
    data.allow_metadata_inventory_take = allow_metadata_inventory_take
    data.allow_metadata_inventory_move = allow_metadata_inventory_move
    data.can_dig = can_dig
    --notify changes to make the machine check more often
    data.on_metadata_inventory_put = on_metadata_inventory_put
    data.on_metadata_inventory_take = on_metadata_inventory_take


    unnamed_tech_mod.register_power_node(name, data)

end

unnamed_tech_mod.create_recipe_type("testing", "testing", 2, 2)
unnamed_tech_mod.add_recipe("testing", {"default:stone"}, {"default:dirt"}, 2)
unnamed_tech_mod.register_basic_machine("unnamed_tech_mod:lv_machine_but_better", {
    description = "LV Machine but better",
    recipe_type = "testing",
    tiles = {"default_steel_block.png"},
    groups = {
        cracky = 2,
    },

    net_type = "LV",

    supply = 0,
    demand = 20,
})