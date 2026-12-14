local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local STATE_CONFIG = {
    [STATES.IDLE] = { text = "Start Game", handler = "StartSession" },
    [STATES.OPEN] = { text = "Last Call", handler = "LastCall" },
    [STATES.LAST_CALL] = { text = "Close Entries", handler = "CloseEntries" },
    [STATES.CLOSED] = { text = "End Game", handler = "CancelSession" },
}

local function UpdateGameButton(button, state)
    local config = STATE_CONFIG[state] or STATE_CONFIG[STATES.IDLE]
    local players = addon.session and addon.session.players or {}
    local hasEnoughPlayers = #players >= addon.MIN_SESSION_PLAYERS
    local isLeader = addon:IsSessionLeader()

    if
        not hasEnoughPlayers
        and (state == STATES.OPEN or state == STATES.LAST_CALL)
    then
        button:SetButtonText("End Game")
        button.handler = "CancelSession"
        button:SetControlEnabled(isLeader)

        return
    end

    button:SetButtonText(config.text)
    button.handler = config.handler

    button:SetControlEnabled(state == STATES.IDLE or isLeader)
end

StaticPopupDialogs["SBG_CONFIRM_END_GAME"] = {
    text = "Are you sure you want to end this unfinished game? The game will not be scored.",
    button1 = "Yes",
    button2 = "No",
    OnAccept = function(_, session)
        if addon.session == session then addon:CancelSession() end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

local function OnClick(button)
    if not button.handler then return end

    if
        button.handler == "CancelSession"
        and addon.session
        and #addon.session.players > 0
    then
        StaticPopup_Show("SBG_CONFIRM_END_GAME", nil, nil, addon.session)

        return
    end

    if button.handler == "StartSession" then
        UI.frame.goldSlider:CommitAndClearFocus()
        UI.frame.guildCutButton.input:CommitAndClearFocus()
    end
    addon[button.handler](addon)
end

UI.ClickGame = OnClick
UI.UpdateGameButton = UpdateGameButton
