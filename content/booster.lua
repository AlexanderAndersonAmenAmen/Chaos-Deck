SMODS.Booster {
    key = 'chaos_pack',
    weight = 0.97,
    kind = 'chdk_chaos',
    cost = 6,
    atlas = 'Extras',
    pos = { x = 5, y = 3 },
    config = { extra = 4, choose = 1 },
    draw_hand = true,
    group_key = 'k_chdk_chaos_pack',
    get_weight = function(self)
        local game = G and G.GAME
        local chaos_deck = game and game.modifiers and game.modifiers.chdk_chaos_deck
        if chaos_deck or chdk_config.enableChaosSuits then return self.weight * 2 end
        return self.weight
    end,
    loc_vars = function(self, info_queue, card)
        local cfg = (card and card.ability) or self.config
        local modifiers = G and G.GAME and G.GAME.modifiers or {}
        local size = math.max(1, (cfg.extra or self.config.extra) + (modifiers.booster_size_mod or 0))
        local choose = math.min((cfg.choose or self.config.choose) + (modifiers.booster_choice_mod or 0), size)
        return { vars = { size, choose }, key = 'p_chdk_chaos_pack' }
    end,
    ease_background_colour = function(self)
        ease_colour(G.C.DYN_UI.MAIN, G.C.PURPLE)
        ease_background_colour({ new_colour = G.C.PURPLE, special_colour = G.C.BLACK, contrast = 2 })
    end,
    particles = function(self)
        G.booster_pack_sparkles = Particles(1, 1, 0, 0, {
            timer = 0.015, scale = 0.2, initialize = true, lifespan = 1,
            speed = 1.1, padding = -1, attach = G.ROOM_ATTACH,
            colours = { G.C.BLACK, G.C.RED, G.C.SECONDARY_SET.Joker,
                G.C.SECONDARY_SET.Planet, G.C.SECONDARY_SET.Tarot, G.C.SECONDARY_SET.Spectral },
            fill = true,
        })
        G.booster_pack_sparkles.fade_alpha = 1
        G.booster_pack_sparkles:fade(1, 0)
    end,
    create_card = function(self, card, i)
        return CHAOS_DECK.create_chaos_pack_tarot(card, i)
    end,
    in_pool = function(self, args)
        local game = G and G.GAME
        local ante = game and game.round_resets and tonumber(game.round_resets.ante) or 0
        return ante >= 2 and (chdk_config.enableChaosPackSpawning
            or CHAOS_DECK.is_chaos_run_active()) or false
    end,
}
