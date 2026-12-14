local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:GetModule("UI")

local FRAME_WIDTH = 300
local PADDING = 12
local MIN_BODY_HEIGHT = 40
local MAX_BODY_HEIGHT = 280
local SCROLLBAR_COLUMN = 24

function UI.FormatResultPayment(result, debtor)
    if
        not result
        or result.tie
        or not result.winner
        or not result.amountPerLoser
        or result.amountPerLoser <= 0
    then
        return nil
    end

    local losers = result.losers or { result.loser }

    if #losers == 0 then return nil end

    if not debtor then
        debtor = table.concat(losers, ", ")
            .. (#losers == 1 and " owes " or " each owe ")
    end

    local amount = result.amountPerLoser
    local guildAmount = math.floor(amount * (result.guildCut or 0) / 100)
    local text = debtor
        .. result.winner
        .. " "
        .. BreakUpLargeNumbers(amount - guildAmount)
        .. " gold"

    if guildAmount > 0 then
        text = text
            .. "\n"
            .. debtor
            .. "the guild "
            .. BreakUpLargeNumbers(guildAmount)
            .. " gold"
    end

    return text
end

local function PositionReminder(frame)
    local position = addon.db:Get("debtReminder", "position")
    frame:ClearAllPoints()

    if position then
        frame:SetPoint(
            position.point,
            UIParent,
            position.relativePoint,
            position.x,
            position.y
        )

        return
    end

    local mainFrame = UI.frame
    local right, top = mainFrame:GetRight(), mainFrame:GetTop()

    if right and top then
        local scale = mainFrame:GetEffectiveScale()
            / UIParent:GetEffectiveScale()
        frame:SetPoint(
            "TOPLEFT",
            UIParent,
            "BOTTOMLEFT",
            right * scale + PADDING,
            top * scale
        )
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 280, 80)
    end
end

function UI:CreateDebtReminder()
    local frame = UI.CreateWindow(
        UIParent,
        "DebtReminder",
        "Payment Due",
        FRAME_WIDTH,
        MIN_BODY_HEIGHT,
        "debtReminder"
    )
    frame:SetPoint("CENTER", UIParent, "CENTER", 280, 80)
    frame.CloseButton:SetScript("OnClick", function()
        addon.characterDB:ResetPath("debtReminders")
        frame.message:SetText("")
        frame:Hide()
    end)

    frame.scrollBox = CreateFrame("Frame", nil, frame.body, "WowScrollBox")
    frame.scrollBox:SetPoint("TOPLEFT", frame.body, "TOPLEFT")
    frame.scrollBox:SetPoint(
        "BOTTOMRIGHT",
        frame.body,
        "BOTTOMRIGHT",
        -SCROLLBAR_COLUMN,
        0
    )
    frame.scrollBox:EnableMouseWheel(true)

    frame.content = CreateFrame("Frame", nil, frame.scrollBox)
    frame.content.scrollable = true
    frame.content:SetSize(1, 1)

    frame.message =
        frame.content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.message:SetPoint("TOPLEFT")
    frame.message:SetJustifyH("LEFT")
    frame.message:SetWordWrap(true)
    frame.message:SetNonSpaceWrap(true)

    frame.scrollBar = UI.Skins:CreateScrollBar(frame.body, {
        geometryRoot = frame,
        anchor = frame.body,
        gutterWidth = SCROLLBAR_COLUMN,
        rightOffset = -4,
    })

    local view = CreateScrollBoxLinearView()
    view:SetPanExtent(28)
    ScrollUtil.InitScrollBoxWithScrollBar(
        frame.scrollBox,
        frame.scrollBar,
        view
    )
    ScrollUtil.AddManagedScrollBarVisibilityBehavior(
        frame.scrollBox,
        frame.scrollBar
    )

    return frame
end

local function SizeReminder(frame)
    local width = frame:GetWidth()
        - UI.Skins:GetWindowBodyWidthOverhead(frame)
        - SCROLLBAR_COLUMN
    frame.message:SetWidth(width)
    local contentHeight = frame.message:GetStringHeight() + 2
    local visibleHeight =
        math.min(MAX_BODY_HEIGHT, math.max(MIN_BODY_HEIGHT, contentHeight))
    frame.content:SetSize(width, contentHeight)
    UI.SetBodyHeight(frame, visibleHeight)
end

function UI.RefreshDebtReminderLayout(frame)
    SizeReminder(frame)
    frame.scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
end

function UI.ShowDebtReminder(frame)
    local entries = addon.characterDB:Get("debtReminders")
    if #entries == 0 then return end

    frame.message:SetText(table.concat(entries, "\n\n"))
    SizeReminder(frame)

    if not frame:IsShown() then
        PositionReminder(frame)
        frame:Show()
    end

    frame.scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
    frame.scrollBox:ScrollToEnd(ScrollBoxConstants.NoScrollInterpolation)
end

function UI.UpdateDebtReminder(frame)
    local session = addon.session
    local result = session and session.lastResult

    if addon:GetSessionState() ~= addon.SESSION_STATES.IDLE or not result then
        return
    end

    -- Keep this marker after dismissal so repeated result events cannot reopen it.
    if frame.result == result then return end

    local text = UI.FormatResultPayment(result, "You owe ")

    if not text then return end

    local playerName = addon:GetFullPlayerName()
    local losers = result.losers or { result.loser }

    for _, loser in ipairs(losers) do
        if loser == playerName then
            frame.result = result
            local entries = addon.characterDB:Get("debtReminders")
            addon.characterDB:Set("debtReminders", #entries + 1, text)
            UI.ShowDebtReminder(frame)

            return
        end
    end
end
