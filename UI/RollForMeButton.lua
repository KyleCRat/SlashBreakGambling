local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function OnClick()
    addon:RollForMe()
end

local function UpdateRollForMeButton(button, state)
    button.row:SetShown(state == STATES.CLOSED and addon:CanRollForMe())
end

UI.ClickRollForMe = OnClick
UI.UpdateRollForMeButton = UpdateRollForMeButton
