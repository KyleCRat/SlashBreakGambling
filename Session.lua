local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")

addon.GameModules = {}

local function GetFullUnitName(unit)
    return addon.NormalizeName(UnitFullName(unit))
end

local function GetFullPlayerName()
    return GetFullUnitName("player")
end

function addon:GetFullPlayerName()
    return GetFullPlayerName()
end

local function GetPublicPlayerGUID(guid)
    if
        not issecretvalue(guid)
        and guid
        and guid ~= ""
        and C_PlayerInfo.GUIDIsPlayer(guid)
    then
        return guid
    end

    return nil
end

local function GetGroupRoster()
    local roster = {}
    local count = 0

    if IsInRaid() then
        for i = 1, 40 do
            local name = GetRaidRosterInfo(i)
            name = addon.NormalizeName(name)

            if name then
                roster[name] = "raid" .. i
                count = count + 1
            end
        end
    else
        local playerName = GetFullPlayerName()

        if playerName then
            roster[playerName] = "player"
            count = 1
        end

        for i = 1, 4 do
            local unit = "party" .. i
            local name = GetFullUnitName(unit)

            if name then
                roster[name] = unit
                count = count + 1
            end
        end
    end

    return roster, count >= GetNumGroupMembers()
end

local SESSION_STATES = {
    IDLE = "idle",
    OPEN = "open",
    LAST_CALL = "last_call",
    CLOSED = "closed",
}

addon.SESSION_STATES = SESSION_STATES
addon.MIN_SESSION_PLAYERS = 2

local function GetChatChannel()
    if IsInRaid() then return "RAID" end

    if IsInGroup() then return "PARTY" end

    return nil
end

local function Announce(message)
    local channel = GetChatChannel()

    if not channel then
        addon:Print(message)

        return
    end

    local prefix = addon.ABBR .. " "
    local line = prefix

    -- Split between words so long loser lists retain complete UTF-8 names.
    for word in message:gmatch("%S+") do
        local separator = line == prefix and "" or " "

        if line ~= prefix and #line + #separator + #word > 220 then
            C_ChatInfo.SendChatMessage(line, channel)
            line = prefix
            separator = ""
        end

        line = line .. separator .. word
    end

    if line ~= prefix then C_ChatInfo.SendChatMessage(line, channel) end
end

local function GetSelectedModuleLabel()
    local key = addon.db:Get("session", "selectedModule")

    for _, entry in ipairs(addon.GameModules) do
        if entry.key == key then return entry.label end
    end

    return key
end

local function GetSelectedModuleConfig()
    local key = (addon.session and addon.session.moduleName)
        or addon.db:Get("session", "selectedModule")

    for _, entry in ipairs(addon.GameModules) do
        if entry.key == key then return entry.config or {} end
    end

    return {}
end

local ADDON_PREFIX = "SBG"

local function BroadcastMessage(command, ...)
    local channel = GetChatChannel()

    if not channel then return end

    local parts = { command }

    for i = 1, select("#", ...) do
        table.insert(parts, tostring(select(i, ...)))
    end

    local payload = table.concat(parts, ":")

    C_ChatInfo.SendAddonMessage(ADDON_PREFIX, payload, channel)
end

local function RegisterChatEvents()
    addon:RegisterEvent("CHAT_MSG_PARTY", "OnChatMessage")
    addon:RegisterEvent("CHAT_MSG_PARTY_LEADER", "OnChatMessage")
    addon:RegisterEvent("CHAT_MSG_RAID", "OnChatMessage")
    addon:RegisterEvent("CHAT_MSG_RAID_LEADER", "OnChatMessage")
end

local function UnregisterChatEvents()
    addon:UnregisterEvent("CHAT_MSG_PARTY")
    addon:UnregisterEvent("CHAT_MSG_PARTY_LEADER")
    addon:UnregisterEvent("CHAT_MSG_RAID")
    addon:UnregisterEvent("CHAT_MSG_RAID_LEADER")
end

local function UnregisterSessionEvents()
    UnregisterChatEvents()
    addon:UnregisterEvent("CHAT_MSG_SYSTEM")
    addon:UnregisterEvent("GROUP_ROSTER_UPDATE")
end

local function FormatGold(amount)
    return tostring(amount) .. "g"
