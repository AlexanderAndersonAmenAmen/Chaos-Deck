local tarot_keys = { 'c_sun', 'c_moon', 'c_star', 'c_world' }

function CHAOS_DECK.is_chaos_pack_tarot(card)
    local key = card and card.config and card.config.center and card.config.center.key
    return card and card.ability and card.ability.chdk_chaos_pack_tarot == true
        and CHAOS_DECK.CHAOS_TAROTS and CHAOS_DECK.CHAOS_TAROTS[key] ~= nil or false
end

local function chaos_pack_suits(booster, count)
    local ability = booster and booster.ability
    local chosen = ability and ability.chdk_chaos_pack_suits or {}
    local available, seen = {}, {}
    for _, suit in pairs(CHAOS_DECK.CHAOS_SUITS or {}) do
        if SMODS.Suits[suit] and not seen[suit] then
            available[#available + 1] = suit
            seen[suit] = true
        end
    end
    table.sort(available)
    local pool = {}
    for i = 1, math.max(#tarot_keys, count or 1) do
        if #pool == 0 then

            for _, suit in ipairs(available) do pool[#pool + 1] = suit end
        end
        if #pool == 0 then break end

        local target = chosen[i] or pseudorandom_element(pool, pseudoseed('chdk_chaos_pack_suit_' .. i))
        chosen[i] = target
        for index, suit in ipairs(pool) do
            if suit == target then table.remove(pool, index); break end
        end
    end
    if ability then ability.chdk_chaos_pack_suits = chosen end
    return chosen
end

function CHAOS_DECK.create_chaos_pack_tarot(booster, index)
    local choice = index or 1
    local slot = (choice - 1) % #tarot_keys + 1
    local suits = chaos_pack_suits(booster, choice)

    local target = suits[choice]
    local previous = CHAOS_DECK.creating_chaos_pack_tarot
    CHAOS_DECK.creating_chaos_pack_tarot = target
    local result = CHAOS_DECK.pack(pcall(SMODS.create_card, {
        key = tarot_keys[slot],
        set = 'Tarot',
        area = G.pack_cards,
        skip_materialize = true,
        soulable = false,
        key_append = 'chdk_chaos_pack_tarot',
    }))
    CHAOS_DECK.creating_chaos_pack_tarot = previous
    if not result[1] then error(result[2], 0) end
    local card = result[2]
    if not card then return end
    card.ability.chdk_chaos_pack_tarot = true
    card.ability.chdk_chaos_tarot_suit = target
    card.chdk_chaos_tarot_suit = target
    CHAOS_DECK.refresh_chaos_tarot(card, false)
    card:set_sprites(card.config.center)
    return card
end

function CHAOS_DECK.can_use_chaos_pack_tarot(card)
    return CHAOS_DECK.is_chaos_pack_tarot(card) and G and G.hand and #G.hand.cards > 0 or false
end

function CHAOS_DECK.use_chaos_pack_tarot(card, copier)
    if not CHAOS_DECK.can_use_chaos_pack_tarot(card) then return end
    local game, hand = G.GAME, G.hand
    local target = card.ability.chdk_chaos_tarot_suit
    local source, states = copier or card, {}
    for _, playing_card in ipairs(hand.cards) do
        if not (playing_card.removed or playing_card.REMOVED) then
            states[#states + 1] = { card = playing_card }
        end
    end
    local function live(state)
        local playing_card = state.card
        return G.GAME == game and G.hand == hand and playing_card.area == hand
            and not (playing_card.removed or playing_card.REMOVED or playing_card.getting_sliced)
    end
    G.E_MANAGER:add_event(Event({
        trigger = 'after', delay = 0.4,
        func = function()
            if G.GAME == game then
                play_sound('tarot1')
                if not (source.removed or source.REMOVED) then source:juice_up(0.3, 0.5) end
            end
            return true
        end,
    }))
    for i, state in ipairs(states) do
        local pitch = 1.15 - (i - 0.999) / (#states - 0.998) * 0.3
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0.15,
            func = function()
                if live(state) and state.card.facing == 'front' then
                    state.card:flip()
                    state.turned = true
                    play_sound('card1', pitch)
                    state.card:juice_up(0.3, 0.3)
                end
                return true
            end,
        }))
    end
    for _, state in ipairs(states) do
        G.E_MANAGER:add_event(Event({
            func = function()
                if live(state) then
                    local playing_card = state.card
                    playing_card:change_suit(target)
                    playing_card:set_sprites(playing_card.config.center, playing_card.config.card)
                end
                return true
            end,
        }))
    end
    for i, state in ipairs(states) do
        local pitch = 0.85 + (i - 0.999) / (#states - 0.998) * 0.3
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0.15,
            func = function()
                if live(state) and state.turned and state.card.facing == 'back' then
                    state.card:flip()
                    play_sound('tarot2', pitch, 0.6)
                    state.card:juice_up(0.3, 0.3)
                end
                if i == #states and G.GAME == game and G.hand == hand then
                    hand:unhighlight_all()
                end
                return true
            end,
        }))
    end
    delay(0.5)
end
