local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local LDB = LibStub("LibDataBroker-1.1")
local LDBIcon = LibStub("LibDBIcon-1.0")

local ICON_PATH = "Interface\\AddOns\\SlashBreakGambling\\SBG_Icon.tga"

local dataObject = LDB:NewDataObject("SlashBreakGambling", {
    type = "launcher",
    icon = ICON_PATH,
    OnClick = function(_, button)
        local ui = addon:GetModule("UI")
        if button == "LeftButton" then
            local frame = ui.frame
            local shown = not frame:IsShown()

            frame:SetShown(shown)
            addon.db:Set("frame", "shown", shown)
        elseif button == "RightButton" then
            ui.SetSkin(ui.GetSkin() == "modern" and "flat" or "modern")
        end
    end,
    OnTooltipShow = function(tooltip)
        tooltip:AddLine("/break Gambling")
        tooltip:AddLine(
            "|cffffffffLeft-click|r to toggle window",
            0.8,
            0.8,
            0.8
        )
        tooltip:AddLine(
            "|cffffffffRight-click|r to switch Modern / Flat",
            0.8,
            0.8,
            0.8
        )
    end,
})

function addon:RegisterMinimapButton(settings)
    LDBIcon:Register("SlashBreakGambling", dataObject, settings)
end