end

function addon:ResetSession()
    self.session = {
        state = SESSION_STATES.IDLE,
        leader = nil,
        players = {},
        goldAmount = self.db:Get("session", "goldAmount"),
        moduleName = self.db:Get("session", "selectedModule"),
        moduleState = {},
    }

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.IDLE)
end

function addon:GetSessionState()
    if not self.session then return SESSION_STATES.IDLE end

    return self.session.state
end

function addon:IsSessionLeader()
    if not self.session then return false end

    return self.session.leader == GetFullPlayerName()
end

function addon:StartSession()
    if self:GetSessionState() ~= SESSION_STATES.IDLE then return end

    self:ResetSession()
    self.session.state = SESSION_STATES.OPEN
    self.session.leader = GetFullPlayerName()

    RegisterChatEvents()
    self:RegisterEvent("GROUP_ROSTER_UPDATE", "OnSessionGroupRosterUpdate")

    BroadcastMessage("START", self.session.goldAmount, self.session.moduleName)

    local gold = FormatGold(self.session.goldAmount)
    local mode = GetSelectedModuleLabel()
    Announce(mode .. " for " .. gold .. "! Type 1 to join, -1 to leave.")

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.OPEN)
end

function addon:LastCall()
    if self:GetSessionState() ~= SESSION_STATES.OPEN then return end

    self.session.state = SESSION_STATES.LAST_CALL

    BroadcastMessage("LASTCALL")

    Announce("LAST CALL! Type 1 now or miss out!")

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.LAST_CALL)
end

function addon:CloseEntries()
    if self:GetSessionState() ~= SESSION_STATES.LAST_CALL then return end

    if #self.session.players < self.MIN_SESSION_PLAYERS then
        self:Print("At least two players must join before rolling can start.")

        return
    end

    UnregisterChatEvents()
    self.session.state = SESSION_STATES.CLOSED
    self:RegisterEvent("CHAT_MSG_SYSTEM", "OnSystemMessage")

    local config = GetSelectedModuleConfig()
    local rollAmount = self.session.goldAmount

    if config.GetRollCommand then
        rollAmount = config.GetRollCommand(self.session.goldAmount)
    end

    self.session.rollAmount = rollAmount

    BroadcastMessage("CLOSE", rollAmount)

    if config.OnRoll and config.turnBased then
        self.session.moduleState.currentPlayerName =
            self.session.players[1].name
        Announce(
            "Entries closed! "
                .. self.session.players[1].name
                .. " — /roll "
                .. rollAmount
        )
    else
        Announce("Entries closed! Type /roll " .. rollAmount)
    end

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.CLOSED)
end

local function BroadcastAndUpdateStats(session)
    local result = session.lastResult

    if not result or result.tie then return end

    local winner = result.winner

    if not winner then return end

    local losers = result.losers and result.losers or { result.loser }
    local amountPerLoser

    if result.losers then
        amountPerLoser = session.goldAmount
    else
        amountPerLoser = result.amount
    end

    result.amountPerLoser = amountPerLoser
    result.guildCut = session.guildCut

    -- Each batch remains a legacy RESULT so older clients count every payment.
    local headerLength = #(
        "RESULT:"
        .. tostring(amountPerLoser)
        .. ":"
        .. winner
    )
    local batch = {}
    local batchLength = headerLength

    for _, loser in ipairs(losers) do
        if #batch > 0 and batchLength + 1 + #loser > 220 then
            BroadcastMessage("RESULT", amountPerLoser, winner, unpack(batch))
            batch = {}
            batchLength = headerLength
        end

        table.insert(batch, loser)
        batchLength = batchLength + 1 + #loser
    end

    if #batch > 0 then
        BroadcastMessage("RESULT", amountPerLoser, winner, unpack(batch))
    end

    addon:UpdateStats(amountPerLoser, winner, losers)
end

