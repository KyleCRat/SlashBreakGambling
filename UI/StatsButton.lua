local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function GetButtonText()
    local statsFrame = UI.frame and UI.frame.statsFrame

    if statsFrame and statsFrame:IsShown() then return "Hide Stats" end

    return "Show Stats"
end

local function OnClick(button)
    local statsFrame = UI.frame and UI.frame.statsFrame
    local playerList = UI.frame and UI.frame.playerList

    if not statsFrame then return end

    if statsFrame:IsShown() then
        statsFrame:Hide()
    else
        if playerList and playerList:IsShown() then
            playerList:Hide()

            if UI.frame.togglePlayerListButton then
                UI.frame.togglePlayerListButton:SetButtonText(
                    "Show Player List"
                )
            end
        end

        statsFrame:Show()
        UI.RefreshStatsFrame(statsFrame)
    end

    button:SetButtonText(GetButtonText())
end

local function UpdateStatsButton(button, state)
    button.row:SetShown(state == STATES.IDLE)
    button:SetButtonText(GetButtonText())
end

UI.ClickToggleStats = OnClick
UI.UpdateStatsButton = UpdateStatsButton
