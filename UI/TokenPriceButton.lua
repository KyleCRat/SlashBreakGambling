local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function OnClick()
    local priceCopper = C_WowTokenPublic.GetCurrentMarketPrice()

    if not priceCopper then
        C_WowTokenPublic.UpdateMarketPrice()
        addon:Print("Fetching token price, please try again in a moment.")

        return
    end

    local priceGold = math.floor(priceCopper / 10000)
    local goldSlider = UI.frame and UI.frame.goldSlider

    if goldSlider then goldSlider:SetSessionValue(priceGold) end
end

local function UpdateTokenPriceButton(button, state)
    button.row:SetShown(state == STATES.IDLE)
end

UI.ClickTokenPrice = OnClick
UI.UpdateTokenPriceButton = UpdateTokenPriceButton