local function GetGuildCutAnnouncement(session)
    local guildCut = session.guildCut

    if guildCut == 0 then return nil end

    local result = session.lastResult

    if not result or result.tie or not result.winner then return nil end

    if result.losers then
        local guildPerLoser = math.floor(session.goldAmount * guildCut / 100)
        local winnerPerLoser = session.goldAmount - guildPerLoser
        local loserList = table.concat(result.losers, ", ")

        local msg = loserList
            .. " each owe "
            .. result.winner
            .. " "
            .. BreakUpLargeNumbers(winnerPerLoser)
            .. "g and guild "
            .. BreakUpLargeNumbers(guildPerLoser)
            .. "g!"
        local totalWinner = winnerPerLoser * #result.losers
        local totalGuild = guildPerLoser * #result.losers

        return msg
            .. " ("
            .. BreakUpLargeNumbers(totalWinner)
            .. "g to "
            .. result.winner
            .. ", "
            .. BreakUpLargeNumbers(totalGuild)
            .. "g to guild)"
    end

    local guildAmount = math.floor(result.amount * guildCut / 100)
    local winnerAmount = result.amount - guildAmount

    return result.loser
        .. " owes "
        .. result.winner
        .. " "
        .. BreakUpLargeNumbers(winnerAmount)
        .. "g and guild "
        .. BreakUpLargeNumbers(guildAmount)
        .. "g!"
end

function addon:CancelSession()
    if
        self:GetSessionState() == SESSION_STATES.IDLE
        or not self:IsSessionLeader()
    then
        return
    end

    UnregisterSessionEvents()
    BroadcastMessage("END", 0)
    self:ResetSession()
    Announce("Game cancelled. No scores recorded.")
end

function addon:OnSessionGroupRosterUpdate()
    if self:GetSessionState() == SESSION_STATES.IDLE then return end

    if IsInGroup() then
        local roster, complete = GetGroupRoster()

        -- Offline members still belong to the roster; incomplete data is not a leave.
        if roster[self.session.leader] or not complete then return end
    end

    UnregisterSessionEvents()
    self:ResetSession()
    self:Print("Game cleared: the session leader is no longer in your group.")
end

function addon:EndSession()
    if
        self:GetSessionState() ~= SESSION_STATES.CLOSED
        or not self:IsSessionLeader()
        or #self.session.players < self.MIN_SESSION_PLAYERS
    then
        return
    end

    local config = GetSelectedModuleConfig()

    if not self.session.lastResult then
        if
            config.OnRoll
            or not config.GetResult
            or self:HasUnrolledPlayers()
        then
            return
        end

        self.session.lastResult =
            config.GetResult(self.session.players, self.session.goldAmount)
    end

    UnregisterSessionEvents()
    self.session.guildCut = self.db:Get("session", "guildCut")

    if self.session.lastResult then
        BroadcastAndUpdateStats(self.session)

        local guildCutAnnouncement = GetGuildCutAnnouncement(self.session)

        if guildCutAnnouncement then
            Announce(guildCutAnnouncement)
        elseif config.AnnounceResults then
            local announcement = config.AnnounceResults(
                self.session.players,
                self.session.goldAmount,
                self.session.lastResult
            )

            if announcement then Announce(announcement) end
        end

        Announce("Game ended!")
    else
        Announce("Game ended!")
        self.session.players = {}
        self.session.lastResult = nil
    end

    -- Older clients ignore END's payload; RESULT must contain only loser names.
    BroadcastMessage("END", self.session.guildCut)

    self.session.state = SESSION_STATES.IDLE
    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.IDLE)
end

function addon:HasUnrolledPlayers()
    if not self.session then return false end

    for _, player in ipairs(self.session.players) do
        if not player.roll then return true end
    end

    return false
end

function addon:RequestRolls()
    if self:GetSessionState() ~= SESSION_STATES.CLOSED then return end

    local currentPlayerName = self.session.moduleState.currentPlayerName

    if currentPlayerName then
        Announce(
            "Waiting on: "
                .. currentPlayerName
                .. " — /roll "
                .. self.session.rollAmount
        )

        return
    end

    local unrolled = {}
    local eliminated = self.session.moduleState.eliminated

    for _, player in ipairs(self.session.players) do
        if not player.roll and not (eliminated and eliminated[player.name]) then
            table.insert(unrolled, player.name)
        end
    end

    if #unrolled == 0 then return end

    Announce(
        "Waiting on: "
            .. table.concat(unrolled, ", ")
            .. " — /roll "
            .. self.session.rollAmount
    )
end

