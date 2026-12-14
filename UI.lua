local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:NewModule("UI", "AceEvent-3.0")
UI:SetEnabledState(true)

local LMS = LibStub("LibModernSettings-1.0")

function UI.RefreshWindowLayout(frame)
    local layout = frame.layout
    -- LMS includes a gap after the final row. The window owns outer padding.
    UI.SetBodyHeight(
        frame,
        layout:RefreshLayout() - layout:GetStyleValue("rowGap")
    )
end

local function OnSessionStateChanged(_event, state)
    local frame = UI.frame

    if state ~= addon.SESSION_STATES.IDLE then
        frame.playerList:Show()
        frame.statsFrame:Hide()
    end

    UI.UpdateGameButton(frame.gameButton, state)
    UI.UpdateTokenPriceButton(frame.tokenPriceButton, state)
    UI.UpdateTogglePlayerListButton(frame.togglePlayerListButton, state)
    UI.UpdateStatsButton(frame.statsButton, state)
    UI.UpdateJoinLeaveButton(frame.joinLeaveButton, state)
    UI.UpdateRequestRollsButton(frame.requestRollsButton, state)
    UI.UpdateRollForMeButton(frame.rollForMeButton, state)
    UI.UpdateGoldSlider(frame.goldSlider, state)
    UI.UpdateGuildCutButton(frame.guildCutButton, state)
    UI.UpdateModuleSelector(frame.moduleSelector, state)
    UI.RefreshWindowLayout(frame)
    UI.RefreshPlayerList(frame.playerList)
    UI.UpdateDebtReminder(UI.debtReminder)
end

local function OnSessionResult()
    if addon:GetSessionState() ~= addon.SESSION_STATES.IDLE then return end

    UI.RefreshPlayerList(UI.frame.playerList)
    UI.UpdateDebtReminder(UI.debtReminder)
end

local function OnBreakTimerStarted()
    UI.frame:Show()
    addon.db:Set("frame", "shown", true)
end

local function OnEncounterStarted()
    UI.frame:Hide()
    addon.db:Set("frame", "shown", false)
end

local function OnModuleChanged()
    UI.UpdateModuleSelectorLabel(UI.frame.moduleSelector)
end

local function OnPlayerChanged()
    local frame = UI.frame
    local state = addon:GetSessionState()
    UI.RefreshPlayerList(frame.playerList)
    UI.UpdateGameButton(frame.gameButton, state)
    UI.UpdateJoinLeaveButton(frame.joinLeaveButton, state)
end

local function OnRollChanged()
    local frame = UI.frame
    local state = addon:GetSessionState()
    local request, roll = frame.requestRollsButton, frame.rollForMeButton
    local hadRequest, hadRoll = request:IsShown(), roll:IsShown()
    UI.RefreshPlayerList(frame.playerList)
    UI.UpdateRequestRollsButton(request, state)
    UI.UpdateRollForMeButton(roll, state)
    if hadRequest ~= request:IsShown() or hadRoll ~= roll:IsShown() then
        UI.RefreshWindowLayout(frame)
    end
end

local function OnStatsUpdated()
    local statsFrame = UI.frame.statsFrame
    if statsFrame:IsShown() then UI.RefreshStatsFrame(statsFrame) end
end

local function OnSkinApplied()
    UI.RefreshWindowLayout(UI.frame)
    UI.RefreshPlayerList(UI.frame.playerList)
    OnStatsUpdated()
    if UI.debtReminder:IsShown() then
        UI.RefreshDebtReminderLayout(UI.debtReminder)
    end
end

function UI.CreateWindowLayout(frame)
    local canvas = CreateFrame("Frame", nil, frame.body)
    canvas:SetPoint("TOPLEFT", frame.body, "TOPLEFT")
    local layout = LMS:CreateCanvasLayout(canvas, {
        measurementFrame = frame.body,
        style = {
            paddingLeft = 0,
            scrollbarGap = 0,
            scrollbarWidth = 0,
            paddingTop = 0,
            paddingBottom = 0,
        },
    })
    frame.body:HookScript("OnSizeChanged", function(_, width, height)
        if width > 0 and height > 0 then layout:SetSize(width, height) end
    end)

    frame.layout = layout
    return layout:GetRootFlow()
end

local function BuildControls(frame)
    LMS:EnableTabNavigation(frame)
    local flow = UI.CreateWindowLayout(frame)

    local function Action(text, onClick)
        local row = flow:BeginGroup()
        local button =
            row:AddControl("button", { text = text, onClick = onClick })
        row:Finish()
        button.row = row
        return button
    end

    frame.moduleSelector = UI.CreateModuleSelector(flow)
    frame.goldSlider = UI.CreateGoldSlider(flow)
    frame.guildCutButton = UI.CreateGuildCutButton(flow)
    frame.gameButton = Action("Start Game", UI.ClickGame)
    frame.tokenPriceButton = Action("Use Token Price", UI.ClickTokenPrice)
    frame.joinLeaveButton = Action("Join Game", UI.ClickJoinLeave)
    frame.requestRollsButton = Action("Request Rolls", UI.ClickRequestRolls)
    frame.togglePlayerListButton =
        Action("Show Player List", UI.ClickTogglePlayerList)
    frame.rollForMeButton = Action("Roll for Me", UI.ClickRollForMe)
    frame.statsButton = Action("Show Stats", UI.ClickToggleStats)
    frame.layout:Finalize()
end

function UI:OnEnable()
    if not self.frame then
        local frame = self:CreateMainFrame()
        frame.playerList = self:CreatePlayerList(frame)
        frame.statsFrame = self:CreateStatsFrame(frame)
        self.debtReminder = self:CreateDebtReminder()
        BuildControls(frame)
        self.frame = frame
        self.Skins:SetSkinCallbacks({ onApplied = OnSkinApplied })
    end

    self.Skins:RequestSkin(self.GetSkin())
    OnSessionStateChanged(nil, addon:GetSessionState())
    UI.AnchorTitleBar(self.frame)
    self.frame:SetShown(addon.db:Get("frame", "shown"))
    UI.ShowDebtReminder(self.debtReminder)

    self:RegisterMessage("SBG_SESSION_STATE_CHANGED", OnSessionStateChanged)
    self:RegisterMessage("SBG_SESSION_RESULT", OnSessionResult)
    self:RegisterMessage("SBG_BREAK_TIMER_STARTED", OnBreakTimerStarted)
    self:RegisterMessage("SBG_ENCOUNTER_STARTED", OnEncounterStarted)
    self:RegisterMessage("SBG_MODULE_CHANGED", OnModuleChanged)
    self:RegisterMessage("SBG_PLAYER_JOINED", OnPlayerChanged)
    self:RegisterMessage("SBG_PLAYER_LEFT", OnPlayerChanged)
    self:RegisterMessage("SBG_PLAYER_ROLLED", OnRollChanged)
    self:RegisterMessage("SBG_SESSION_ROLL_ADVANCED", OnRollChanged)
    self:RegisterMessage("SBG_STATS_UPDATED", OnStatsUpdated)
end
