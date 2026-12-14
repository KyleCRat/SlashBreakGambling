local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local function GetChoices()
    local choices = {}
    for i, entry in ipairs(addon.GameModules) do
        choices[i] = {
            value = entry.key,
            label = entry.label,
            tooltip = entry.config.description,
        }
    end
    return choices
end

local function CloseMenu(control)
    if control.dropdown:IsMenuOpen() then control.dropdown:CloseMenu() end
end

function UI.CreateModuleSelector(flow)
    local control = flow:AddControl("dropdown", {
        value = addon.db:Get("session", "selectedModule"),
        getChoices = GetChoices,
        leftInset = 0,
        rightInset = 0,
        onChanged = function(key)
            if addon:GetSessionState() ~= addon.SESSION_STATES.IDLE then
                return
            end
            addon.db:Set("session", "selectedModule", key)
            addon:SendMessage("SBG_MODULE_CHANGED", key)
        end,
    })
    control:HookScript("OnHide", CloseMenu)
    return control
end

function UI.UpdateModuleSelector(control, state)
    local enabled = state == addon.SESSION_STATES.IDLE
    if not enabled then CloseMenu(control) end
    control:SetControlEnabled(enabled)
end

function UI.UpdateModuleSelectorLabel(control)
    local key = addon.db:Get("session", "selectedModule")
    if control:GetValue() ~= key then control:SetValue(key) end
end