--------------------------------------------------------------------------------
--- Player Management
---

local function FindPlayer(players, name)
    for i, player in ipairs(players) do
        if player.name == name then return i, player end
    end

    return nil, nil
end

local function FindRollPlayer(players, name, sender, guid)
    if guid then
        for i, player in ipairs(players) do
            if player.guid == guid then return i, player end
        end
    end

    if name:find("-", 1, true) then
        return FindPlayer(players, addon.NormalizeName(name))
    end

    if sender and sender:find("-", 1, true) then
        return FindPlayer(players, addon.NormalizeName(sender))
    end

    if guid then return nil, nil end

    local roster, complete = GetGroupRoster()

    if not complete then return nil, nil end

    local fullName

    -- Legacy roll text can omit the realm. Resolve it only from a unique roster identity.
    for memberName in pairs(roster) do
        if memberName:match("^([^%-]+)") == name then
            if fullName then return nil, nil, true end

            fullName = memberName
        end
    end

    return FindPlayer(players, fullName)
end

function addon:CanRollForMe()
    if self:GetSessionState() ~= SESSION_STATES.CLOSED then return false end

    local name = GetFullPlayerName()
    local _, player = FindPlayer(self.session.players, name)

    if not player then return false end

    if player.roll then return false end

    local currentPlayerName = self.session.moduleState.currentPlayerName

    if currentPlayerName and currentPlayerName ~= name then return false end

    return true
end

function addon:RollForMe()
    if not self:CanRollForMe() then return end

    RandomRoll(1, self.session.rollAmount)
end

local function AddPlayer(name, guid)
    local players = addon.session.players
    local index = FindPlayer(players, name)

    if index then return end

    local config = GetSelectedModuleConfig()

    if config.maxPlayers and #players >= config.maxPlayers then return end

    local classFile
    local roster = GetGroupRoster()
    local unit = roster[name]

    if unit then
        local _, unitClass = UnitClass(unit)

        if not issecretvalue(unitClass) then classFile = unitClass end

        if not guid then guid = GetPublicPlayerGUID(UnitGUID(unit)) end
    end

    table.insert(
        players,
        { name = name, guid = guid, roll = nil, classFile = classFile }
    )
    addon:SendMessage("SBG_PLAYER_JOINED", name)

    if
        addon:IsSessionLeader()
        and config.maxPlayers
        and #players >= config.maxPlayers
    then
        addon:LastCall()
        addon:CloseEntries()
    end
end

local function RemovePlayer(name)
    local players = addon.session.players
    local index = FindPlayer(players, name)

    if not index then return end

    table.remove(players, index)
    addon:SendMessage("SBG_PLAYER_LEFT", name)
end

--------------------------------------------------------------------------------
--- Chat Handlers
---

local ROLL_PATTERN = "(.+) rolls (%d+) %(1%-(%d+)%)"

function addon:OnChatMessage(_event, msg, sender, ...)
    local state = self:GetSessionState()

    if state ~= SESSION_STATES.OPEN and state ~= SESSION_STATES.LAST_CALL then
        return
    end

    local name = self.NormalizeName(sender)

    if not name or issecretvalue(msg) then return end

    if msg == "1" then
        local guid = GetPublicPlayerGUID(select(10, ...))
        AddPlayer(name, guid)

        return
    end

    if msg == "-1" then RemovePlayer(name) end
end

