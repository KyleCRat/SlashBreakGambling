local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local STATES = addon.SESSION_STATES

local MIN_GOLD = 1
local MAX_GOLD = 1000000
local SLIDER_MIN = 1000
local SLIDER_MAX = 1000000

local function FormatGoldText(amount)
    amount = math.floor(amount)

    return BreakUpLargeNumbers(amount)
        .. " |TInterface\\MoneyFrame\\UI-GoldIcon:0|t"
end

local function UpdateGoldSlider(container, state)
    local enabled = state == STATES.IDLE
    container.slider:SetEnabled(enabled)
    container.editBox:SetEnabled(enabled)
    container.editBox:EnableMouse(enabled)
    local shade = enabled and 1 or 0.5
    container.editBox:SetTextColor(shade, shade, shade, 1)
end

local function CreateGoldSlider(window, container)
    local label = container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("TOP", container, "TOP", 0, 0)
    label:SetText("Gold Amount")
    label:SetTextColor(1, 0.82, 0, 1)

    local slider = CreateFrame(
        "Slider",
        "SlashBreakGamblingGoldSlider",
        container,
        "UISliderTemplate"
    )
    slider:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 0)
    slider:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0, 0)
    slider:SetHeight(16)
    slider:SetMinMaxValues(SLIDER_MIN, SLIDER_MAX)
    slider:SetValueStep(1000)
    slider:SetObeyStepOnDrag(true)

    local editBox = UI.Skins:CreateEditBox(container, {
        height = 28,
        geometryRoot = window,
    })
    editBox:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 20)
    editBox:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0, 20)
    editBox:SetJustifyH("CENTER")

    local currentAmount = addon.db:Get("session", "goldAmount")
    slider:SetValue(currentAmount)
    editBox:SetText(FormatGoldText(currentAmount))

    local sliderUpdating = false

    slider:SetScript("OnValueChanged", function(_, value)
        if sliderUpdating then return end

        value = math.floor(value)
        editBox:SetText(FormatGoldText(value))
        addon.db:Set("session", "goldAmount", value)
    end)

    editBox:SetScript("OnEditFocusGained", function(self)
        local value = addon.db:Get("session", "goldAmount")
        self:SetText(tostring(value))
        self:HighlightText()
    end)

    local committing = false

    local function CommitEditBox(self)
        if committing then return end

        committing = true

        local value = tonumber(self:GetText()) or MIN_GOLD
        value = math.max(MIN_GOLD, math.min(MAX_GOLD, math.floor(value)))

        addon.db:Set("session", "goldAmount", value)
        self:SetText(FormatGoldText(value))
        self:ClearFocus()

        sliderUpdating = true
        local sliderValue = math.max(SLIDER_MIN, math.min(SLIDER_MAX, value))
        slider:SetValue(sliderValue)
        sliderUpdating = false

        committing = false
    end

    editBox:SetScript("OnEnterPressed", CommitEditBox)
    editBox:SetScript("OnEditFocusLost", CommitEditBox)

    function container:SetGoldAmount(value)
        editBox:ClearFocus()
        value = math.max(MIN_GOLD, math.min(MAX_GOLD, math.floor(value)))

        addon.db:Set("session", "goldAmount", value)
        editBox:SetText(FormatGoldText(value))

        sliderUpdating = true
        local sliderValue = math.max(SLIDER_MIN, math.min(SLIDER_MAX, value))
        slider:SetValue(sliderValue)
        sliderUpdating = false
    end

    container.slider = slider
    container.editBox = editBox

    return container
end

UI.CreateGoldSlider = CreateGoldSlider
UI.UpdateGoldSlider = UpdateGoldSlider
