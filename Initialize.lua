local addon = LibStub("AceAddon-3.0"):NewAddon(
    "SlashBreakGambling",
    "AceConsole-3.0",
    "AceEvent-3.0",
    "AceHook-3.0"
)
addon:SetDefaultModuleState(false)

addon.COLOR = "ffffd700"
addon.ABBR = "[SBG]"
addon.TAG = "|c" .. addon.COLOR .. addon.ABBR .. ":|r"

--------------------------------------------------------------------------------
--- Module State Hooks
---

local function OnEnableModule(self, name)
    self.db:Set("modules", name, "enabled", true)
end

local function OnDisableModule(self, name)
    self.db:Set("modules", name, "enabled", false)
end

--------------------------------------------------------------------------------
--- Lifecycle
---

function addon:OnEncounterStart()
    self:SendMessage("SBG_ENCOUNTER_STARTED")
end

local function GetSavedTables()
    SlashBreakGamblingDB = SlashBreakGamblingDB or {}
    local saved = SlashBreakGamblingDB

    -- AceDB keyed both tables with the display realm, including its spaces.
    local characterKey = UnitName("player") .. " - " .. GetRealmName()
    saved.profileKeys = saved.profileKeys or {}
    local profileKey = saved.profileKeys[characterKey] or characterKey
    saved.profileKeys[characterKey] = profileKey

    saved.profiles = saved.profiles or {}
    saved.profiles[profileKey] = saved.profiles[profileKey] or {}
    saved.char = saved.char or {}
    saved.char[characterKey] = saved.char[characterKey] or {}
    return saved.profiles[profileKey], saved.char[characterKey]
end

function addon:OnInitialize()
    local profile, character = GetSavedTables()
    self:RunMigrations(character)

    local simpleDB = LibStub("LibSimpleDB-2.0")
    self.db = simpleDB:New(profile, self.defaults)
    self.characterDB = simpleDB:New(character, self.characterDefaults)

    self:RegisterSlashCommands()

    -- LibDBIcon retains this table and writes its drag position directly.
    profile.minimap = profile.minimap or {}
    self:RegisterMinimapButton(profile.minimap)

    C_ChatInfo.RegisterAddonMessagePrefix("SBG")
    C_ChatInfo.RegisterAddonMessagePrefix("D5")
    self:RegisterEvent("CHAT_MSG_ADDON", "OnAddonMessage")
    self:RegisterEvent("ENCOUNTER_START", "OnEncounterStart")

    self:Hook(self, "EnableModule", OnEnableModule)
    self:Hook(self, "DisableModule", OnDisableModule)

    for name, module in self:IterateModules() do
        if self.db:Get("modules", name, "enabled") then module:Enable() end
    end
end
