unnamed_tech_mod.utils = {}
--merges table 1 and 2 together, returning a third table
function unnamed_tech_mod.utils.table_merge(table1, table2)
    if not table1 then table1 = {} end
    if not table2 then table2 = {} end

    local result = table.copy(table1)
    for key, value in pairs(table2) do
        result[key] = value
    end
    return result
end
-- requires a properly indexed table
function unnamed_tech_mod.utils.random_from_table(tbl, seed)
    local prev_seed
    if seed then
        prev_seed = math.random(1, 2147483647)
        math.randomseed(seed)
    end
    local ret = tbl[math.random(#tbl)]
    if prev_seed then
        math.randomseed(prev_seed)
    end
    return ret
end
--gets the dofile function
function unnamed_tech_mod.utils.getdf(path)
    local fullpath = core.get_modpath(core.get_current_modname()) .. "/" .. path
    local function df(p)
        return dofile(fullpath .. "/" .. p)
    end
    return df
end
--gets the prime factors of a number
--has ore gen gone too far?
function unnamed_tech_mod.utils.get_factors(num)
    local number = num
    local factors = {}
    local factor = 2
    while factor * factor <= number do
        while number % factor == 0 do
            factors[factor] = (factors[factor] and factors[factor] + 1) or 1
            number = number / factor
        end
        factor = factor + 1
    end

    if number > 1 then
        factors[number] = (factors[number] and factors[number] + 1) or 1
    end

    return factors
end
--crazy how i actually use this
--gets the lcm of a table of numbers
function unnamed_tech_mod.utils.lcm(nums)
    local factors_lcm = {}
    --get the minimum factors needed for every number
    for _, num in ipairs(nums) do
        local factors = unnamed_tech_mod.utils.get_factors(num)
        for number, count in pairs(factors) do
            if not factors_lcm[number] then
                factors_lcm[number] = count
            elseif factors_lcm[number] < count then
                factors_lcm[number] = count
            end
        end
    end
    --turn it into a number
    local lcm = 1
    for num, amount in pairs(factors_lcm) do
        lcm = lcm * num ^ amount
    end
    return lcm
end
