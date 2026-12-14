local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function IsLocalPlayerInSession()
    if not addon.session then return false end

    local name = addon:GetFullPlayerName()

    for _, player in ipairs(addon.session.players) do
        if player.name == name then return true end
    end

    return false
end

local function GetChannel()
    if IsInRaid() then return "RAID" end

    if IsInGroup() then return "PARTY" end

    return nil
end

local function OnClick()
    local channel = GetChannel()

    if not channel then return end

    if IsLocalPlayerInSession() then
        C_ChatInfo.SendChatMessage("-1", channel)
    else
        C_ChatInfo.SendChatMessage("1", channel)
    end
end

local function UpdateJoinLeaveButton(button, state)
    local joining = state == STATES.OPEN or state == STATES.LAST_CALL
    button.row:SetShown(joining)
    if not joining then return end

    if IsLocalPlayerInSession() then
        button:SetButtonText("Leave Game")
    else
        button:SetButtonText("Join Game")
    end
end

UI.ClickJoinLeave = OnClick
UI.UpdateJoinLeaveButton = UpdateJoinLeaveButton
