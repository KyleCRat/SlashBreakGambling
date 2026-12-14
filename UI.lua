local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:NewModule("UI", "AceEvent-3.0")
UI:SetEnabledState(true)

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

local function OnRollAdvanced()
    local frame = UI.frame
    UI.RefreshPlayerList(frame.playerList)
    UI.UpdateRollForMeButton(frame.rollForMeButton, addon:GetSessionState())
end

local function OnPlayerRolled()
    local frame = UI.frame
    local state = addon:GetSessionState()
    UI.RefreshPlayerList(frame.playerList)
    UI.UpdateRequestRollsButton(frame.requestRollsButton, state)
    UI.UpdateRollForMeButton(frame.rollForMeButton, state)
end

local function OnStatsUpdated()
    local statsFrame = UI.frame.statsFrame
    if statsFrame:IsShown() then UI.RefreshStatsFrame(statsFrame) end
end

local function OnSkinApplied()
    UI.RefreshPlayerList(UI.frame.playerList)
    OnStatsUpdated()
    if UI.debtReminder:IsShown() then
        UI.RefreshDebtReminderLayout(UI.debtReminder)
    end
end

local function BuildControls(frame)
    local canvas = CreateFrame("Frame", nil, frame.body)
    canvas:SetPoint("TOPLEFT", frame.body, "TOPLEFT")
    local layout = LibStub("LibModernSettings-1.0"):CreateCanvasLayout(canvas, {
        measurementFrame = frame.body,
        style = {
            paddingLeft = 0,
            scrollbarGap = 0,
            scrollbarWidth = 0,
            paddingTop = 0,
            paddingBottom = 0,
            rowGap = 6,
        },
    })
    frame.body:HookScript("OnSizeChanged", function(_, width, height)
        if width > 0 and height > 0 then layout:SetSize(width, height) end
    end)

    local flow = layout:GetRootFlow()
    local function Row(height)
        return flow:AddCustom(height, { fillWidth = true })
    end

    local function Action(row, name, text, onClick)
        local button = UI.CreateButton(frame, row, name, text, onClick)
        button:SetAllPoints(row)
        return button
    end

    frame.moduleSelector = UI.CreateModuleSelector(flow)
    frame.goldSlider = UI.CreateGoldSlider(frame, Row(66))
    frame.guildCutButton = UI.CreateGuildCutButton(frame, Row(28))
    frame.gameButton = Action(Row(28), "GameButton", "Start Game", UI.ClickGame)

    -- The same three slots host mutually exclusive actions for each game phase.
    local first, second, third = Row(28), Row(28), Row(28)
    frame.tokenPriceButton =
        Action(first, "TokenPriceButton", "Use Token Price", UI.ClickTokenPrice)
    frame.joinLeaveButton =
        Action(first, "JoinLeaveButton", "Join Game", UI.ClickJoinLeave)
    frame.requestRollsButton = Action(
        first,
        "RequestRollsButton",
        "Request Rolls",
        UI.ClickRequestRolls
    )
    frame.togglePlayerListButton = Action(
        second,
        "TogglePlayerListButton",
        "Show Player List",
        UI.ClickTogglePlayerList
    )
    frame.rollForMeButton =
        Action(second, "RollForMeButton", "Roll for Me", UI.ClickRollForMe)
    frame.statsButton =
        Action(third, "StatsButton", "Show Stats", UI.ClickToggleStats)
    layout:Finalize()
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
    self.frame:SetShown(addon.db:Get("frame", "shown"))
    UI.ShowDebtReminder(self.debtReminder)

    self:RegisterMessage("SBG_SESSION_STATE_CHANGED", OnSessionStateChanged)
    self:RegisterMessage("SBG_SESSION_RESULT", OnSessionResult)
    self:RegisterMessage("SBG_BREAK_TIMER_STARTED", OnBreakTimerStarted)
    self:RegisterMessage("SBG_ENCOUNTER_STARTED", OnEncounterStarted)
    self:RegisterMessage("SBG_MODULE_CHANGED", OnModuleChanged)
    self:RegisterMessage("SBG_PLAYER_JOINED", OnPlayerChanged)
    self:RegisterMessage("SBG_PLAYER_LEFT", OnPlayerChanged)
    self:RegisterMessage("SBG_PLAYER_ROLLED", OnPlayerRolled)
    self:RegisterMessage("SBG_SESSION_ROLL_ADVANCED", OnRollAdvanced)
    self:RegisterMessage("SBG_STATS_UPDATED", OnStatsUpdated)
end
