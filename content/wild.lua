-- The original Wild Enhancement tweak, isolated from other vanilla changes.
local mod = SMODS.current_mod
local previous_set_debuff = mod.set_debuff
mod.set_debuff = function(card)
    -- Wild immunity must take precedence over Wraith adjacency.
    if CHAOS_DECK.is_wild(card) then return 'prevent_debuff' end
    if previous_set_debuff then return previous_set_debuff(card) end
end

SMODS.Enhancement:take_ownership('wild', {
    any_suit = true,
    loc_vars = function(self, info_queue, card)
        if CHAOS_DECK.is_chaos_run_active() then
            info_queue[#info_queue + 1] = { set = 'Other', key = 'chdk_wild_chaos' }
        end
        return {}
    end,
    calculate = function(self, card, context)
        if context.stay_flipped and context.other_card == card then
            return { prevent_stay_flipped = true }
        end
    end,
}, true)
