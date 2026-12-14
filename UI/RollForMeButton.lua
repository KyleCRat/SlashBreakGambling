local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function OnClick()
    addon:RollForMe()
end

local function UpdateRollForMeButton(button, state)
    if state == STATES.CLOSED and addon:CanRollForMe() then
        button:Show()
    else
        button:Hide()
    end
end

UI.ClickRollForMe = OnClick
UI.UpdateRollForMeButton = UpdateRollForMeButton
