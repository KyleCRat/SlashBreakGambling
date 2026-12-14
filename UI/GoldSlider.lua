local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local MAX_GOLD = 9999999

local function FormatGold(amount)
    return BreakUpLargeNumbers(math.floor(amount))
        .. " |TInterface\\MoneyFrame\\UI-GoldIcon:0|t"
end

local function ParseGold(text)
    -- Only strip separators if they match the client's number formatting.
    local amount = text:match("^(.-) |T") or text
    local grouped = tonumber((amount:gsub("%D", "")))
    if
        grouped
        and grouped <= MAX_GOLD
        and BreakUpLargeNumbers(grouped) == amount
    then
        return grouped
    end

    return tonumber(amount)
end

function UI.CreateGoldSlider(flow)
    return UI.CreateSessionInput(flow, "slider", "goldAmount", {
        label = "Gold Amount",
        trackPlacement = "below",
        maxLetters = 0,
        minValue = 1000,
        maxValue = 1000000,
        clampMin = 1,
        clampMax = MAX_GOLD,
        step = 1000,
        inputFormatter = FormatGold,
        inputParser = ParseGold,
    })
end

function UI.UpdateGoldSlider(slider, state)
    local enabled = state == addon.SESSION_STATES.IDLE
    if not enabled then slider:CommitAndClearFocus() end
    slider:SetControlEnabled(enabled)
end
