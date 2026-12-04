SMODS.current_mod.custom_collection_tabs = function()
    return {
        UIBox_button({button = 'your_collection_chdk_chaos_suits',
            label = {localize('k_chdk_chaos_suits')}, minw = 5, minh = 1,
            id = 'your_collection_chdk_chaos_suits', focus_args = {snap_to = true}}),
    }
end

local chaos_preview_order = {
    'chdk_smiles', 'chdk_magic_balls', 'chdk_dice', 'chdk_rubies',
    'chdk_flowers', 'chdk_leaves', 'chdk_parking_spots',
    'chdk_wraiths', 'chdk_beans',
}

local pool = {}
for i, suit in ipairs(chaos_preview_order) do
    pool[i] = { id = suit, order = i, mod = SMODS.current_mod }
end

create_UIBox_your_collection_chdk_chaos_suits = function()
    return SMODS.card_collection_UIBox(pool, {5,4}, {
        snap_back = true, hide_single_page = true, collapse_single_page = true,
        no_materialize = true,
        center = 'c_base', h_mod = 1.03,
        back_func = 'your_collection_other_gameobjects',
        modify_card = function(card, entry)
            local suit = entry and entry.id
            local ace = CHAOS_DECK.get_front_for_suit_rank(suit, 'A')
            if ace and card.set_base then card:set_base(ace, true) end
            card.chdk_chaos_preview_suit = suit
            card.ignore_pinned = true
        end,
    })
end

G.FUNCS.your_collection_chdk_chaos_suits = function(e)
    G.SETTINGS.paused = true
    G.FUNCS.overlay_menu{ definition = create_UIBox_your_collection_chdk_chaos_suits() }
end
