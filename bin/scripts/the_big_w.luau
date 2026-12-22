--!nonstrict
-- The Big W v1.2.0 - 1:1 Wharf Fort Lauderdale waterfront venue ("The Big W" on map, "THE WHARF" in-world).
-- Runs on VISE 0.9.5 or newer; needs no other plugin.
-- Features: Las Olas New River waterfront default, solid walkable Astroturf deck, entrance pergola archway,
-- bartender Jaden, fluffy white Komondor dog Big Ben (give him a Bluey for a Focus Boost!), and a real
-- holdable, drinkable ([Q]), throwable ([G]) Blue Long Island Iced Tea ("Bluey").
-- License: MIT
--
-- Natives are called from vise.on_tick only. Menu buttons just leave a request for the next tick.
-- Everything the script makes (props, food trucks, people, Big Ben, blip, prompts, music, camera sway) is
-- removed again when you leave, when the script reloads and when it unloads.

local VERSION = "1.2.0"
local TAG = "[TheBigW] "

local ok_cfg, Config = pcall(require, "big_w_config")
if not ok_cfg or type(Config) ~= "table" then
    vise.log(TAG .. "ERROR: could not load scripts/lib/big_w_config.luau: " .. tostring(Config))
    return
end
local ok_lay, Layout = pcall(require, "big_w_layout")
if not ok_lay or type(Layout) ~= "table" then
    vise.log(TAG .. "ERROR: could not load scripts/lib/big_w_layout.luau: " .. tostring(Layout))
    return
end
local ok_ui, GameUI = pcall(require, "game_ui")
local ok_npc, NpcDirector = pcall(require, "npc_director")
local ok_nav, WorldNav = pcall(require, "world_nav")

local DECK_TOP = 0.02            -- the deck's walking surface above the ground
local DRUNK_SHAKE = 0x38208C89
local WALLET = 0x96F2DE61
local HAND_BONE = 28422
local NO_KEY = "0x0000000000000000"
local MAX_IN_FLIGHT = 4
local DELETE_PER_TICK = 8
local FIND_TICKS = 180
local SAVE_KEYS = { "x", "y", "z", "h" }

local floor, sqrt, sin, cos, pi = math.floor, math.sqrt, math.sin, math.cos, math.pi

-- ------------------------------------------------------------------ small helpers

local function N(name, sig, ...)
    local ok, a, b, c = pcall(vise.native.call, name, sig, ...)
    if ok then
        return a, b, c
    end
    return nil
end

local function valid(h)
    if h == nil then
        return false
    end
    local ok, yes = pcall(vise.native.handle_valid, h)
    return ok and yes == true
end

