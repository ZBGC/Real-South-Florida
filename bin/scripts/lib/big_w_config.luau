--!nonstrict
-- The Big W - settings. Edit, save, and the bar rebuilds itself while the game runs.

local Config = {}

-- Where the bar stands until you use "Move The Big W Here": the beachfront by the
-- Fort Lauderdale hotels (Waning Sands). heading_deg turns the guest side to the ocean.
Config.default_place = { x = 625.0, y = 4050.0, z = 4.2, heading_deg = -72.3 }

Config.build_distance = 120.0    -- metres: the bar is built when you come this close...
Config.remove_distance = 160.0   -- ...and removed when you are this far away
Config.custom_models = true      -- The Big W's own deck, bar, awning, umbrellas and sign (mods\stream\addon)
Config.guests = true             -- bartender and guests
Config.food_truck = true         -- parked food truck beside the deck
Config.night_lights = true       -- warm light under the awning and string lights after dark

-- Music: put your own .wav files in scripts\big_w\music\ named track01.wav, track02.wav, ...
-- (up to track40.wav). They play in order, then start again. Without any, a small built-in loop plays.
Config.music = true
Config.music_volume = 0.55       -- 0 to 1
Config.music_reach = 55.0        -- metres

Config.charge_money = false      -- true: every order costs its price from your wallet

-- The menu, top to bottom (12 lines at most).
--   heal: health given back. alcohol: how much it counts toward getting tipsy (0 = none).
Config.menu = {
    { name = "Bluey", note = "bright blue Long Island Iced Tea", price = 18, heal = 60, alcohol = 1.5, kind = "drink", prop = "bigw_bluey", fallback = "prop_am_drinkable_bluelagoon_01a" },
    { name = "Las Olas Mojito", note = "rum, lime, mint", price = 15, heal = 35, alcohol = 1.0, kind = "drink", prop = "prop_am_drinkable_cocktail_mojito_01a", fallback = "prop_am_drink_cocktail_03b" },
    { name = "Wharf Rum Punch", note = "dark rum, pineapple", price = 16, heal = 35, alcohol = 1.0, kind = "drink", prop = "prop_am_drinkable_rumrunner_01a", fallback = "prop_am_drink_cocktail_02a" },
    { name = "Miami Vice Frozen", note = "half colada, half daiquiri", price = 17, heal = 40, alcohol = 1.0, kind = "drink", prop = "prop_am_drinkable_pinacolada_01a", fallback = "prop_am_drink_cocktail_02a" },
    { name = "Green Cup Special", note = "ask the bartender", price = 20, heal = 40, alcohol = 1.5, kind = "drink", prop = "prop_am_drink_cocktail_03b", fallback = "prop_am_drink_cocktail_03a" },
    { name = "Birria Tacos", note = "three, with consome", price = 16, heal = 80, alcohol = 0.0, kind = "food" },
    { name = "Lobster Roll", note = "warm butter, brioche", price = 28, heal = 100, alcohol = 0.0, kind = "food" },
    { name = "Wood-Fired Pizza", note = "whole pie", price = 22, heal = 100, alcohol = 0.0, kind = "food" },
    { name = "Ice Water", note = "sobers you up", price = 0, heal = 5, alcohol = -2.0, kind = "drink", prop = "prop_am_drink_cocktail_03a", fallback = "prop_am_drink_cocktail_03c" },
}

-- Tipsy effect: it starts after about two drinks and grows with each one.
Config.tipsy = true
Config.tipsy_from = 2.0          -- alcohol level where the camera starts to sway
Config.tipsy_full = 6.0          -- level of the strongest sway
Config.sober_minutes_per_drink = 1.5

return Config
