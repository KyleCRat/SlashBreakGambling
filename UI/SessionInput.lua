local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

function UI.CreateSessionInput(flow, controlType, key, options)
    local function Save(value)
        if addon.db:Get("session", key) ~= value then
            addon.db:Set("session", key, value)
        end
    end

    local parse = options.inputParser
    options.inputParser = function(text)
        local value = parse(text)
        return value and math.floor(value)
    end
    options.value = math.floor(addon.db:Get("session", key))
    options.snapToStep = false
    options.inputHeight = 34
    options.onChanged = Save
    local input = flow:AddControl(controlType, options)
    Save(input:GetValue())

    function input:SetSessionValue(value)
        self:CommitAndClearFocus()
        self:SetValue(value)
        Save(self:GetValue())
    end

    return input
end
