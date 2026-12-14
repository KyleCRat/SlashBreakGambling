local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

UI.Skins = LibStub("LibYvSkins-1.0"):CreateContext("SlashBreakGambling", {
    tokens = { accent = { r = 1, g = 0.82, b = 0 } },
})

local INSET_GAP_X = 4
local INSET_GAP_Y = 6
local CONTENT_PADDING = 6
local MODERN_TITLE = 21
-- LibYvSkins 2.0.0 needs explicit offsets for the portraitless Modern frame.
local MODERN_PADDING = {
    left = 7 + INSET_GAP_X,
    right = 2 + INSET_GAP_X,
    top = 0,
    bottom = 2 + INSET_GAP_Y,
}

-- Modern has the smaller overhead. GetWindowBodyReserve adds Flat's excess.
local MIN_BODY_OVERHEAD = MODERN_TITLE
    + INSET_GAP_Y
    + MODERN_PADDING.bottom
    + 2 * CONTENT_PADDING

local function WindowLayout(movable, titleHeight, gap, padding)
    return {
        padding = padding,
        header = { height = titleHeight, gap = gap },
        titleBar = { height = titleHeight },
        closeButton = movable and "titleBar" or false,
        body = { padding = CONTENT_PADDING },
    }
end

function UI.GetSkin()
    return addon.db:Get("frame", "skin") == "flat" and "flat" or "modern"
end

function UI.SetSkin(skin)
    addon.db:Set("frame", "skin", skin)
    UI.Skins:RequestSkin(skin)
end

function UI.SetBodyHeight(window, height)
    local reserve = UI.Skins:GetWindowBodyReserve(window)
    window:SetHeight(MIN_BODY_OVERHEAD + reserve + height)
end

-- Convert a restored or freshly dragged anchor without moving the title.
-- The first layout must have measured the window before this conversion.
function UI.AnchorTitleBar(window)
    local point, _, relativePoint, x, y = window:GetPoint(1)
    if point:match("^TOP") then return end

    local side = point:match("LEFT$") or point:match("RIGHT$") or ""
    local offset = point:match("^BOTTOM") and 1 or 0.5
    window:ClearAllPoints()
    window:SetPoint(
        "TOP" .. side,
        UIParent,
        relativePoint,
        x,
        y + window:GetHeight() * offset
    )
end

local function SavePosition(window, key)
    window:SetUserPlaced(false)
    UI.AnchorTitleBar(window)
    local point, _, relativePoint, x, y = window:GetPoint(1)
    addon.db:Set(
        key,
        "position",
        { point = point, relativePoint = relativePoint, x = x, y = y }
    )
end

function UI.CreateWindow(parent, name, title, width, bodyHeight, positionKey)
    local movable = positionKey ~= nil
    local window = UI.Skins:CreateWindow(parent, {
        name = "SlashBreakGambling" .. name,
        title = title,
        minWidth = width,
        minHeight = MIN_BODY_OVERHEAD + bodyHeight,
        movable = movable,
        resizable = false,
        layouts = {
            modern = WindowLayout(
                movable,
                MODERN_TITLE,
                INSET_GAP_Y,
                MODERN_PADDING
            ),
            flat = WindowLayout(movable, 24, 4),
        },
        onMoveStopped = movable and function(frame)
            SavePosition(frame, positionKey)
        end or nil,
    })
    UI.SetBodyHeight(window, bodyHeight)

    if movable then
        window:SetDontSavePosition(true)
        window:SetUserPlaced(false)
    end

    return window
end

function UI.CreateSidePanel(parent, name, title)
    local panel = UI.CreateWindow(parent, name, title, 240, 40)
    panel:SetClampedToScreen(false)
    panel:SetToplevel(false)
    panel:SetPoint("TOPRIGHT", parent, "TOPLEFT", -4, 0)
    return panel
end

function UI:CreateMainFrame()
    local db = addon.db
    local frame = UI.CreateWindow(
        UIParent,
        "Frame",
        "Slash Break Gambling",
        240,
        34,
        "frame"
    )
    -- AceDB pruned individual fields that matched a default when saving.
    frame:SetPoint(
        db:Get("frame", "position", "point"),
        UIParent,
        db:Get("frame", "position", "relativePoint"),
        db:Get("frame", "position", "x"),
        db:Get("frame", "position", "y")
    )
    if db:GetRaw("frame", "backgroundColor") then
        local tint = frame.Inset:CreateTexture(nil, "BACKGROUND", nil, 1)
        tint:SetAllPoints(frame.Inset)
        tint:SetColorTexture(
            db:Get("frame", "backgroundColor", "r"),
            db:Get("frame", "backgroundColor", "g"),
            db:Get("frame", "backgroundColor", "b"),
            db:Get("frame", "backgroundColor", "a")
        )
    end
    frame.CloseButton:SetScript("OnClick", function()
        frame:Hide()
        db:Set("frame", "shown", false)
    end)

    return frame
end
