unnamed_tech_mod.utils = {}
--merges table 1 and 2 together, returning a third table
function unnamed_tech_mod.utils.table_merge(table1, table2)
    local result = table.copy(table1)
    for key, value in pairs(table2) do
        result[key] = value
    end
    return result
end
-- requires a properly indexed table
function unnamed_tech_mod.utils.random_from_table(tbl, seed)
    if seed then
        math.randomseed(seed)
    end
    return tbl[#math.random(#tbl)]
end
--gets the dofile function
function unnamed_tech_mod.utils.getdf(path)
    local fullpath = core.get_modpath(core.get_current_modname()) .. "/" .. path
    local function df(p)
        return dofile(fullpath .. "/" .. p)
    end
    return df
end