local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local GUILD_CUT_VALUES = { 0, 5, 10, 25, 50, 75 }

local function FindNextPreset(current)
    for _, value in ipairs(GUILD_CUT_VALUES) do
        if value > current then return value end
    end

    return GUILD_CUT_VALUES[1]
end

function UI.CreateGuildCutButton(flow)
    local columns = flow:BeginColumns()
    local button = columns.left:AddControl("button", { text = "Guild Cut" })
    local input =
        UI.CreateSessionInput(columns.right, "numberInput", "guildCut", {
            clampMin = 0,
            clampMax = 100,
            step = 1,
            suffix = "%",
            inputParser = function(text)
                return tonumber((text:gsub("%%$", "")))
            end,
        })
    columns:Finish()

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetOnClick(function(_, mouseButton)
        local current = input:CommitAndClearFocus()
        local value = mouseButton == "RightButton" and 0
            or FindNextPreset(current)
        input:SetSessionValue(value)
    end)
    button.input = input
    return button
end

function UI.UpdateGuildCutButton(button, state)
    local enabled = state == addon.SESSION_STATES.IDLE
    if not enabled and button:IsEnabled() then
        button.input:CommitAndClearFocus()
    end
    button:SetControlEnabled(enabled)
    button.input:SetControlEnabled(enabled)
end
