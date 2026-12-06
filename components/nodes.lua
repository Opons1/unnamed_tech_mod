--gravel rich in iron
core.register_node("unnamed_tech_mod:gravel_iron", {
	description = "Iron Gravel",
	tiles = {"unnamed_tech_mod_iron_gravel.png"},
	groups = {crumbly = 2, falling_node = 1},
	sounds = default.node_sound_gravel_defaults(),
	drop = {
		max_items = 1,
		items = {
			{items = {"default:iron_lump"}, rarity = 5},
		    {items = {"default:gravel"}}
		}
	},
})

