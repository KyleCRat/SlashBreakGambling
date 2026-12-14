local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function OnClick()
    addon:RequestRolls()
end

local function UpdateRequestRollsButton(button, state)
    if
        state == STATES.CLOSED
        and addon:IsSessionLeader()
        and addon:HasUnrolledPlayers()
    then
        button:Show()
    else
        button:Hide()
    end
end

UI.ClickRequestRolls = OnClick
UI.UpdateRequestRollsButton = UpdateRequestRollsButton
