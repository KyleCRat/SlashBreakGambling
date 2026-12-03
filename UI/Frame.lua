local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local FRAME_WIDTH = 240
local FRAME_HEIGHT = 336

local function CreateMainFrame()
    local db = addon.db

    local frame = CreateFrame(
        "Frame",
        "SlashBreakGamblingFrame",
        UIParent,
        "BackdropTemplate"
    )
    frame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
    -- AceDB pruned individual fields that matched a default when saving.
    frame:SetPoint(
        db:Get("frame", "position", "point"),
        UIParent,
        db:Get("frame", "position", "relativePoint"),
        db:Get("frame", "position", "x"),
        db:Get("frame", "position", "y")
    )
    frame:SetClampedToScreen(true)
    frame:SetFrameStrata("HIGH")

    frame:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    frame:SetBackdropColor(
        db:Get("frame", "backgroundColor", "r"),
        db:Get("frame", "backgroundColor", "g"),
        db:Get("frame", "backgroundColor", "b"),
        db:Get("frame", "backgroundColor", "a")
    )
    frame:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

    frame:RegisterForDrag("LeftButton")
    frame:SetMovable(true)
    frame:EnableMouse(true)

    frame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)

    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()

        local point, _, relativePoint, x, y = self:GetPoint()
        db:Set(
            "frame",
            "position",
            { point = point, relativePoint = relativePoint, x = x, y = y }
        )
    end)

    return frame
end

UI.CreateMainFrame = CreateMainFrame
