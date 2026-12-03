local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")
local UI = addon:NewModule("UI", "AceEvent-3.0")
UI:SetEnabledState(true)

UI.Partials = {}

local function OnSessionStateChanged(_event, state)
    local frame = UI.frame

    if not frame then return end

    if frame.gameButton then UI.UpdateGameButton(frame.gameButton, state) end

    if frame.tokenPriceButton then
        UI.UpdateTokenPriceButton(frame.tokenPriceButton, state)
    end

    if frame.togglePlayerListButton then
        UI.UpdateTogglePlayerListButton(frame.togglePlayerListButton, state)
    end

    if frame.statsButton then UI.UpdateStatsButton(frame.statsButton, state) end

    if frame.joinLeaveButton then
        UI.UpdateJoinLeaveButton(frame.joinLeaveButton, state)
    end

    if frame.requestRollsButton then
        UI.UpdateRequestRollsButton(frame.requestRollsButton, state)
    end

    if frame.rollForMeButton then
        UI.UpdateRollForMeButton(frame.rollForMeButton, state)
    end

    if frame.goldSlider then UI.UpdateGoldSlider(frame.goldSlider, state) end

    if frame.guildCutButton then
        UI.UpdateGuildCutButton(frame.guildCutButton, state)
    end

    if frame.moduleSelector then
        UI.UpdateModuleSelector(frame.moduleSelector, state)
    end

    if frame.playerList then
        if state ~= addon.SESSION_STATES.IDLE then
            frame.playerList:Show()

            if frame.statsFrame and frame.statsFrame:IsShown() then
                frame.statsFrame:Hide()
            end
        end

        UI.RefreshPlayerList(frame.playerList)
    end

    UI.UpdateDebtReminder(UI.debtReminder)
end

local function OnSessionResult()
    if addon:GetSessionState() ~= addon.SESSION_STATES.IDLE then return end

    UI.RefreshPlayerList(UI.frame.playerList)
    UI.UpdateDebtReminder(UI.debtReminder)
end

local function OnBreakTimerStarted()
    local frame = UI.frame

    if not frame then return end

    frame:Show()
    addon.db:Set("frame", "shown", true)
end

local function OnEncounterStarted()
    local frame = UI.frame

    if not frame then return end

    frame:Hide()
    addon.db:Set("frame", "shown", false)
end

local function OnModuleChanged()
    local frame = UI.frame

    if not frame or not frame.moduleSelector then return end

    UI.UpdateModuleSelectorLabel(frame.moduleSelector)
end

local function OnPlayerChanged()
    local frame = UI.frame

    if not frame then return end

    if frame.playerList then UI.RefreshPlayerList(frame.playerList) end

    if frame.gameButton then
        UI.UpdateGameButton(frame.gameButton, addon:GetSessionState())
    end

    if frame.joinLeaveButton then
        UI.UpdateJoinLeaveButton(frame.joinLeaveButton, addon:GetSessionState())
    end
end

local function OnRollAdvanced()
    local frame = UI.frame

    if not frame then return end

    if frame.playerList then UI.RefreshPlayerList(frame.playerList) end

    if frame.rollForMeButton then
        UI.UpdateRollForMeButton(frame.rollForMeButton, addon:GetSessionState())
    end
end

local function OnPlayerRolled()
    local frame = UI.frame

    if not frame or not frame.playerList then return end

    UI.RefreshPlayerList(frame.playerList)

    if frame.requestRollsButton then
        UI.UpdateRequestRollsButton(
            frame.requestRollsButton,
            addon:GetSessionState()
        )
    end

    if frame.rollForMeButton then
        UI.UpdateRollForMeButton(frame.rollForMeButton, addon:GetSessionState())
    end
end

local function OnStatsUpdated()
    local frame = UI.frame

    if not frame or not frame.statsFrame then return end

    if frame.statsFrame:IsShown() then
        UI.RefreshStatsFrame(frame.statsFrame)
    end
end

local BUTTON_SPACING = -6
local SECTION_SPACING = -10
local CLOSE_BUTTON_SIZE = 20
local FRAME_MARGIN = 10

function UI:OnEnable()
    local frame = self:CreateMainFrame()
    self.debtReminder = self:CreateDebtReminder()
    frame.playerList = self:CreatePlayerList(frame)
    frame.playerList:Hide()

    local frameBoxWidth = frame:GetWidth() - (FRAME_MARGIN * 2)
    local titleWidth = frameBoxWidth
        - CLOSE_BUTTON_SIZE
        - math.abs(BUTTON_SPACING)

    frame.title = UI.Partials.CreateTitle(
        frame,
        SECTION_SPACING,
        FRAME_MARGIN,
        titleWidth,
        CLOSE_BUTTON_SIZE
    )

    frame.closeButton =
        UI.Partials.CreateCloseButton(frame, CLOSE_BUTTON_SIZE, FRAME_MARGIN)

    frame.dividerOne = UI.Partials.CreateDivider(
        frame,
        frame.title,
        BUTTON_SPACING,
        frameBoxWidth
    )

    frame.moduleSelector = self:CreateModuleSelector(
        frame,
        frame.dividerOne,
        BUTTON_SPACING,
        frameBoxWidth
    )

    frame.dividerTwo = UI.Partials.CreateDivider(
        frame,
        frame.moduleSelector,
        BUTTON_SPACING,
        frameBoxWidth
    )

    frame.goldSlider =
        self:CreateGoldSlider(frame, frame.dividerTwo, BUTTON_SPACING)

    frame.guildCutButton =
        self:CreateGuildCutButton(frame, frame.goldSlider, SECTION_SPACING)

    frame.gameButton =
        self:CreateGameButton(frame, frame.guildCutButton, BUTTON_SPACING)

    frame.joinLeaveButton =
        self:CreateJoinLeaveButton(frame, frame.gameButton, BUTTON_SPACING)

    frame.tokenPriceButton =
        self:CreateTokenPriceButton(frame, frame.gameButton, BUTTON_SPACING)

    frame.togglePlayerListButton = self:CreateTogglePlayerListButton(
        frame,
        frame.tokenPriceButton,
        BUTTON_SPACING
    )

    frame.statsButton = self:CreateStatsButton(
        frame,
        frame.togglePlayerListButton,
        BUTTON_SPACING
    )

    frame.statsFrame = self:CreateStatsFrame(frame)

    frame.requestRollsButton =
        self:CreateRequestRollsButton(frame, frame.gameButton, BUTTON_SPACING)

    frame.rollForMeButton = self:CreateRollForMeButton(
        frame,
        frame.requestRollsButton,
        BUTTON_SPACING
    )

    frame:SetShown(addon.db:Get("frame", "shown"))
    self.frame = frame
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
