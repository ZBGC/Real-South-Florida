--!strict
-- Real South Florida v1.3.0
-- Crash-free full-length South Florida / Miami place, park, landmark, street & highway names
-- PLUS custom real-world map/radar blip icons (E11EVEN, Club Space, MIA, Kaseya Center,
-- Hard Rock Stadium, Jackson Memorial Hospital, Speedway, Naples PD & Miami Firearms) via VISE 0.9.5+.
-- License: MIT

local VERSION = "1.3.0"
local TAG = "[RealSouthFlorida] "

local ok_cfg, Config = pcall(require, "real_south_florida_places")
if not ok_cfg or type(Config) ~= "table" then
    vise.log(TAG .. "ERROR: could not load scripts/lib/real_south_florida_places.luau: " .. tostring(Config))
    return
end

local applied_hashes: { number } = {}
local bound_blips: { string } = {}
local text_done = false
local blips_done = false
local blip_retry_wait = 0
local blip_attempts = 0
local MAX_BLIP_ATTEMPTS = 30

local function apply_text()
    if text_done then return end
    local g = (vise :: any).gameui
    if type(g) ~= "table" or type(g.text_override) ~= "function" then
        vise.log(TAG .. "ERROR: vise.gameui.text_override not available (requires VISE 0.9.5+)")
        text_done = true
        return
    end

    local enabled = (Config :: any).enabled or {}
    local categories = (Config :: any).categories or {}
    local seen: { [number]: boolean } = {}
    local applied_count = 0
    local failed_count = 0

    for cat_name, entries in pairs(categories) do
        if enabled[cat_name] ~= false and type(entries) == "table" then
            for _, item in ipairs(entries) do
                local new_name = item.name
                local hashes = item.hashes
                if type(new_name) == "string" and #new_name > 0 and #new_name <= 255 and type(hashes) == "table" then
                    for _, h in ipairs(hashes) do
                        if type(h) == "number" and h ~= 0 and not seen[h] then
                            seen[h] = true
                            local ok, res, err = pcall(g.text_override, h, new_name)
                            if ok and res == true then
                                applied_count += 1
                                table.insert(applied_hashes, h)
                            else
                                failed_count += 1
                                if failed_count <= 5 then
                                    vise.log(string.format("%sWARN: failed 0x%08X (%s -> %s): %s",
                                        TAG, h, tostring(item.orig), new_name, tostring(err or res)))
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    text_done = true
    vise.log(string.format("%sv%s loaded: %d text label(s) overridden (%d failed)",
        TAG, VERSION, applied_count, failed_count))
end

local function apply_blips()
    if blips_done then return end
    if (Config :: any).custom_blips == false then
        blips_done = true
        return
    end
    local blips = (Config :: any).blips
    if type(blips) ~= "table" or #blips == 0 then
        blips_done = true
        return
    end
    local g = (vise :: any).gameui
    if type(g) ~= "table" or type(g.picture_load) ~= "function" or type(g.picture_bind) ~= "function" then
        blips_done = true
        return
    end
    if type(g.available) == "function" then
        local ok_av, is_av = pcall(g.available)
        if not (ok_av and is_av) then return end
    end

    blip_attempts += 1
    local bound = 0
    local failed = 0
    local transient = false

    for _, item in ipairs(blips) do
        if item.enabled ~= false and type(item.asset_key) == "string" and type(item.file) == "string" and type(item.name) == "string" then
            local ok_l, pic_key, why_l = pcall(g.picture_load, item.file, item.name)
            if ok_l and (type(pic_key) == "string" or type(pic_key) == "number") then
                local ok_b, res_b, why_b = pcall(g.picture_bind, item.asset_key, pic_key)
                if ok_b and res_b == true then
                    bound += 1
                    table.insert(bound_blips, item.asset_key)
                else
                    local reason = tostring(ok_b and why_b or res_b)
                    if reason == "unavailable" then transient = true
                    else
                        failed += 1
                        vise.log(string.format("%sWARN: blip bind failed %s: %s", TAG, item.name, reason))
                    end
                end
            else
                local reason = tostring(ok_l and why_l or pic_key)
                if reason == "unavailable" then transient = true
                else
                    failed += 1
                    vise.log(string.format("%sWARN: blip load failed %s: %s", TAG, item.file, reason))
                end
            end
        end
    end

    if transient and bound == 0 and blip_attempts < MAX_BLIP_ATTEMPTS then
        blip_retry_wait = 60
        return
    end

    blips_done = true
    vise.log(string.format("%sv%s custom map blips bound: %d icon(s) overridden (%d failed)",
        TAG, VERSION, bound, failed))
end

vise.on_tick(function(_dt: number)
    if not text_done then
        apply_text()
    end
    if not blips_done then
        if blip_retry_wait > 0 then
            blip_retry_wait -= 1
        else
            apply_blips()
        end
    end
end)

vise.on_unload(function()
    local g = (vise :: any).gameui
    if type(g) == "table" then
        if type(g.picture_bind) == "function" then
            for _, asset_key in ipairs(bound_blips) do
                pcall(g.picture_bind, asset_key)
            end
        end
        if type(g.text_clear) == "function" then
            for _, h in ipairs(applied_hashes) do
                pcall(g.text_clear, h)
            end
        end
    end
    vise.log(string.format("%sunloaded: cleared %d label(s) and %d custom blip(s)",
        TAG, #applied_hashes, #bound_blips))
end)
