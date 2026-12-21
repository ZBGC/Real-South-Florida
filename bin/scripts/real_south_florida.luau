--!strict
-- Real South Florida v1.0.0
-- Crash-free full-length South Florida / Miami place & venue names for GTA VI (1.0.2.1) via VISE 0.9.5+.
-- License: MIT

local VERSION = "1.0.2"
local TAG = "[RealSouthFlorida] "

local ok_cfg, Config = pcall(require, "real_south_florida_places")
if not ok_cfg or type(Config) ~= "table" then
    vise.log(TAG .. "ERROR: could not load scripts/lib/real_south_florida_places.luau: " .. tostring(Config))
    return
end

local applied_hashes: { number } = {}
local applied_count = 0
local failed_count = 0
local initialized = false

local function apply_all()
    if initialized then return end
    local g = (vise :: any).gameui
    if type(g) ~= "table" or type(g.text_override) ~= "function" then
        vise.log(TAG .. "ERROR: vise.gameui.text_override not available (requires VISE 0.9.5+)")
        initialized = true
        return
    end

    local enabled = (Config :: any).enabled or {}
    local categories = (Config :: any).categories or {}
    local seen: { [number]: boolean } = {}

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

    initialized = true
    vise.log(string.format("%sv%s loaded: %d text label(s) overridden (%d failed)",
        TAG, VERSION, applied_count, failed_count))
end

-- Run on first script tick so VISE's text hook and script thread are guaranteed ready.
vise.on_tick(function(_dt: number)
    if not initialized then
        apply_all()
    end
end)

vise.on_unload(function()
    local g = (vise :: any).gameui
    if type(g) == "table" and type(g.text_clear) == "function" then
        for _, h in ipairs(applied_hashes) do
            pcall(g.text_clear, h)
        end
    end
    vise.log(string.format("%sunloaded: cleared %d text override(s)", TAG, #applied_hashes))
end)
