---@class CozyFire
local addon = select(2, ...)

---All camp objects by profession
local professions = {
    Alchemy = {
        code = "A",
        objects = {
            { tier = 1, name = "Mana Well", icon = 135738, requiredSkill = 20},
            { tier = 2, name = "Fermenter", icon = 3566827, perk = "Required for certain reagents", requiredSkill = 140},
            { tier = 3, name = "Alchemy Laboratory", icon = 4777830, perk = "Required for certain recipes", requiredSkill = 300},
        },
        buff = {
            { minLevel = 1,  buff = "+10 Mana every 5 sec" },
            { minLevel = 24, buff = "+15 Mana every 5 sec" },
            { minLevel = 34, buff = "+20 Mana every 5 sec" },
            { minLevel = 44, buff = "+24 Mana every 5 sec" },
            { minLevel = 54, buff = "+29 Mana every 5 sec" },
        },
        buffExclusiveWith = "Blessing of Wisdom",
        buffTip = "mp5",
    },
    Blacksmithing = {
        code = "B",
        objects = {
            { tier = 1, name = "Sharpening Wheel", icon = 135243, requiredSkill = 20 },
            { tier = 2, name = "Anvil", icon = 1020356, perk = "Required for certain recipes", requiredSkill = 140 },
            { tier = 3, name = "Master Forge", icon = 4374708, perk = "Required for certain recipes", requiredSkill = 300 },
        },
        buff = {
            { minLevel = 1,  buff = "+6 Strength" },
            { minLevel = 24, buff = "+11 Strength" },
            { minLevel = 38, buff = "+20 Strength" },
            { minLevel = 52, buff = "+34 Strength" },
        },
        buffExclusiveWith = "Strength of Earth Totem",
        buffTip = "strength",
    },
    Cooking = {
        code = "C",
        objects = {
            { tier = 1, name = "Basic Campfire", perk = "Allows up to 3 camp features", requiredSkill = 1 },
            { tier = 2, name = "Journeyman Campfire", perk = "Allows up to 5 camp features", requiredSkill = 90 },
            { tier = 3, name = "Expert Campfire", perk = "Allows up to 10 camp features", requiredSkill = 220 },  -- Blueprint only requires 200
            { name = "Cookie's Feast", perk ="Contains Stamina-boosting food", requiredSkill = 140 },
            { code = "CO", name = "Iron Oven", icon = 629055, perk = "Required for advanced cooking recipes", requiredSkill = 300 },
        },
    },
    Cosmetic = {
        objects = {
            { code = "SB", name = "Scarlet Banner", icon = 134503, perk = "Purely cosmetic" },
        },
    },
    Enchanting = {
        code = "E",
        objects = {
            { tier = 1, name = "Enchanted Lute", icon = 4631367, requiredSkill = 20 },
            { tier = 2, name = "Arcane Salvager", icon = 986482, perk = "More efficient Disenchanting", requiredSkill = 140 },
            { tier = 3, name = "Arcane Forge", icon = 3622205, perk = "Required for certain recipes", requiredSkill = 300 },
        },
        buff = {
            { minLevel = 1,  buff = "+28 Armor" },
            { minLevel = 10, buff = "+71 Armor, +2 All Stats" },
            { minLevel = 20, buff = "+114 Armor, +4 All Stats" },
            { minLevel = 30, buff = "+163 Armor, +7 All Stats, +6 All Resist" },
            { minLevel = 40, buff = "+211 Armor, +9 All Stats, +12 All Resist" },
            { minLevel = 50, buff = "+260 Armor, +12 All Stats, +16 All Resist" },
            { minLevel = 60, buff = "+308 Armor, +13 All Stats, +22 All Resist" },
        },
        buffExclusiveWith = "Mark of the Wild",
        buffTip = "armor/stats/resist",
    },
    Engineering = {
        code = "G",
        objects = {
            { tier = 1, name = "Reagent Bot", icon = 133871, perk = "Buy reagents", requiredSkill = 20 },
            { tier = 2, name = "Repair Bot", icon = 1336885, perk = "Buy reagents and repair gear", requiredSkill = 140 },
            { tier = 3, name = "Anarchist's Workbench", icon = 4624728, perk = "Required for certain recipes", requiredSkill = 300 },
        },
    },
    ["First Aid"] = {
        code = "D",
        objects = {
            { tier = 1, name = "First Aid Kit", icon = 133681, requiredSkill = 20 },
            { tier = 2, name = "Toxin Study", icon = 463860, perk = "Contains healing potions and anti-venom", requiredSkill = 140 },
            { tier = 3, name = "Plague Doctor's Laboratory", icon = 4626285, perk = "Contains healing potions and poultices", requiredSkill = 300 },
        },
        buff = {
            { minLevel = 1,  buff = "+3 Stamina" },
            { minLevel = 12, buff = "+8 Stamina" },
            { minLevel = 24, buff = "+21 Stamina" },
            { minLevel = 36, buff = "+34 Stamina" },
            { minLevel = 48, buff = "+45 Stamina" },
            { minLevel = 60, buff = "+56 Stamina" },
        },
        buffExclusiveWith = "Power Word: Fortitude",
        buffTip = "stamina",
    },
    Fishing = {
        code = "F",
        objects = {
            { tier = 1, name = "Fish Bowl", icon = 4777763, requiredSkill = 20 },
            { tier = 2, name = "Fishing Rack", icon = 1053359, perk = "Allows catching uncommon fish for 1 hour\nContains fishing lures", requiredSkill = 140 },
            { tier = 3, name = "Fishing Hut", icon = 132930, perk = "Allows catching rare fish for 1 hour\nContains fishing lures", requiredSkill = 300 },
        },
        buff = "+8% All Stats",
        buffExclusiveWith = "Blessing of Kings",
        buffTip = "all stats",
    },
    Herbalism = {
        code = "H",
        objects = {
            { tier = 1, name = "Incense Candle", icon = 133751, requiredSkill = 20 },
            { tier = 2, name = "Greenhouse", icon = 134188, perk = "Grow herbs from planted seeds", requiredSkill = 140 },
            { tier = 3, name = "Seed Hybridizer", icon = 656440,perk = "Multiply or combine seeds", requiredSkill = 300 },
        },
        buff = {
            { minLevel = 1,  buff = "+2 Intellect" },
            { minLevel = 14, buff = "+6 Intellect" },
            { minLevel = 28, buff = "+12 Intellect" },
            { minLevel = 42, buff = "+18 Intellect" },
            { minLevel = 56, buff = "+25 Intellect" },
        },
        buffExclusiveWith = "Arcane Intellect",
        buffTip = "intellect",
    },
    Leatherworking = {
        code = "L",
        objects = {
            { tier = 1, name = "Camp Tent", icon = 134250, requiredSkill = 20 },
            { tier = 2, name = "Tanning Rack", icon = 4559256, perk = "Required for certain reagents", requiredSkill = 125 },
            { tier = 3, name = "Sewing Machine", icon = 3622223, perk = "Required for certain recipes", requiredSkill = 300 },
        },
        buff = "Rested Experience",
        buffDetail = "up to 5% of a level",
        buffTip = "rested xp"
    },
    Mining = {
        code = "M",
        objects = {
            { tier = 1, name = "Lodestone", icon = 134419, requiredSkill = 20 },
            { tier = 2, name = "Rock Garden", icon = 134385, perk = "Spawns a common mining node", requiredSkill = 140 },
            { tier = 3, name = "Molten Foundry", icon = 5931157, perk = "Required for certain recipes", requiredSkill = 300 },
        },
        buff = {
            { minLevel = 1,  buff = "+12 Melee Attack Power" },
            { minLevel = 12, buff = "+20 Melee Attack Power" },
            { minLevel = 22, buff = "+32 Melee Attack Power" },
            { minLevel = 32, buff = "+49 Melee Attack Power" },
            { minLevel = 42, buff = "+67 Melee Attack Power" },
            { minLevel = 52, buff = "+90 Melee Attack Power" },
        },
        buffExclusiveWith = "Blessing of Might",
        buffTip = "attack power",
    },
    Skinning = {
        code = "S",
        objects = {
            -- The used item is "Camp Chair" but it appears as just "Chair" when placed
            { tier = 1, name = "Chair", icon = 132761, requiredSkill = 20 },
            { tier = 2, name = "Field Guide", icon = 133735, perk = "Grants Track Beasts", requiredSkill = 140 },
            { tier = 3, name = "Trapper's Workbench", icon = 5948139, perk = "Contains 1 trap", requiredSkill = 300 },
        },
        buff = "+2% Critical Strike",
        buffExclusiveWith = "Moonkin Aura",
        buffTip = "critical strike",
    },
    Tailoring = {
        code = "T",
        objects = {
            { tier = 1, name = "Faction Banner", icon = 132484, requiredSkill = 20 },
            { tier = 2, name = "Spinning Wheel", icon = 4777839, perk = "Required for certain reagents", requiredSkill = 140 },
            { tier = 3, name = "Loom", icon = 2067081, perk = "Required for certain recipes", requiredSkill = 300 },
        },
        buff = {
            { minLevel = 1,  buff = "+14 Spirit" },
            { minLevel = 40, buff = "+19 Spirit" },
            { minLevel = 50, buff = "+27 Spirit" },
            { minLevel = 60, buff = "+32 Spirit" },
        },
        buffExclusiveWith = "Divine Spirit",
        buffTip = "spirit",
    },
}

---Camp objects keyed by display name, for tooltip lookup
addon.campObjects = {}
---Camp objects keyed by code (e.g. "A2" for the Alchemy Fermenter), used to store a pin's objects
addon.campObjectsByCode = {}

-- Objects inherit buff fields from their profession unless they define their own
local INHERITED_FIELDS = { "buff", "buffDetail", "buffExclusiveWith", "buffTip" }
for profession, data in pairs(professions) do
    for _, object in ipairs(data.objects) do
        object.profession = profession

        for _, field in ipairs(INHERITED_FIELDS) do
            if object[field] == nil then
                object[field] = data[field]
            end
        end

        addon.campObjects[object.name] = object

        -- Camp objects can define a custom code (e.g., "CO" for Iron Oven), otherwise it is generated from the profession code and tier (e.g., "A2" for Fermenter)
        object.code = object.code or object.tier and data.code .. object.tier
        if object.code then
            addon.campObjectsByCode[object.code] = object
        end
    end
end