function addon:OnSystemMessage(_event, msg, sender, ...)
    if
        self:GetSessionState() ~= SESSION_STATES.CLOSED or issecretvalue(msg)
    then
        return
    end

    local name, roll, maxRoll = msg:match(ROLL_PATTERN)

    if not name then return end

    roll = tonumber(roll)
    maxRoll = tonumber(maxRoll)

    if maxRoll ~= self.session.rollAmount then return end

    local guid = GetPublicPlayerGUID(select(10, ...))

    if issecretvalue(sender) then sender = nil end

    local index, player, ambiguous =
        FindRollPlayer(self.session.players, name, sender, guid)

    if not index then
        if ambiguous and self:IsSessionLeader() then
            self:Print(
                "Ignored an ambiguous roll from "
                    .. name
                    .. ": no realm or player GUID was provided."
            )
        end

        return
    end

    if player.roll then return end

    local config = GetSelectedModuleConfig()

    if config.OnRoll and config.turnBased then
        local currentName = self.session.moduleState.currentPlayerName

        if player.name ~= currentName then return end
    end

    player.roll = roll
    self:SendMessage("SBG_PLAYER_ROLLED", player.name, roll)

    if not self:IsSessionLeader() then return end

    if config.OnRoll then
        local result = config.OnRoll(self.session, player)

        if result.done then
            self:EndSession()
        elseif result.nextRollAmount then
            self.session.rollAmount = result.nextRollAmount

            if config.turnBased then
                self.session.moduleState.currentPlayerName = result.nextPlayer
            end

            if result.clearRolls then
                for _, p in ipairs(self.session.players) do
                    p.roll = nil
                end

                player.roll = roll
            end

            if result.eliminationMessage then
                Announce(result.eliminationMessage)
            end

            BroadcastMessage(
                "ROLLADVANCED",
                result.nextRollAmount,
                player.name,
                roll,
                result.nextPlayer or ""
            )

            if result.nextPlayer then
                Announce(
                    result.nextPlayer .. " — /roll " .. result.nextRollAmount
                )
            else
                Announce("Type /roll " .. result.nextRollAmount)
            end

            self:SendMessage("SBG_SESSION_ROLL_ADVANCED", result.nextRollAmount)
        end

        return
    end

    if not self:HasUnrolledPlayers() then self:EndSession() end
end

--------------------------------------------------------------------------------
--- Addon Communication
---

local DBM_PREFIX = "D5"
local DBM_BREAK_TYPE = "BT"

function addon:OnBreakTimerAddonMessage(_event, prefix, message)
    if prefix ~= DBM_PREFIX then return end

    local parts = { strsplit("\t", message) }

    if parts[3] ~= DBM_BREAK_TYPE then return end

    self:SendMessage("SBG_BREAK_TIMER_STARTED")
end

function addon:OnAddonMessage(event, prefix, message, _channel, sender)
    if prefix == DBM_PREFIX then
        self:OnBreakTimerAddonMessage(event, prefix, message)

        return
    end

    if prefix ~= ADDON_PREFIX then return end

    local senderName = self.NormalizeName(sender)

    if not senderName or senderName == GetFullPlayerName() then return end

    local command, payload = strsplit(":", message, 2)

    if command == "START" then
        local goldAmount, moduleKey = strsplit(":", payload, 2)
        self:OnRemoteStart(senderName, tonumber(goldAmount), moduleKey)

        return
    end

    if command == "LASTCALL" then
        self:OnRemoteLastCall(senderName)

        return
    end

    if command == "CLOSE" then
        self:OnRemoteClose(senderName, tonumber(payload))

        return
    end

    if command == "ROLLADVANCED" then
        local nextRollAmount, rollerName, rollerRoll, nextPlayerName =
            strsplit(":", payload, 4)

        if nextPlayerName == "" then nextPlayerName = nil end

        self:OnRemoteRollAdvanced(
            senderName,
            tonumber(nextRollAmount),
            self.NormalizeName(rollerName),
            tonumber(rollerRoll),
            self.NormalizeName(nextPlayerName)
        )

        return
    end

    if command == "RESULT" then
        self:OnRemoteResult(senderName, payload)

        return
    end

    if command == "END" then self:OnRemoteEnd(senderName, tonumber(payload)) end
end

function addon:OnRemoteResult(leader, payload)
    if not payload then return end

    local parts = { strsplit(":", payload) }
    local amountPerLoser = tonumber(parts[1])
    local winner = self.NormalizeName(parts[2])
    local losers = {}

    if
        not amountPerLoser
        or amountPerLoser <= 0
        or amountPerLoser == math.huge
        or amountPerLoser ~= amountPerLoser
        or not winner
        or winner == ""
        or #parts < 3
    then
        return
    end

    for i = 3, #parts do
        if parts[i] == "" then return end

        table.insert(losers, self.NormalizeName(parts[i]))
    end

    self:UpdateStats(amountPerLoser, winner, losers)

    if not self.session or self.session.leader ~= leader then return end

    local result = self.session.lastResult

    if not result then
        result = {
            winner = winner,
            losers = {},
            amountPerLoser = amountPerLoser,
            guildCut = self.session.guildCut,
        }
        self.session.lastResult = result
    elseif
        result.winner ~= winner or result.amountPerLoser ~= amountPerLoser
    then
        return
    end

    for _, loser in ipairs(losers) do
        table.insert(result.losers, loser)
    end

    result.amount = amountPerLoser * #result.losers
    self:SendMessage("SBG_SESSION_RESULT")
