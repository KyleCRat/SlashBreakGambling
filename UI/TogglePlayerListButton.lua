local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local function GetButtonText()
    local playerList = UI.frame and UI.frame.playerList

    if playerList and playerList:IsShown() then return "Hide Player List" end

    return "Show Player List"
end

local function OnClick(button)
    local playerList = UI.frame and UI.frame.playerList

    if not playerList then return end

    local showing = not playerList:IsShown()
    playerList:SetShown(showing)

    if showing then
        local statsFrame = UI.frame.statsFrame

        if statsFrame and statsFrame:IsShown() then
            statsFrame:Hide()

            if UI.frame.statsButton then
                UI.frame.statsButton:SetText("Show Stats")
            end
        end
    end

    button:SetText(GetButtonText())
end

local function UpdateTogglePlayerListButton(button, state)
    if state == STATES.IDLE then
        button:Show()
    else
        button:Hide()
    end

    button:SetText(GetButtonText())
end

UI.ClickTogglePlayerList = OnClick
UI.UpdateTogglePlayerListButton = UpdateTogglePlayerListButton