local function exists(h)
    return valid(h) and N("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true
end

local function clamp(v, lo, hi)
    if v < lo then
        return lo
    elseif v > hi then
        return hi
    end
    return v
end

local function key32(name)
    local h = vise.joaat(name)
    if type(h) == "number" and h < 0 then
        h = h + 4294967296
    end
    return h
end

local model_keys = {}
local function model_key(name)
    if model_keys[name] == nil then
        model_keys[name] = vise.mm3_64(name)
    end
    return model_keys[name]
end

local logged = {}
local function log_once(id, text)
    if not logged[id] then
        logged[id] = true
        vise.log(TAG .. text)
    end
end

local function notify(title, body, seconds)
    if ok_ui and type(GameUI.hint) == "function" then
        pcall(GameUI.hint, title, body, seconds or 5)
    end
end

-- ------------------------------------------------------------------ saved choices

local saved = {}
local function load_value(key, default)
    local ok, v = pcall(vise.storage.get, key)
    if ok and type(v) == type(default) then
        return v
    end
    return default
end
local function save_value(key, v)
    saved[key] = v
    pcall(vise.storage.set, key, v)
end

local PRESETS = Config.presets or {
    river = { name = "New River Waterfront (Las Olas)", x = 124.0, y = 4378.0, z = 1.0, heading_deg = -78.0 },
    beach = { name = "Fort Lauderdale Beach", x = 625.0, y = 4050.0, z = 4.2, heading_deg = -72.3 },
}
local D = Config.default_place or PRESETS.river
local place = {
    x = load_value("x", D.x),
    y = load_value("y", D.y),
    z = load_value("z", D.z),
    h = load_value("h", math.rad(D.heading_deg)),
}
-- Once, for v1.1 users: the old beach default becomes the new river default. A place you chose yourself stays.
if load_value("spot_ver", 0) < 2 then
    local old = PRESETS.beach
    if old and math.abs(place.x - old.x) < 1.0 and math.abs(place.y - old.y) < 1.0 then
        place = { x = D.x, y = D.y, z = D.z, h = math.rad(D.heading_deg) }
        for _, k in ipairs(SAVE_KEYS) do
            save_value(k, place[k])
        end
    end
    save_value("spot_ver", 2)
end
local opt = {
    open = load_value("open", true),
    guests = load_value("guests", Config.guests ~= false),
    truck = load_value("truck", Config.food_truck ~= false),
    music = load_value("music", Config.music ~= false),
    volume = load_value("volume", Config.music_volume or 0.55),
}

local function spot_label()
    for _, p in pairs(PRESETS) do
        if math.abs(place.x - p.x) < 2.0 and math.abs(place.y - p.y) < 2.0 then
            return p.name or "Fort Lauderdale"
        end
    end
    return string.format("Custom (%.0f, %.0f)", place.x, place.y)
end

local function to_world(lx, ly)
    local c, s = cos(place.h), sin(place.h)
    return place.x + lx * c - ly * s, place.y + lx * s + ly * c
end

-- ------------------------------------------------------------------ player

local me = { ped = nil, x = 0.0, y = 0.0, z = 0.0, dist = 1e9 }

local function read_player()
    local ped = N("PLAYER::GET_PLAYER_PED", "i32->h", 0)
    if not valid(ped) then
        me.ped = nil
        return false
    end
    local x, y, z = N("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        me.ped = nil
        return false
    end
    me.ped, me.x, me.y, me.z = ped, x, y, z
    local dx, dy = x - place.x, y - place.y
    me.dist = sqrt(dx * dx + dy * dy)
    return true
end

local function player_vehicle()
    local v = me.ped and N("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", me.ped, false) or nil
    if exists(v) then
        return v
    end
    return nil
end

-- ------------------------------------------------------------------ props
-- VISE::_CREATE_OBJECT only queues an object, so each one is looked for on the next ticks.

local owned = {}      -- handle -> true
local truck_objs = {} -- handle -> true (subset of owned for custom food trucks + their colliders)
local waiting = {}    -- placed in the queue, not found yet
local queue = {}      -- still to place
local closing = {}    -- handles waiting to be deleted a few per tick so leaving never hitches/crashes

local function ask_model(name)
    local key = model_key(name)
    if N("STREAMING::IS_MODEL_VALID", "u64->b", key) == false then
        return false
    end
    N("STREAMING::REQUEST_MODEL", "u64->", key)
    return true
end

local function model_ready(name)
    return N("STREAMING::HAS_MODEL_LOADED", "u64->b", model_key(name)) == true
end

local function delete_object(h, detach)
    owned[h] = nil
    truck_objs[h] = nil
    if exists(h) then
        if detach then
            N("ENTITY::DETACH_ENTITY", "h,b,b->", h, false, false)
        end
        N("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h))
    end
end

local function find_object(w)
    local key = model_key(w.model)
    for pass = 1, 2 do
        local h = N("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", w.x, w.y, w.z, w.radius or 0.35, key, NO_KEY, pass == 1)
        if valid(h) and not owned[h] then
            return h
        end
    end
    return nil
end

-- item: model, x, y, z, heading (radians), ghost, carried, truck_obj, done(handle)
local function place_object(item)
    if N("VISE::_CREATE_OBJECT", "u64,v3,b->i32", model_key(item.model), item.x, item.y, item.z, false) ~= 1 then
        return false
    end
    item.ticks = 0
    waiting[#waiting + 1] = item
    return true
end

local function settle_object(w, h)
    owned[h] = true
    if w.truck_obj then
        truck_objs[h] = true
    end
    if w.cancelled then
        delete_object(h)
        return
    end
    if w.carried then
        N("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
    else
        N("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, w.x, w.y, w.z, false, false, false, 0.0)
        N("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, w.heading or 0.0)
        N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
        if w.ghost then
            N("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
        end
    end
    if w.done then
        w.done(h)
    end
end

local function tick_waiting()
    local keep = {}
    local list = waiting
    waiting = {}
    for _, w in ipairs(list) do
        local h = find_object(w)
        if h then
            settle_object(w, h)
        else
            w.ticks = w.ticks + 1
            if w.ticks < FIND_TICKS then
                keep[#keep + 1] = w
            elseif w.missed then
                w.missed()
            end
        end
    end
    for _, w in ipairs(waiting) do   -- added by a done() above
        keep[#keep + 1] = w
    end
    waiting = keep
end

local function in_flight()
    local n, busy = 0, {}
    for _, w in ipairs(waiting) do
        busy[w.model] = true
        if w.build and not w.cancelled then
            n = n + 1
        end
    end
    return n, busy
end

-- ------------------------------------------------------------------ building the bar

local state = "away"             -- away, ground, models, props, open, closing
local state_s = 0.0
local floor_z = place.z
local models = {}
local built = 0
local crew = nil
local truck = nil
local truck_wait = nil
local prompts = {}
local big_ben = nil              -- { ped, dict, clip, mood_until } fluffy white Komondor dog!
local big_ben_prompt = nil       -- live prompt next to Big Ben ("Give Big Ben a Bluey" / "Pet Big Ben")
local big_ben_prompt_bluey = false
local serving = nil              -- the order animation currently playing
local hand_drink = nil           -- { item, model, glass, sips, cooldown } held, drinkable ([Q]) & throwable ([G])!
local thrown_glasses = {}        -- { h, age } thrown glasses flying in physics before cleanup

local function set_state(s)
    state = s
    state_s = 0.0
end

-- The deck is a raised dock: its floor lies on the highest ground under it, so no sand comes through on a
-- sloping bank, and its sides reach 1.6 m down. Odd readings (a wall, a parked car) are left out.
local function measure_floor()
    if not ok_nav then
        return true
    end
    local samples = {}
    for _, lx in ipairs({ -10.5, -5.0, 0.0, 5.0, 10.5 }) do
        for _, ly in ipairs({ -4.2, 0.5, 5.5, 10.8 }) do
            local x, y = to_world(lx, ly)
            local ok, z, exact = pcall(WorldNav.resolve_ground_z, x, y, place.z + 1.2, place.z, { use_approx_fallback = false })
            if ok and exact == true and type(z) == "number" and math.abs(z - place.z) < 2.2 then
                samples[#samples + 1] = z
            end
        end
    end
    if #samples == 0 then
        return false
    end
    table.sort(samples)
    local middle = samples[math.ceil(#samples / 2)]
    floor_z = middle
    for _, z in ipairs(samples) do
        if z <= middle + 0.7 then
            floor_z = z
        end
    end
    return true
end

local function ground_at(x, y)
    if ok_nav then
        local ok, z, exact = pcall(WorldNav.resolve_ground_z, x, y, floor_z + 0.6, floor_z, { use_approx_fallback = false })
        if ok and exact == true and type(z) == "number" and math.abs(z - floor_z) < 2.0 then
            return z
        end
    end
    return floor_z
end

local function want_model(name)
    if models[name] == nil then
        if ask_model(name) then
            models[name] = "asked"
        else
            models[name] = "missing"
            log_once("m_" .. name, "model not found, left out: " .. name)
        end
    end
    return models[name] ~= "missing"
end

local function has_custom_trucks()
    return Config.custom_models ~= false and models["bigw_truck_tacos"] == "ready"
end

-- The model an item uses: its own, or a stock stand-in for one of The Big W's own models.
local function start_models()
    models = {}
    for _, item in ipairs(Layout.items) do
        item.use = nil
        if item.kind ~= "own" then
            item.use = want_model(item.model) and item.model or nil
        elseif Config.custom_models ~= false and want_model(item.model) then
            item.use = item.model
        else
            local other = Layout.stand_in[item.model]
            if other and want_model(other) then
                item.use = other
            end
        end
    end
end

local function models_done()
    local all = true
    for name, st in pairs(models) do
        if st == "asked" then
            if model_ready(name) then
                models[name] = "ready"
            else
                all = false
            end
        end
    end
    return all
end

local function enqueue_item(item, own_bar)
    if not (item.use and models[item.use] == "ready") then
        return
    end
    if item.need_own and not own_bar then
        return
    end
    local x, y = to_world(item.x, item.y)
    local on_deck = item.on_deck or math.abs(item.x) < 11.1 and item.y > -4.5 and item.y < 11.25
    local base = floor_z
    if item.model ~= "bigw_deck" then
        base = on_deck and floor_z + DECK_TOP or ground_at(x, y)
    end
    local is_ghost = item.kind == "ghost" and (own_bar or not item.fb)
    queue[#queue + 1] = {
        model = item.use, x = x, y = y, z = base + item.z, heading = place.h + math.rad(item.h),
        build = true, ghost = is_ghost, truck_obj = item.grp == "truck",
    }
end

local function start_props()
    queue = {}
    built = 0
    local own_bar = models["bigw_bar"] == "ready"
    for _, item in ipairs(Layout.items) do
        if item.grp ~= "truck" or opt.truck then
            enqueue_item(item, own_bar)
        end
    end
end

-- Whoever stands where the raised floor appears (after a teleport, say) is put on top of it.
local lift_wait = 0.0

local function lift_player(dt)
    lift_wait = lift_wait - dt
    if lift_wait > 0 or not me.ped or models["bigw_deck"] ~= "ready" or player_vehicle() then
        return
    end
    lift_wait = 0.5
    local dx, dy = me.x - place.x, me.y - place.y
    local c, d = cos(place.h), sin(place.h)
    local lx, ly = dx * c + dy * d, -dx * d + dy * c
    local below = floor_z + DECK_TOP + 1.0 - me.z      -- a standing person's middle is 1 m above their feet
    if math.abs(lx) < 11.2 and ly > -4.6 and ly < 11.3 and below > 0.12 and below < 2.6 then
        N("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", me.ped, me.x, me.y, floor_z + DECK_TOP + 1.05, false, false, false, 0.0)
    end
end

-- Never two of one model at the same time: they are told apart only by where they stand.
local function tick_props()
    local n, busy = in_flight()
    local at = 1
    while n < MAX_IN_FLIGHT and at <= #queue do
        local item = queue[at]
        if busy[item.model] then
            at = at + 1
        else
            table.remove(queue, at)
            if place_object(item) then
                busy[item.model] = true
                built = built + 1
                n = n + 1
            end
        end
    end
    return #queue == 0 and n == 0
end

-- ------------------------------------------------------------------ animation

local PLAY_ONCE, PLAY_LOOP, PLAY_HOLD = 0, 1, 2

local function dict_ready(dict)
    local key = key32(dict)
    if N("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", key) == true then
        return true
    end
    N("STREAMING::REQUEST_ANIM_DICT", "u32->", key)
    return false
end

local function play_anim(ped, dict, clip, flags)
    local b = buffer.create(0x200)
    buffer.writeu32(b, 0x08, key32(dict))
    buffer.writeu32(b, 0x0C, type(clip) == "number" and clip or key32(clip))
    buffer.writef32(b, 0x14, 1.0)
    buffer.writef32(b, 0x18, 1.0)
    buffer.writef32(b, 0x20, 0.25)
    buffer.writef32(b, 0x24, 0.25)
    buffer.writei32(b, 0x28, -1)
    buffer.writeu32(b, 0x38, flags)
    buffer.writef32(b, 0x50, 0.25)
    N("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", ped, b)
end

-- Glasses are handed out one at a time and appear above head height, so a new one is never
-- mistaken for a glass that already stands or is held close by. got(handle) runs once it is there.
local glasses = {}

local function hand_glass(ped, model, x, y, z, got, first)
    table.insert(glasses, first and 1 or #glasses + 1, {
        model = model, x = x, y = y, z = z, radius = 0.8, carried = true,
        done = function(h)
            if not exists(ped) or got(h) == false then
                delete_object(h)
                return
            end
            local bone = N("PED::GET_PED_BONE_INDEX", "h,i32->i32", ped, HAND_BONE)
            -- Upright hand hold: visibly carries the Blue Long Island glass above your knuckles as you walk!
            local ox, oy, oz = 0.02, 0.03, -0.04
            if ped == me.ped then
                ox, oy, oz = 0.03, 0.02, -0.05
            end
            N("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, ped, type(bone) == "number" and bone or -1, ox, oy, oz, 0.0, 0.0, 0.0, false, false, false, false, 2)
        end,
    })
end

local function tick_glasses()
    if #glasses == 0 then
        return
    end
    local _, busy = in_flight()
    if not busy[glasses[1].model] then
        place_object(table.remove(glasses, 1))
    end
end

-- ------------------------------------------------------------------ people

local people = {}                -- { ped, dict, clips, at, wait, glass, seated }

local function take_glass(p)
    if p.glass then
        delete_object(p.glass, true)
        p.glass = nil
    end
end

local function hire(list, i, spec, tag)
    local name = list[i]
    if name == nil then
        log_once("p_" .. tag, "no usable character model for: " .. tag)
        return
    end
    if N("STREAMING::IS_MODEL_VALID", "u64->b", model_key(name)) == false then
        hire(list, i + 1, spec, tag)
        return
    end
    local x, y = to_world(spec.x, spec.y)
    local mine = crew
    crew:spawn_async({
        model = name, x = x, y = y, z = floor_z + DECK_TOP, heading = place.h + math.rad(spec.h),
        snap_ground = false, search_radius = 1.5, timeout_ms = 8000, tag = tag,
        block_non_temp_events = spec.staff == true, invincible = false,
    }, function(ped)
        if crew ~= mine then
            return
        end
        if ped then
            if spec.seated then
                N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
            end
            local p = { ped = ped, dict = spec.dict, clips = spec.clips, at = 0, wait = 0.25 + #people * 0.25, seated = spec.seated == true }
            people[#people + 1] = p
            if spec.glass and models[spec.glass] == "ready" then
                hand_glass(ped, spec.glass, x, y, floor_z + 2.2, function(h)
                    if crew ~= mine then
                        return false
                    end
                    p.glass = h
                end)
            end
        else
            hire(list, i + 1, spec, tag)
        end
    end)
end

local function spawn_dog(list, i, spec)
    local name = list[i]
    if name == nil then
        log_once("p_dog", "no usable Komondor/poodle model found for Big Ben")
        return
    end
    if N("STREAMING::IS_MODEL_VALID", "u64->b", model_key(name)) == false then
        spawn_dog(list, i + 1, spec)
        return
    end
    local x, y = to_world(spec.x, spec.y)
    local mine = crew
    crew:spawn_async({
        model = name, x = x, y = y, z = floor_z + DECK_TOP + 0.02, heading = place.h + math.rad(spec.h),
        snap_ground = false, search_radius = 1.5, timeout_ms = 8000, tag = "big_ben",
        block_non_temp_events = true, invincible = true,
    }, function(ped)
        if crew ~= mine then
            return
        end
        if ped then
            N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
            big_ben = {
                ped = ped,
                idle_dict = spec.idle_dict, idle_clip = spec.idle_clip,
                drink_dict = spec.drink_dict, drink_clip = spec.drink_clip,
                bark_dict = spec.bark_dict, bark_clip = spec.bark_clip,
                mood_until = 0.0, wait = 0.25,
            }
            dict_ready(spec.idle_dict)
            dict_ready(spec.drink_dict)
            dict_ready(spec.bark_dict)
            vise.log(TAG .. "Big Ben (" .. name .. ") is hanging out on the Wharf lawn!")
        else
            spawn_dog(list, i + 1, spec)
        end
    end)
end

local function open_people()
    if not opt.guests or not ok_npc or crew then
        return
    end
    local ok, c = pcall(NpcDirector.Director.new)
    if not ok or type(c) ~= "table" then
        return
    end
    crew = c
    people = {}
    big_ben = nil
    local b = Layout.bartender
    hire(b.models, 1, { x = b.x, y = b.y, h = b.h, dict = b.dict, clips = b.clips, staff = true }, "jaden_bartender")
    if Layout.dog and Layout.dog.models then
        spawn_dog(Layout.dog.models, 1, Layout.dog)
    end
    for i, g in ipairs(Layout.guests) do
        local set = Layout.guest_models[g.set]
        local turn = {}
        for k = 0, #set - 1 do
            turn[#turn + 1] = set[(i + k - 1) % #set + 1]
        end
        local act = Layout.guest_acts[g.act]
        hire(turn, 1, { x = g.x, y = g.y, h = g.h, dict = act.dict, clips = act.clips, glass = g.glass, seated = g.seated }, "guest " .. i)
    end
end

local function close_people()
    for _, p in ipairs(people) do
        take_glass(p)
    end
    if crew then
        pcall(function()
            crew:cleanup("delete")
        end)
    end
    crew = nil
    people = {}
    big_ben = nil
end

local function tick_people(dt)
    if not crew then
        return
    end
    pcall(function()
        crew:tick(dt)
    end)
    if big_ben then
        if not exists(big_ben.ped) then
            big_ben = nil
        else
            if big_ben.mood_until > 0 then
                big_ben.mood_until = big_ben.mood_until - dt
            end
            big_ben.wait = big_ben.wait - dt
            if big_ben.wait <= 0 then
                big_ben.wait = 1.0
                if big_ben.mood_until <= 0 and big_ben.idle_dict and dict_ready(big_ben.idle_dict) then
                    local playing = N("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", big_ben.ped, key32(big_ben.idle_dict), key32(big_ben.idle_clip), 3)
                    if playing ~= true then
                        play_anim(big_ben.ped, big_ben.idle_dict, big_ben.idle_clip, PLAY_LOOP)
                    end
                end
            end
        end
    end
    for i = #people, 1, -1 do
        local p = people[i]
        p.wait = p.wait - dt
        if p.wait <= 0 then
            p.wait = 1.0
            if not exists(p.ped) then
                take_glass(p)
                table.remove(people, i)
            elseif N("PED::IS_PED_FLEEING", "h->b", p.ped) == true or N("PED::IS_PED_IN_COMBAT", "h,h->b", p.ped, me.ped) == true then
                if p.seated then
                    N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", p.ped, false)
                    p.seated = false
                end
                p.scared = true          -- leave them to the game from here on
                take_glass(p)
            elseif not p.scared and dict_ready(p.dict) then
                local clip = p.clips[p.at]
                local playing = clip and N("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", p.ped, key32(p.dict), type(clip) == "number" and clip or key32(clip), 3)
                if playing ~= true then
                    p.at = p.at % #p.clips + 1
                    play_anim(p.ped, p.dict, p.clips[p.at], #p.clips == 1 and PLAY_LOOP or PLAY_ONCE)
                end
            end
        end
    end
end

-- ------------------------------------------------------------------ food trucks (4 custom trailers OR fallback taco van)

local function close_truck()
    if truck and exists(truck) and truck ~= player_vehicle() then
        N("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(truck))
    end
    truck = nil
    if truck_wait then
        truck_wait.cancelled = true
    end
    -- Remove any spawned custom food trucks + their solid colliders
    local list = {}
    for h in pairs(truck_objs) do
        list[#list + 1] = h
    end
    for _, h in ipairs(list) do
        delete_object(h)
    end
    for _, w in ipairs(waiting) do
        if w.truck_obj then
            w.cancelled = true
        end
    end
    for i = #queue, 1, -1 do
        if queue[i].truck_obj then
            table.remove(queue, i)
        end
    end
end

local function open_truck()
    if not opt.truck then
        return
    end
    if has_custom_trucks() then
        if next(truck_objs) ~= nil then
            return
        end
        local own_bar = models["bigw_bar"] == "ready"
        for _, item in ipairs(Layout.items) do
            if item.grp == "truck" then
                enqueue_item(item, own_bar)
            end
        end
        return
    end
    if truck or truck_wait then
        return
    end
    local t = Layout.truck
    if not ask_model(t.model) then
        log_once("truck", "food truck model not in this game version")
        return
    end
    local x, y = to_world(t.x, t.y)
    truck_wait = { x = x, y = y, z = ground_at(x, y) + 0.4, h = place.h + math.rad(t.h), s = 0.0, model = t.model }
end

local function tick_truck(dt)
    local w = truck_wait
    if not w then
        return
    end
    w.s = w.s + dt
    if not w.made then
        if w.cancelled or w.s > 15 then
            truck_wait = nil
        elseif model_ready(w.model) then
            N("VISE::_CREATE_VEHICLE", "u64,v3,f32->i32", model_key(w.model), w.x, w.y, w.z, w.h)
            w.made, w.s = true, 0.0
        end
        return
    end
    local v = N("VEHICLE::GET_CLOSEST_VEHICLE", "v3,f32,u64,i32->h", w.x, w.y, w.z, 4.0, model_key(w.model), 70)
    if exists(v) then
        truck_wait = nil
        N("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", model_key(w.model))
        truck = v
        if w.cancelled then
            close_truck()
            return
        end
        N("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", v, true, 0, true)
        N("VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", v, 2)
        N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", v, true)
    elseif w.s > 6 then
        truck_wait = nil
    end
end

-- ------------------------------------------------------------------ music

local music = { id = nil, track = 0, own = nil, wait = 0.0 }

local function has_audio()
    return type(vise.audio) == "table" and type(vise.audio.play_at) == "function"
end

local function stop_music()
    if music.id then
        pcall(vise.audio.stop, music.id)
    end
    music.id = nil
end

local function start_track(file)
    local x, y = to_world(0, 0.5)
    local ok, id = pcall(vise.audio.play_at, file, x, y, floor_z + 2.4, { near = 7.0, far = Config.music_reach or 55.0, volume = clamp(opt.volume, 0, 1) })
    if ok and type(id) == "number" and id > 0 then
        music.id = id
        return true
    end
    return false
end

local function tick_music(dt)
    if not has_audio() then
        return
    end
    if not opt.music or me.dist > (Config.music_reach or 55.0) + 15.0 then
        stop_music()
        return
    end
    local cx, cy, cz = N("CAMERA::GET_GAMEPLAY_CAM_COORD", "->v3")
    local _, _, yaw = N("CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", 2)
    if type(cz) == "number" and type(yaw) == "number" then
        pcall(vise.audio.listener, cx, cy, cz, yaw)
    end
    music.wait = music.wait - dt
    if music.wait > 0 then
        return
    end
    music.wait = 0.1
    if music.id then
        local ok, on = pcall(vise.audio.playing, music.id)
        if ok and on == true then
            return
        end
        music.id = nil
    end
    if music.own ~= false then
        for _ = 1, 2 do                      -- the next track, or track 1 after the last
            music.track = music.track + 1
            if music.track <= 40 and start_track(string.format("big_w/music/track%02d.wav", music.track)) then
                music.own = true
                return
            end
            if music.track == 1 then
                music.own = false            -- no tracks of the player's own
                break
            end
            music.track = 0
        end
    end
    if not start_track("big_w/patio_loop.wav") then
        music.wait = 10.0
        log_once("loop", "music: scripts/big_w/patio_loop.wav did not play")
    end
end

local function sound(file, volume)
    if has_audio() then
        pcall(vise.audio.play_at, "big_w/" .. file, me.x, me.y, me.z + 0.6, { near = 4.0, far = 18.0, volume = volume or 0.8 })
    end
end

-- ------------------------------------------------------------------ lights (string lights + backlit marquee + food trucks)

-- { x, y, z, range, intensity, r, g, b }
local LIGHTS = {
    -- Under bar canopy & counter
    {  0.0, -1.6, 2.45, 7, 3.0, 255, 186, 112 },
    { -3.2,  0.9, 2.40, 6, 2.4, 255, 186, 112 },
    {  3.2,  0.9, 2.40, 6, 2.4, 255, 186, 112 },
    -- Dedicated glowing backlit THE BIG W rooftop marquee lights!
    { -2.1,  1.72, 3.25, 5, 4.0, 255, 228, 170 },
    {  0.0,  1.72, 3.25, 5, 4.4, 255, 228, 170 },
    {  2.1,  1.72, 3.25, 5, 4.0, 255, 228, 170 },
    -- Patio string-light warm pools across the Astroturf courtyard & lawn games
    { -7.2,  5.8, 3.2, 9, 2.3, 255, 186, 112 },
    { -2.0,  6.4, 3.2, 9, 2.3, 255, 186, 112 },
    {  3.6,  6.5, 3.2, 9, 2.3, 255, 186, 112 },
    {  8.4,  6.5, 3.2, 8, 2.2, 255, 186, 112 },
    -- Entrance pergola archway warm lantern & marquee glow ("THE WHARF / FORT LAUDERDALE")
    { -1.2, 12.1, 3.35, 7, 3.6, 255, 224, 165 },
    {  0.5, 12.1, 3.35, 7, 4.0, 255, 224, 165 },
    {  2.2, 12.1, 3.35, 7, 3.6, 255, 224, 165 },
}
local TRUCK_LIGHTS = {
    { -11.7, -2.4, 2.0, 5, 2.4, 255, 200, 125 },
    { -11.7,  1.8, 2.0, 5, 2.4, 255, 200, 125 },
    { -11.7,  5.8, 2.0, 5, 2.4, 255, 200, 125 },
    { -11.7,  9.8, 2.0, 5, 2.4, 255, 200, 125 },
}
local dark, dark_wait = false, 0.0

local function tick_lights(dt)
    dark_wait = dark_wait - dt
    if dark_wait <= 0 then
        dark_wait = 2.0
        local h = N("CLOCK::GET_CLOCK_HOURS", "->i32")
        dark = type(h) == "number" and (h >= 19 or h < 6)
    end
    if not dark or Config.night_lights == false or me.dist > 95 then
        return
    end
    for _, l in ipairs(LIGHTS) do
        local x, y = to_world(l[1], l[2])
        N("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", x, y, floor_z + l[3], l[6], l[7], l[8], l[4] + 0.0, l[5])
    end
    if opt.truck then
        for _, l in ipairs(TRUCK_LIGHTS) do
            local x, y = to_world(l[1], l[2])
            N("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", x, y, floor_z + l[3], l[6], l[7], l[8], l[4] + 0.0, l[5])
        end
    end
end

-- ------------------------------------------------------------------ tipsy

local tipsy = { level = 0.0, on = false, wait = 0.0 }

local function sober_up()
    tipsy.level = 0.0
    if tipsy.on then
        tipsy.on = false
        N("CAMERA::STOP_GAMEPLAY_CAM_SHAKING", "b->", false)
        if me.ped then
            N("AUDIO::SET_PED_IS_DRUNK", "h,b->", me.ped, false)
        end
    end
end

local function tick_tipsy(dt)
    if tipsy.level <= 0 and not tipsy.on then
        return
    end
    tipsy.level = math.max(0.0, tipsy.level - dt / (60.0 * math.max(0.1, Config.sober_minutes_per_drink or 1.5)))
    tipsy.wait = tipsy.wait - dt
    if tipsy.wait > 0 then
        return
    end
    tipsy.wait = 0.5
    if N("PED::IS_PED_DEAD_OR_DYING", "h,b->b", me.ped, true) == true then
        sober_up()
        return
    end
    local from, full = Config.tipsy_from or 2.0, Config.tipsy_full or 6.0
    if Config.tipsy == false or tipsy.level < from * 0.6 then
        if tipsy.on then
            local left = tipsy.level
            sober_up()
            tipsy.level = left
        end
        return
    end
    if not tipsy.on and tipsy.level < from then
        return
    end
    local strength = 0.35 + 1.15 * clamp((tipsy.level - from) / math.max(0.1, full - from), 0, 1)
    if not tipsy.on then
        tipsy.on = true
        N("CAMERA::SHAKE_GAMEPLAY_CAM", "u32,f32->", DRUNK_SHAKE, strength)
        N("AUDIO::SET_PED_IS_DRUNK", "h,b->", me.ped, true)
    else
        N("CAMERA::SET_GAMEPLAY_CAM_SHAKE_AMPLITUDE", "f32->", strength)
    end
end

-- ------------------------------------------------------------------ orders

local DRINK_DICT = "scripted@non_interactive_events@bartender@take_shot@customer"
local DRINK_CLIP = "action_ped_01"
local today = { orders = 0, blueys = 0 }

local function heal(amount)
    local hp = N("ENTITY::GET_ENTITY_HEALTH", "h->i32", me.ped)
    local top = N("ENTITY::GET_ENTITY_MAX_HEALTH", "h,b->i32", me.ped, false)
    if type(hp) ~= "number" or type(top) ~= "number" or hp <= 0 or hp >= top then
        return
    end
    N("ENTITY::SET_ENTITY_HEALTH", "h,i32,u64,u64,b,b->", me.ped, math.min(top, floor(hp + amount)), NO_KEY, NO_KEY, false, false)
end

local function pay(price)
    if Config.charge_money ~= true or price <= 0 then
        return true
    end
    local have = N("VISE::_ADD_CASH", "u32,i64->i64", WALLET, 0)
    if type(have) ~= "number" or have < 0 then
        return true                          -- the wallet cannot be read: on the house
    end
    if have < price then
        return false
    end
    local left = N("VISE::_ADD_CASH", "u32,i64->i64", WALLET, -price)
    return type(left) == "number" and left >= 0
end

local function drop_hand_drink()
    if hand_drink then
        if hand_drink.glass then
            delete_object(hand_drink.glass, true)
        end
        hand_drink = nil
    end
end

local function drop_glass()
    if serving and serving.glass then
        delete_object(serving.glass, true)
        serving.glass = nil
    end
end

local function stop_serving()
    if not serving then
        return
    end
    if serving.playing and me.ped then
        N("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", me.ped, key32(DRINK_DICT), key32(DRINK_CLIP), 0.25)
    end
    drop_glass()
    serving = nil
end

local function bring_glass(order)
    local item = order.item
    local name = item.prop
    if name and not (ask_model(name)) then
        name = item.fallback
        if name and not ask_model(name) then
            name = nil
        end
    end
    order.model = name
end

local function boost_focus(amount)
    if not me.ped then
        return false
    end
    local cur = N("PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER", "h,i32->f32", me.ped, 0)
    if type(cur) == "number" then
        local target = clamp(cur + amount, 0.0, 1.0)
        N("PLAYER::_SET_PLAYER_SPECIAL_ABILITY_METER", "h,i32,f32->", me.ped, 0, target)
        return true
    end
    return false
end

local function clean_thrown_glasses(all)
    for i = #thrown_glasses, 1, -1 do
        local g = thrown_glasses[i]
        if all or g.age > 5.0 or not exists(g.h) then
            delete_object(g.h, false)
            table.remove(thrown_glasses, i)
        end
    end
end

local function interact_big_ben()
    if not me.ped then
        return
    end
    if hand_drink and hand_drink.item and hand_drink.item.name == "Bluey" then
        drop_hand_drink()
        sound("drink.wav", 0.95)
        if big_ben and exists(big_ben.ped) then
            big_ben.mood_until = 4.0
            if big_ben.drink_dict and dict_ready(big_ben.drink_dict) then
                play_anim(big_ben.ped, big_ben.drink_dict, big_ben.drink_clip, PLAY_ONCE)
            end
        end
        boost_focus(0.35)
        heal(35)
        notify("Big Ben", "Big Ben happily laps up your Bluey! Focus meter boosted (+35%).", 5)
    else
        if big_ben and exists(big_ben.ped) then
            big_ben.mood_until = 3.0
            if big_ben.bark_dict and dict_ready(big_ben.bark_dict) then
                play_anim(big_ben.ped, big_ben.bark_dict, big_ben.bark_clip, PLAY_ONCE)
            end
        end
        notify("Big Ben", "Big Ben loves the pets! Bring him a Bluey from Jaden for a Focus Boost.", 5)
    end
end

local function finish_order(order)
    local item = order.item
    heal(item.heal or 0)
    if (item.alcohol or 0) > 0 then
        tipsy.level = math.min(tipsy.level + item.alcohol, (Config.tipsy_full or 6.0) + 1.0)
    elseif (item.alcohol or 0) < 0 then
        tipsy.level = math.max(0.0, tipsy.level + item.alcohol)
    end
    today.orders = today.orders + 1
    if item.name == "Bluey" then
        today.blueys = today.blueys + 1
        if today.blueys == 3 then
            notify("Jaden at The Wharf", "Three Blueys! Jaden slides you an ice water on the house.", 6)
        end
    end
end

local function throw_hand_drink()
    if not hand_drink or not hand_drink.glass or not exists(hand_drink.glass) or not me.ped then
        drop_hand_drink()
        return
    end
    local h = hand_drink.glass
    local name = hand_drink.item.name
    hand_drink = nil
    -- Detach glass & launch it along the player's camera aim with real 3D physics!
    N("ENTITY::DETACH_ENTITY", "h,b,b->", h, true, true)
    N("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, true, true, false)
    N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, false)
    N("ENTITY::SET_ENTITY_DYNAMIC", "h,b->", h, true)
    local rx, _, rz = N("CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", 2)
    local fx, fy, fz = 0.0, 1.0, 0.25
    if type(rx) == "number" and type(rz) == "number" then
        fx = -sin(rz) * cos(rx)
        fy = cos(rz) * cos(rx)
        fz = sin(rx) + 0.28
    else
        local hd = N("ENTITY::GET_ENTITY_HEADING", "h->f32", me.ped) or 0.0
        fx, fy, fz = -sin(hd), cos(hd), 0.30
    end
    local speed = 13.5
    N("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", h, fx * speed, fy * speed, fz * speed + 2.2)
    thrown_glasses[#thrown_glasses + 1] = { h = h, age = 0.0 }
    sound("drink.wav", 0.55)
    notify("The Wharf", "Tossed your " .. name .. "!", 3)
end

local function sip_hand_drink()
    if not hand_drink or serving or not me.ped or player_vehicle() then
        return
    end
    local hd = hand_drink
    if (hd.cooldown or 0) > 0 then
        return
    end
    hd.cooldown = 1.6
    hd.sips = hd.sips - 1
    sound("drink.wav", 0.9)
    if dict_ready(DRINK_DICT) then
        play_anim(me.ped, DRINK_DICT, DRINK_CLIP, PLAY_ONCE)
    end
    heal(math.max(10, floor((hd.item.heal or 30) * 0.35)))
    if (hd.item.alcohol or 0) > 0 then
        tipsy.level = math.min(tipsy.level + hd.item.alcohol * 0.45, (Config.tipsy_full or 6.0) + 1.0)
    elseif (hd.item.alcohol or 0) < 0 then
        tipsy.level = math.max(0.0, tipsy.level + hd.item.alcohol * 0.5)
    end
    if hd.sips <= 0 then
        notify("The Wharf", "Finished your " .. hd.item.name .. ".", 4)
        drop_hand_drink()
    else
        notify("The Wharf", hd.item.name .. " (" .. tostring(hd.sips) .. " sips left). [Q] Drink  •  [G] Throw", 3)
    end
end

local function take_order(index)
    local item = Config.menu[index]
    if item == nil or serving or not me.ped then
        return
    end
    if not pay(item.price or 0) then
        notify("Jaden at The Wharf", "Card declined. You need $" .. tostring(item.price) .. " for the " .. item.name .. ".", 5)
        return
    end
    if item.kind == "drink" then
        drop_hand_drink()
    end
    serving = { item = item, s = 0.0 }
    if item.kind == "drink" then
        bring_glass(serving)
        dict_ready(DRINK_DICT)
    end
end

local function tick_hand_drink(dt)
    for i = #thrown_glasses, 1, -1 do
        local g = thrown_glasses[i]
        g.age = g.age + dt
    end
    clean_thrown_glasses(false)

    -- Keep Big Ben's prompt label synchronized with whether you're holding a Bluey!
    local holding_bluey = hand_drink ~= nil and hand_drink.item ~= nil and hand_drink.item.name == "Bluey"
    if big_ben_prompt and big_ben_prompt_bluey ~= holding_bluey then
        big_ben_prompt_bluey = holding_bluey
        pcall(function()
            big_ben_prompt:set_text(holding_bluey and "Give Big Ben your Bluey (Focus Boost)" or "Pet Big Ben")
        end)
    end

    if not hand_drink then
        return
    end
    if (hand_drink.cooldown or 0) > 0 then
        hand_drink.cooldown = math.max(0.0, hand_drink.cooldown - dt)
    end
    if not me.ped or N("PED::IS_PED_DEAD_OR_DYING", "h,b->b", me.ped, true) == true or player_vehicle() then
        drop_hand_drink()
        return
    end
    if hand_drink.glass and not exists(hand_drink.glass) then
        hand_drink = nil
        return
    end
    -- Direct in-world gameplay controls (NO VISE menu needed!):
    --   [Q] / LB = Sip your drink    [G] / RB = Throw the glass    [X] = Put down
    local inp = vise.input
    if type(inp) == "table" and not (ok_ui and type(GameUI.is_menu_open) == "function" and GameUI.is_menu_open()) then
        if (type(inp.just_pressed) == "function" and inp.just_pressed("Q"))
            or (type(inp.pad_just_pressed) == "function" and inp.pad_just_pressed("LB")) then
            sip_hand_drink()
        elseif (type(inp.just_pressed) == "function" and inp.just_pressed("G"))
            or (type(inp.pad_just_pressed) == "function" and inp.pad_just_pressed("RB")) then
            throw_hand_drink()
        elseif type(inp.just_pressed) == "function" and inp.just_pressed("X") then
            notify("The Wharf", "Put down your " .. hand_drink.item.name .. ".", 3)
            drop_hand_drink()
        end
    end
end

local function tick_order(dt)
    tick_hand_drink(dt)
    local o = serving
    if not o then
        return
    end
    o.s = o.s + dt
    if not me.ped or N("PED::IS_PED_DEAD_OR_DYING", "h,b->b", me.ped, true) == true then
        stop_serving()
        return
    end
    if o.item.kind ~= "drink" then
        if not o.sounded then
            o.sounded = true
            sound("eat.wav", 0.8)
        end
        if o.s > 1.6 then
            finish_order(o)
            notify(o.item.name, (o.item.note or "") .. ". Health restored.", 4)
            serving = nil
        end
        return
    end
    if not o.started then
        local ready = o.model == nil or model_ready(o.model)
        if not ready and o.s < 4.0 then
            return
        end
        o.started, o.s = true, 0.0
        sound("drink.wav", 0.85)
        -- Hand the Bluey (or Wharf cocktail) straight into your right hand so you carry, sip ([Q]), throw ([G]), or share with Big Ben!
        if not player_vehicle() then
            if o.model and model_ready(o.model) then
                hand_glass(me.ped, o.model, me.x, me.y, me.z + 1.2, function(h)
                    if serving == o then
                        o.glass = h
                    elseif hand_drink and hand_drink.order == o then
                        hand_drink.glass = h
                    else
                        return false
                    end
                end, true)
            end
        end
        return
    end
    if o.s > 0.35 then
        today.orders = today.orders + 1
        if o.item.name == "Bluey" then
            today.blueys = today.blueys + 1
        end
        local third = o.item.name == "Bluey" and today.blueys == 3
        if not player_vehicle() and (o.glass or o.model) then
            hand_drink = { item = o.item, model = o.model, glass = o.glass, sips = 4, cooldown = 0.25, order = o }
            o.glass = nil
            if third then
                notify("Jaden at The Wharf", "Your third Bluey! Jaden says the ice water is on the house. [Q] Drink  •  [G] Throw  •  [X] Put Down", 7)
            elseif o.item.name == "Bluey" then
                notify("Jaden at The Wharf", "Jaden slides you a cold Bluey! [Q] Drink  •  [G] Throw  •  [X] Put Down  •  Give to Big Ben for Focus Boost", 7)
            else
                notify("Jaden at The Wharf", "Jaden hands you a " .. o.item.name .. ". [Q] Drink  •  [G] Throw  •  [X] Put Down", 6)
            end
        else
            finish_order(o)
            drop_glass()
        end
        serving = nil
    end
end

local wanted_order = nil
local asked = {}                 -- requests from prompts & VISE menu, handled on the next tick

local function open_menu()
    if not ok_ui or serving then
        return
    end
    local rows = {}
    for i, item in ipairs(Config.menu) do
        if i <= 12 then
            local text = item.name .. " - " .. (item.note or "")
            if Config.charge_money == true and (item.price or 0) > 0 then
                text = text .. "  $" .. item.price
            end
            rows[i] = text
        end
    end
    local ok, shown, why = pcall(GameUI.menu, rows, {
        on_select = function(index)
            wanted_order = index
        end,
    })
    if not ok or shown ~= true then
        log_once("menu", "the order menu did not open: " .. tostring(ok and why or shown))
    end
end

local function open_prompts()
    if not ok_ui or #prompts > 0 then
        return
    end
    local spots = { { 0.0, 1.0, 1.25, "Order from Jaden at The Wharf", open_menu } }
    if opt.truck then
        local tp = Layout.truck_prompt or { x = Layout.truck.x + 2.4, y = Layout.truck.y, z = 1.4 }
        spots[#spots + 1] = { tp.x, tp.y, tp.z, "Order from the Wharf Food Trucks", open_menu }
    end
    for _, s in ipairs(spots) do
        local x, y = to_world(s[1], s[2])
        local ok, handle, why = pcall(GameUI.prompt, { at = { x = x, y = y, z = floor_z + s[3] }, text = s[4], on_press = s[5] })
        if ok and handle ~= nil then
            prompts[#prompts + 1] = handle
        else
            log_once("prompt", "the order prompt could not be made: " .. tostring(ok and why or handle))
        end
    end
    -- Dedicated Big Ben prompt right beside the fluffy Komondor on the Astroturf!
    if opt.guests and Layout.dog then
        local dx, dy = to_world(Layout.dog.x, Layout.dog.y)
        local has_b = hand_drink ~= nil and hand_drink.item ~= nil and hand_drink.item.name == "Bluey"
        local label = has_b and "Give Big Ben your Bluey (Focus Boost)" or "Pet Big Ben"
        local ok, handle = pcall(GameUI.prompt, { at = { x = dx, y = dy, z = floor_z + DECK_TOP + 0.72 }, text = label, on_press = function()
            asked.big_ben = true
        end })
        if ok and handle ~= nil then
            big_ben_prompt = handle
            big_ben_prompt_bluey = has_b
            prompts[#prompts + 1] = handle
        end
    end
end

local function close_prompts()
    for _, p in ipairs(prompts) do
        pcall(function()
            p:remove()
        end)
    end
    if #prompts > 0 and ok_ui and type(GameUI.close_menu) == "function" then
        pcall(GameUI.close_menu)
    end
    prompts = {}
    big_ben_prompt = nil
    big_ben_prompt_bluey = false
end

-- ------------------------------------------------------------------ map pin (Full Pause-Map Overview + Minimap!)

local pin = { id = nil, ready = false, wait = 0.0, tries = 0 }

local function drop_pin()
    if pin.id and ok_ui then
        pcall(GameUI.map.remove_blip, pin.id)
    end
    pin.id = nil
end

local function tick_pin(dt)
    if not ok_ui or type(GameUI.map) ~= "table" or pin.tries > 60 then
        return
    end
    if not opt.open then
        drop_pin()
        return
    end
    if pin.id then
        return
    end
    pin.wait = pin.wait - dt
    if pin.wait > 0 then
        return
    end
    pin.wait = 1.0
    pin.tries = pin.tries + 1
    local _, sprite, why = pcall(GameUI.map.sprite, "the_big_w", { image = "big_w/big_w_icon.png" })
    if type(sprite) ~= "number" then
        pin.why = why
        return
    end
    -- Register a dedicated Pause-Map filter row ("The Big W") + default BLIP_STYLE_SAFEHOUSE parent
    -- so the Big W marker shows clearly across the FULL zoomed-out pause overview map & legend!
    local row = nil
    if type(GameUI.map.row) == "function" then
        local ok_r, r = pcall(GameUI.map.row, "the_big_w_row", { label = "The Big W", image = "big_w/big_w_icon.png" })
        if ok_r and type(r) == "number" then
            row = r
        end
    end
    local _, style = pcall(GameUI.map.style, "the_big_w_pin", { sprite = sprite, category = row, size = 1.35 })
    if type(style) ~= "number" then
        _, style = pcall(GameUI.map.style, "the_big_w_pin", { sprite = sprite, size = 1.35 })
    end
    if type(style) ~= "number" then
        return
    end
    local at = { x = place.x, y = place.y, z = place.z }
    local ok, id = pcall(GameUI.map.blip, at, { style = style, text = "The Big W" })
    if not ok or id == nil then
        ok, id = pcall(GameUI.map.blip, at, { style = style })
    end
    if ok and id ~= nil then
        pin.id = id
        pin.tries = 0
    end
end

-- ------------------------------------------------------------------ open and close

local function release_models()
    local keep_m = (hand_drink and hand_drink.model) or (serving and serving.model)
    for name, st in pairs(models) do
        if st ~= "missing" and name ~= keep_m then
            N("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", model_key(name))
        end
    end
    models = {}
    music.track, music.own, music.wait = 0, nil, 0.0
end

local function close_bar(immediate)
    close_prompts()
    stop_music()
    close_people()
    close_truck()
    for _, w in ipairs(waiting) do
        if not (w.carried and (serving or hand_drink)) then
            w.cancelled = true
        end
    end
    glasses = {}
    queue = {}
    local keep_s = serving and serving.glass
    local keep_h = hand_drink and hand_drink.glass
    local list = {}
    for h in pairs(owned) do
        if h ~= keep_s and h ~= keep_h then
            list[#list + 1] = h
        end
    end
    if immediate or #list <= DELETE_PER_TICK then
        for _, h in ipairs(closing) do
            delete_object(h)
        end
        closing = {}
        for _, h in ipairs(list) do
            delete_object(h)
        end
        release_models()
        set_state("away")
    else
        for _, h in ipairs(list) do
            truck_objs[h] = nil
            closing[#closing + 1] = h
        end
        set_state("closing")
    end
end

local function tick_closing()
    for _ = 1, DELETE_PER_TICK do
        local n = #closing
        if n == 0 then
            break
        end
        local h = closing[n]
        closing[n] = nil
        owned[h] = nil
        if exists(h) then
            N("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h))
        end
    end
    if #closing == 0 then
        release_models()
        set_state("away")
    end
end

local function tick_bar(dt)
    state_s = state_s + dt
    if state == "closing" then
        tick_closing()
        return
    end
    if state == "away" then
        if opt.open and me.dist < (Config.build_distance or 120.0) then
            set_state("ground")
        end
        return
    end
    if not opt.open or me.dist > math.max(Config.remove_distance or 160.0, (Config.build_distance or 120.0) + 20.0) then
        close_bar(false)
        return
    end
    if state == "ground" then
        if state_s > 0.4 then
            if measure_floor() or state_s > 12.0 then
                start_models()
                set_state("models")
            end
        end
    elseif state == "models" then
        if models_done() or state_s > 25.0 then
            start_props()
            set_state("props")
        end
    elseif state == "props" then
        lift_player(dt)
        if tick_props() or state_s > 60.0 then
            set_state("open")
            open_truck()
            open_people()
            open_prompts()
            vise.log(string.format("%sopen: %d props at (%.1f, %.1f, %.1f)", TAG, built, place.x, place.y, floor_z))
        end
    elseif state == "open" then
        if #queue > 0 then
            tick_props()
        end
        lift_player(dt)
        tick_people(dt)
        tick_music(dt)
        tick_lights(dt)
    end
end

-- ------------------------------------------------------------------ teleport

local warp = nil

local function end_warp()
    if not warp then
        return
    end
    if exists(warp.who) then
        N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", warp.who, false)
    end
    if warp.scene then
        N("STREAMING::LOAD_SCENE_STOP", "->")
    end
    N("STREAMING::CLEAR_FOCUS", "->")
    warp = nil
end

local function start_warp()
    if warp or not me.ped or N("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") == true then
        return
    end
    local car = player_vehicle()
    local x, y = to_world(car and 0.0 or 0.9, car and 19.0 or 4.2)
    warp = { who = car or me.ped, car = car ~= nil, x = x, y = y, z = place.z, h = place.h + pi, s = 0.0, ready = 0 }
    N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", warp.who, true)
    N("STREAMING::SET_FOCUS_POS_AND_VEL", "v3,v3->", x, y, warp.z, 0.0, 0.0, 0.0)
    if N("STREAMING::IS_LOAD_SCENE_ACTIVE", "->b") == true then
        N("STREAMING::LOAD_SCENE_STOP", "->")
    end
    warp.scene = N("STREAMING::LOAD_SCENE_START_SPHERE", "v3,f32,i32->b", x, y, warp.z, 60.0, 0) == true
end

local function tick_warp(dt)
    local w = warp
    if not w then
        return
    end
    w.s = w.s + dt
    if not exists(w.who) then
        end_warp()
        return
    end
    if w.landed then
        if w.s > 0.2 then
            end_warp()
        end
        return
    end
    N("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", w.x, w.y, w.z)
    local scene = not w.scene or N("STREAMING::IS_LOAD_SCENE_LOADED", "->b") == true
    if scene and N("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION", "v3->b", w.x, w.y, w.z) == true then
        w.ready = w.ready + 1
    else
        w.ready = 0
    end
    if (w.ready >= 3 and w.s > 0.3) or w.s > 8.0 then
        local z = w.z
        if ok_nav then
            local ok, gz, exact = pcall(WorldNav.resolve_ground_z, w.x, w.y, w.z + 0.6, w.z, { use_approx_fallback = false })
            if ok and exact == true and math.abs(gz - w.z) < 3.0 then
                z = gz
            end
        end
        N("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", w.who, w.x, w.y, z + (w.car and 0.9 or 1.05), false, false, false, 0.0)
        N("ENTITY::SET_ENTITY_HEADING", "h,f32->", w.who, w.h)
        if w.car then
            N("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", w.who, true, 0, true)
        else
            N("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", w.who, false)
        end
        w.landed, w.s = true, 0.0
        N("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", w.who, false)
    end
end

-- ------------------------------------------------------------------ moving the bar

local function moved()
    for _, k in ipairs(SAVE_KEYS) do
        save_value(k, place[k])
    end
    drop_pin()
    close_bar()
end

local function use_preset(key)
    local p = PRESETS[key]
    if not p then
        return
    end
    place.x, place.y, place.z, place.h = p.x, p.y, p.z, math.rad(p.heading_deg)
    moved()
    notify("The Big W", "Moved to " .. (p.name or key) .. ". Press Teleport to visit.", 5)
end

local function move_here()
    if not me.ped then
        return
    end
    local h = N("ENTITY::GET_ENTITY_HEADING", "h->f32", me.ped)
    if type(h) ~= "number" then
        return
    end
    local z = me.z - 1.0
    if ok_nav then
        local ok, gz, exact = pcall(WorldNav.resolve_ground_z, me.x, me.y, me.z + 0.3, z, { use_approx_fallback = false })
        if ok and exact == true and math.abs(gz - z) < 2.5 then
            z = gz
        end
    end
    -- You stand where guests order: the bar goes up two steps in front of you, facing you.
    place.h = h + pi
    place.x = me.x + 2.2 * sin(place.h)
    place.y = me.y - 2.2 * cos(place.h)
    place.z = z
    moved()
    notify("The Big W", "Moved here. Turn it from the VISE menu if you like.", 5)
end

local function turn(deg)
    place.h = (place.h + math.rad(deg)) % (2 * pi)
    moved()
end

-- ------------------------------------------------------------------ VISE menu

local function handle_requests()
    local a = asked
    asked = {}
    if a.warp then
        start_warp()
    end
    if a.gps then
        N("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", place.x, place.y, place.z, 0)
    end
    if a.move then
        move_here()
    end
    if a.turn then
        turn(a.turn)
    end
    if a.preset then
        use_preset(a.preset)
    end
    if a.sober then
        sober_up()
    end
    if a.sip then
        sip_hand_drink()
    end
    if a.throw_drink then
        throw_hand_drink()
    end
    if a.drop_drink then
        drop_hand_drink()
    end
    if a.big_ben then
        interact_big_ben()
    end
    if a.guests ~= nil then
        opt.guests = a.guests
        save_value("guests", a.guests)
        if a.guests and state == "open" then
            open_people()
        elseif not a.guests then
            close_people()
        end
    end
    if a.truck ~= nil then
        opt.truck = a.truck
        save_value("truck", a.truck)
        if a.truck and state == "open" then
            open_truck()
        elseif not a.truck then
            close_truck()
        end
        if state == "open" then
            close_prompts()
            open_prompts()
        end
    end
    if a.open ~= nil then
        opt.open = a.open
        save_value("open", a.open)
    end
    if a.music ~= nil then
        opt.music = a.music
        save_value("music", a.music)
    end
    if a.volume ~= nil then
        opt.volume = a.volume
        save_value("volume", a.volume)
        stop_music()
        music.track = math.max(0, music.track - 1)
    end
end

local STATUS = { away = "Closed (opens when you come near)", ground = "Setting up...", models = "Setting up...", props = "Setting up...", open = "Open", closing = "Packing up..." }

vise.ui.on_menu(function()
    vise.ui.window("The Big W", function()
        vise.ui.text("Waterfront bar, Fort Lauderdale - v" .. VERSION)
        vise.ui.text("Spot: " .. spot_label())
        vise.ui.text("Status: " .. (opt.open and STATUS[state] or "Switched off"))
        if me.dist < 1e8 then
            vise.ui.text(string.format("Distance: %.0f m", me.dist))
        end
        if hand_drink then
            vise.ui.separator()
            vise.ui.text(string.format("Holding: %s (%d sips) — [Q] Drink  [G] Throw  [X] Drop", hand_drink.item.name, hand_drink.sips))
            if vise.ui.button("Drink [Q]") then
                asked.sip = true
            end
            vise.ui.same_line()
            if vise.ui.button("Throw [G]") then
                asked.throw_drink = true
            end
            vise.ui.same_line()
            if vise.ui.button("Drop [X]") then
                asked.drop_drink = true
            end
        end
        if vise.ui.button("Teleport to The Wharf") then
            asked.warp = true
        end
        vise.ui.same_line()
        if vise.ui.button("Set GPS") then
            asked.gps = true
        end
        vise.ui.separator()
        if vise.ui.button("New River (Las Olas)") then
            asked.preset = "river"
        end
        vise.ui.same_line()
        if vise.ui.button("Fort Lauderdale Beach") then
            asked.preset = "beach"
        end
        if vise.ui.button("Move The Big W Here") then
            asked.move = true
        end
        vise.ui.same_line()
        if vise.ui.button("Rotate left") then
            asked.turn = 15
        end
        vise.ui.same_line()
        if vise.ui.button("Rotate right") then
            asked.turn = -15
        end
        vise.ui.separator()
        for _, c in ipairs({ { "Open for business", "open" }, { "Bartender and guests", "guests" }, { "Food trucks", "truck" }, { "Patio music", "music" } }) do
            local v, changed = vise.ui.checkbox(c[1], opt[c[2]])
            if changed then
                asked[c[2]] = v
            end
        end
        local v, changed = vise.ui.slider_float("Music volume", opt.volume, 0.0, 1.0)
        if changed then
            asked.volume = v
        end
        if tipsy.level > 0.05 then
            vise.ui.separator()
            vise.ui.text(string.format("Drinks in you: %.1f", tipsy.level))
            if vise.ui.button("Sober up now") then
                asked.sober = true
            end
        end
    end)
end)

-- ------------------------------------------------------------------ main loop

local natives_ok = nil

vise.on_tick(function(dt)
    if natives_ok == nil then
        local ok, yes = pcall(vise.native.available)
        if not ok or yes ~= true then
            return
        end
        local okr, r = pcall(vise.native.resolve, "VISE::_CREATE_OBJECT")
        natives_ok = okr and r ~= nil
        if not natives_ok then
            vise.log(TAG .. "this VISE version cannot create objects; VISE 0.9.5 or newer is needed")
        end
    end
    if not natives_ok then
        return
    end
    dt = clamp(type(dt) == "number" and dt or 0.016, 0.0, 0.25)
    if not read_player() then
        return
    end
    handle_requests()
    if wanted_order then
        local index = wanted_order
        wanted_order = nil
        take_order(index)
    end
    tick_pin(dt)
    tick_warp(dt)
    tick_waiting()
    tick_glasses()
    tick_bar(dt)
    tick_truck(dt)
    tick_order(dt)
    tick_tipsy(dt)
    if ok_ui then
        pcall(GameUI.update)
    end
end)

vise.on_unload(function()
    end_warp()
    stop_serving()
    drop_hand_drink()
    clean_thrown_glasses(true)
    close_bar(true)
    for _, w in ipairs(waiting) do   -- objects the game has made but the script had not found yet
        local h = find_object(w)
        if h then
            owned[h] = true
            delete_object(h)
        end
    end
    sober_up()
    drop_pin()
    if ok_ui and type(GameUI.map) == "table" then
        pcall(GameUI.map.remove_style, "the_big_w_pin")
        pcall(GameUI.map.remove_sprite, "the_big_w")
        if type(GameUI.map.remove_row) == "function" then
            pcall(GameUI.map.remove_row, "the_big_w_row")
        end
    end
end)

vise.log(string.format("%sv%s ready: The Big W at %s (%.1f, %.1f)", TAG, VERSION, spot_label(), place.x, place.y))