end

function addon:OnRemoteStart(leader, goldAmount, moduleKey)
    if self:GetSessionState() ~= SESSION_STATES.IDLE then return end

    self.session = {
        state = SESSION_STATES.OPEN,
        leader = leader,
        players = {},
        goldAmount = goldAmount,
        moduleName = moduleKey,
        moduleState = {},
    }

    RegisterChatEvents()
    self:RegisterEvent("GROUP_ROSTER_UPDATE", "OnSessionGroupRosterUpdate")

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.OPEN)
end

function addon:OnRemoteLastCall(leader)
    if self:GetSessionState() ~= SESSION_STATES.OPEN then return end

    if not self.session or self.session.leader ~= leader then return end

    self.session.state = SESSION_STATES.LAST_CALL

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.LAST_CALL)
end

function addon:OnRemoteClose(leader, rollAmount)
    if self:GetSessionState() ~= SESSION_STATES.LAST_CALL then return end

    if not self.session or self.session.leader ~= leader then return end

    UnregisterChatEvents()

    self.session.state = SESSION_STATES.CLOSED
    self.session.rollAmount = rollAmount

    local config = GetSelectedModuleConfig()

    if config.OnRoll and config.turnBased and #self.session.players > 0 then
        self.session.moduleState.currentPlayerName =
            self.session.players[1].name
    end

    self:RegisterEvent("CHAT_MSG_SYSTEM", "OnSystemMessage")

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.CLOSED)
end

function addon:OnRemoteRollAdvanced(
    leader,
    nextRollAmount,
    rollerName,
    rollerRoll,
    nextPlayerName
)
    if self:GetSessionState() ~= SESSION_STATES.CLOSED then return end

    if not self.session or self.session.leader ~= leader then return end

    local config = GetSelectedModuleConfig()

    self.session.rollAmount = nextRollAmount

    if config.turnBased then
        self.session.moduleState.currentPlayerName = nextPlayerName
    end

    for _, player in ipairs(self.session.players) do
        player.roll = nil
    end

    if config.turnBased then
        local _, roller = FindPlayer(self.session.players, rollerName)

        if roller then roller.roll = rollerRoll end
    end

    self:SendMessage("SBG_SESSION_ROLL_ADVANCED", nextRollAmount)
end

function addon:OnRemoteEnd(leader, guildCut)
    local state = self:GetSessionState()

    if state == SESSION_STATES.IDLE then return end

    if not self.session or self.session.leader ~= leader then return end

    UnregisterSessionEvents()

    if
        guildCut
        and (guildCut < 0 or guildCut > 100 or guildCut ~= math.floor(guildCut))
    then
        guildCut = nil
    end

    self.session.guildCut = guildCut

    if self.session.lastResult then
        self.session.lastResult.guildCut = guildCut
    end

    self.session.state = SESSION_STATES.IDLE

    self:SendMessage("SBG_SESSION_STATE_CHANGED", SESSION_STATES.IDLE)
end

--------------------------------------------------------------------------------
--- Game Modules
---

function addon:RegisterGameModule(key, label, config)
    for _, entry in ipairs(self.GameModules) do
        if entry.key == key then return end
    end

    table.insert(self.GameModules, {
        key = key,
        label = label,
        config = config or {},
    })
end

function addon:CycleGameModule()
    if self:GetSessionState() ~= SESSION_STATES.IDLE then return end

    local modules = self.GameModules

    if #modules == 0 then return end

    local current = self.db:Get("session", "selectedModule")
    local nextIndex = 1

    for i, entry in ipairs(modules) do
        if entry.key == current then
            nextIndex = (i % #modules) + 1
            break
        end
    end

    self.db:Set("session", "selectedModule", modules[nextIndex].key)

    self:SendMessage("SBG_MODULE_CHANGED", modules[nextIndex].key)
end
