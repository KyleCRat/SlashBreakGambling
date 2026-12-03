local addon = LibStub("AceAddon-3.0"):GetAddon("SlashBreakGambling")

local function NormalizeName(name, realm)
    if
        issecretvalue(name)
        or issecretvalue(realm)
        or not name
        or name == ""
    then
        return nil
    end

    local character, nameRealm = strsplit("-", name, 2)
    realm = nameRealm or realm

    if not realm or realm == "" then realm = GetNormalizedRealmName() end

    return character .. "-" .. (realm:gsub("[%s%-]+", ""))
end

function addon:GetStats()
    return self.characterDB:Get("stats")
end

function addon:GetPlayerStats(name)
    return self:GetStats()[name] or 0
end

local function AddToBalance(name, amount)
    addon.characterDB:Set("stats", name, addon:GetPlayerStats(name) + amount)
end

function addon:UpdateStats(amountPerLoser, winner, losers)
    if
        not winner
        or not losers
        or #losers == 0
        or not amountPerLoser
        or amountPerLoser <= 0
    then
        return
    end

    AddToBalance(winner, amountPerLoser * #losers)

    for _, loser in ipairs(losers) do
        AddToBalance(loser, -amountPerLoser)
    end

    self:SendMessage("SBG_STATS_UPDATED")
end

function addon:ResetStats()
    self.characterDB:ResetPath("stats")
    self:SendMessage("SBG_STATS_UPDATED")
end

function addon:RemovePlayerStats(name)
    self.characterDB:ResetPath("stats", name)
    self:SendMessage("SBG_STATS_UPDATED")
end

function addon:AdjustPlayerStats(name, amount)
    AddToBalance(name, amount)
    self:SendMessage("SBG_STATS_UPDATED")
end

function addon:GetSortedStats()
    local stats = self:GetStats()
    local winners = {}
    local losers = {}

    for name, net in pairs(stats) do
        if net > 0 then
            table.insert(winners, { name = name, net = net })
        elseif net < 0 then
            table.insert(losers, { name = name, net = net })
        end
    end

    table.sort(winners, function(a, b)
        return a.net > b.net
    end)

    table.sort(losers, function(a, b)
        return a.net < b.net
    end)

    return winners, losers
end

local function FindStatName(input)
    local stats = addon:GetStats()
    local normalized = NormalizeName(input)

    if not normalized then return nil end

    if stats[normalized] then return normalized end

    local lower = normalized:lower()

    for name in pairs(stats) do
        if name:lower() == lower then return name end
    end

    return normalized
end

addon.NormalizeName = NormalizeName
addon.FindStatName = FindStatName
