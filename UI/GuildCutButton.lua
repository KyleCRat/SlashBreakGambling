local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local GUILD_CUT_VALUES = { 0, 5, 10, 25, 50, 75 }

local function FormatPercent(value)
    return value .. "%"
end

local function FindNextPreset(current)
    for _, value in ipairs(GUILD_CUT_VALUES) do
        if value > current then return value end
    end

    return GUILD_CUT_VALUES[1]
end

local function SetGuildCut(container, value)
    value = math.max(0, math.min(100, math.floor(value)))
    addon.db:Set("session", "guildCut", value)
    container.editBox:SetText(FormatPercent(value))
end

local function UpdateGuildCutButton(container, state)
    if state == STATES.IDLE then
        container:Show()
    else
        container:Hide()
    end
end

local function CreateGuildCutButton(window, container)
    local function OnClick(_, mouseButton)
        container.editBox:ClearFocus()
        if mouseButton == "RightButton" then
            SetGuildCut(container, 0)

            return
        end

        local current = addon.db:Get("session", "guildCut")
        local nextValue = FindNextPreset(current)
        SetGuildCut(container, nextValue)
    end

    local button = UI.CreateButton(
        window,
        container,
        "GuildCutButton",
        "Guild Cut",
        OnClick
    )
    button:SetPoint("TOPLEFT", container, "TOPLEFT")
    button:SetPoint("BOTTOMRIGHT", container, "BOTTOM", -3, 0)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local editBox = UI.Skins:CreateEditBox(container, {
        height = 28,
        geometryRoot = window,
    })
    editBox:SetPoint("TOPLEFT", container, "TOP", 3, 0)
    editBox:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT")
    editBox:SetJustifyH("CENTER")

    local currentValue = addon.db:Get("session", "guildCut")
    editBox:SetText(FormatPercent(currentValue))

    editBox:SetScript("OnEditFocusGained", function(self)
        local value = addon.db:Get("session", "guildCut")
        self:SetText(tostring(value))
        self:HighlightText()
    end)

    local committing = false

    local function CommitEditBox(self)
        if committing then return end

        committing = true

        local value = tonumber(self:GetText()) or 0
        SetGuildCut(container, value)
        self:ClearFocus()

        committing = false
    end

    editBox:SetScript("OnEnterPressed", CommitEditBox)
    editBox:SetScript("OnEditFocusLost", CommitEditBox)

    container.button = button
    container.editBox = editBox

    return container
end

UI.CreateGuildCutButton = CreateGuildCutButton
UI.UpdateGuildCutButton = UpdateGuildCutButton
