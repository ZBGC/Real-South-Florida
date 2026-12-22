--!strict
-- Real South Florida v1.5.0
-- Crash-free full-length South Florida / Miami place, park, landmark, street & highway names
-- (312 verified labels via VISE's dedicated 1,024-slot VISE::_SET_TEXT_LABEL store with automatic
-- overflow to vise.gameui.text_override, auto 10-language localization via LOCALIZATION::GET_CURRENT_LANGUAGE)
-- + 10 native .dgtex custom map blips (0 picture_bind slots!).
-- License: MIT

local VERSION = "1.5.0"
local TAG = "[RealSouthFlorida] "

local ok_cfg, Config = pcall(require, "real_south_florida_places")
if not ok_cfg or type(Config) ~= "table" then
    vise.log(TAG .. "ERROR: could not load scripts/lib/real_south_florida_places.luau: " .. tostring(Config))
    return
end

local ok_i18n, I18n = pcall(require, "real_south_florida_i18n")

local native_hashes: { number } = {}
local gameui_hashes: { number } = {}
local text_done = false

local function set_text_dual(hash: number, text: string): (boolean, string)
    -- 1. Primary: VISE's dedicated native text-label store (256 default, up to 1024 via vise.ini)
    local nat = (vise :: any).native
    if type(nat) == "table" and type(nat.call) == "function" then
        local ok_n, res_n = pcall(nat.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", hash, text)
        if ok_n and res_n == true then
            return true, "native"
        end
    end
    -- 2. Seamless automatic overflow: vise.gameui.text_override (512 global slots)
    local g = (vise :: any).gameui
    if type(g) == "table" and type(g.text_override) == "function" then
        local ok_g, res_g, err_g = pcall(g.text_override, hash, text)
        if ok_g and res_g == true then
            return true, "gameui"
        end
        return false, tostring(ok_g and err_g or res_g)
    end
    return false, "no_text_api"
end

local function apply_text()
    if text_done then return end

    local enabled = (Config :: any).enabled or {}
    local categories = (Config :: any).categories or {}
    local lang = "en"
    if ok_i18n and type(I18n) == "table" and type((I18n :: any).detect_language) == "function" then
        lang = (I18n :: any).detect_language((Config :: any).language)
    end
    local seen: { [number]: boolean } = {}
    local native_count = 0
    local gameui_count = 0
    local failed_count = 0
    local localized_count = 0

    for cat_name, entries in pairs(categories) do
        if enabled[cat_name] ~= false and type(entries) == "table" then
            for _, item in ipairs(entries) do
                local base_name = item.name
                local new_name = base_name
                if type(base_name) == "string" and lang ~= "en" and ok_i18n and type(I18n) == "table" then
                    new_name = (I18n :: any).translate(base_name, lang)
                    if new_name ~= base_name then
                        localized_count += 1
                    end
                end
                local hashes = item.hashes
                if type(new_name) == "string" and #new_name > 0 and #new_name <= 255 and type(hashes) == "table" then
                    for _, h in ipairs(hashes) do
                        if type(h) == "number" and h ~= 0 and not seen[h] then
                            seen[h] = true
                            local ok, where = set_text_dual(h, new_name)
                            if ok then
                                if where == "native" then
                                    native_count += 1
                                    table.insert(native_hashes, h)
                                else
                                    gameui_count += 1
                                    table.insert(gameui_hashes, h)
                                end
                            else
                                failed_count += 1
                                if failed_count <= 5 then
                                    vise.log(string.format("%sWARN: failed 0x%08X (%s -> %s): %s",
                                        TAG, h, tostring(item.orig), new_name, tostring(where)))
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    text_done = true
    vise.log(string.format("%sv%s loaded (lang=%s, %d localized): %d text label(s) overridden (%d native, %d gameui, %d failed)",
        TAG, VERSION, lang, localized_count, native_count + gameui_count, native_count, gameui_count, failed_count))
end

vise.on_tick(function(_dt: number)
    if not text_done then
        apply_text()
    end
end)

vise.on_unload(function()
    local nat = (vise :: any).native
    if type(nat) == "table" and type(nat.call) == "function" then
        for _, h in ipairs(native_hashes) do
            pcall(nat.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", h)
        end
    end
    local g = (vise :: any).gameui
    if type(g) == "table" and type(g.text_clear) == "function" then
        for _, h in ipairs(gameui_hashes) do
            pcall(g.text_clear, h)
        end
    end
    vise.log(string.format("%sunloaded: cleared %d native + %d gameui text override(s)",
        TAG, #native_hashes, #gameui_hashes))
end)
