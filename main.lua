-- Chaos content extracted from the user-supplied Handsome Devils build.
-- Original authors are credited in metadata.json and CREDITS.md.
CHAOS_DECK = {}
local mod = SMODS.current_mod
chdk_config = mod.config

mod.optional_features = { object_weights = true, quantum_enhancements = true }

function CHAOS_DECK.pack(...)
    return { n = select('#', ...), ... }
end

function CHAOS_DECK.card_counts_as_face(card)
    return card and type(card.is_face) == 'function' and card:is_face() or false
end

local suit_query = setmetatable({}, { __mode = 'k' })
function CHAOS_DECK.safe_has_no_suit(card)
    if not card or suit_query[card] then return false end
    suit_query[card] = true
    local ok, result = pcall(SMODS.has_no_suit, card)
    suit_query[card] = nil
    return ok and result == true
end

local wild_query = setmetatable({}, { __mode = 'k' })
function CHAOS_DECK.is_wild(card)
    if not card then return false end
    local center = card.config and card.config.center
    if center and center.key == 'm_wild' then return true end
    if wild_query[card] or type(SMODS.has_enhancement) ~= 'function' then return false end
    wild_query[card] = true
    local ok, result = pcall(SMODS.has_enhancement, card, 'm_wild')
    wild_query[card] = nil
    return ok and result == true
end

SMODS.Atlas { key = 'SUITS', path = 'SUITS.png', px = 71, py = 95 }
SMODS.Atlas { key = 'SUITS_UI', path = 'SUITS_UI.png', px = 18, py = 18 }
SMODS.Atlas { key = 'Extras', path = 'EHD.png', px = 71, py = 95 }
SMODS.Atlas { key = 'Consumables', path = 'THD.png', px = 71, py = 95 }
SMODS.Atlas { key = 'Jokers', path = 'Krusty.png', px = 71, py = 95 }
SMODS.Atlas { key = 'HDtags', path = 'ChaosTag.png', px = 34, py = 34 }
SMODS.Gradient {
    key = 'chaos_abilities',
    colours = { HEX('c9a500'), HEX('A782D1'), HEX('479d7a'), HEX('ff5d9b'),
        HEX('6CA2A6'), HEX('7a73bb'), HEX('4189e9'), HEX('4f6367'), HEX('6e8965') },
    cycle = 2 * math.pi / 1.5,
}
G.C.CHAOS_DECK_CHAOS_ABILITIES = SMODS.Gradients.chdk_chaos_abilities

for _, path in ipairs({
    'content/chaos_pack.lua',
    'content/chaos.lua',
    'content/krusty.lua',
    'content/booster.lua',
    'content/chaos_tag.lua',
    'content/wild.lua',
    'content/collection.lua',
}) do
    assert(SMODS.load_file(path))()
end

mod.calculate = function(self, context)
    if type(context) ~= 'table' then return end
    if context.stay_flipped and CHAOS_DECK.is_wild(context.other_card) then
        return { prevent_stay_flipped = true }
    end
    if context.starting_shop then CHAOS_DECK.chaos_force_first_shop_standard() end
    return CHAOS_DECK.calculate_chaos_suits(context)
end

mod.config_tab = function()
    return { n = G.UIT.ROOT, config = {
        align = 'cm', padding = 0.1, colour = G.C.CLEAR, r = 0.1,
    }, nodes = {
        create_toggle({ label = localize('chdk_config_chaos_mode'),
            ref_table = chdk_config, ref_value = 'enableChaosSuits' }),
        create_toggle({ label = localize('chdk_config_chaos_packs'),
            ref_table = chdk_config, ref_value = 'enableChaosPackSpawning' }),
    } }
end
