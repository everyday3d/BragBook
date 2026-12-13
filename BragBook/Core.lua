-- Brag Book: the numbers worth showing off, counted from the day it is installed, for each character.
--   /brag                  open the book
--   /brag say|party|raid|guild     tell them the highlights (only when I ask)
--   /brag reset yes        tear the pages out and start again
-- Fight records come from the game's own damage meter: this game does not hand addons the combat log.
local ADDON, ns = ...
local addon = {}
ns.addon = addon

local function Secret(v) return _G.issecretvalue and _G.issecretvalue(v) or false end
local function Plain(v, kind) if v == nil or Secret(v) or type(v) ~= kind then return nil end return v end

local PREFIX = "|cff33d6c0Brag Book:|r "
local function Say(line)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(line) else print(line) end
end
function addon.Print(msg) Say(PREFIX .. tostring(msg)) end

--------------------------------------------------------------------------------
-- The pages: { section, { key, words, how it reads, best } }. "best" keeps the highest instead of adding up
--------------------------------------------------------------------------------
addon.PAGES = {
    { "Fighting", {
        { "kills", "Killing blows" }, { "critters", "Critters murdered" }, { "deaths", "Deaths" },
        { "life", "Longest life", "time", true }, { "bestDamage", "Most damage in a fight", nil, true },
        { "bestDps", "Best damage per second", nil, true }, { "bestHealing", "Most healing in a fight", nil, true },
        { "damage", "Damage done" }, { "healing", "Healing done" }, { "interrupts", "Interrupts" },
    } },
    { "Getting about", {
        { "foot", "Walked and ran", "yards" }, { "ridden", "Ridden", "yards" }, { "swum", "Swam", "yards" },
        { "flights", "Flights taken" }, { "airtime", "Time in the air", "time" }, { "jumps", "Jumps" }, { "hearths", "Hearthed home" },
    } },
    { "Riches", {
        { "earned", "Gold earned", "money" }, { "spent", "Gold spent", "money" }, { "richest", "Richest ever", "money", true },
        { "bestPay", "Biggest single payday", "money", true }, { "rares", "Blue items looted" }, { "epics", "Purple items looted" },
    } },
    { "Deeds", {
        { "quests", "Quests handed in" }, { "fish", "Fish and junk reeled in" }, { "levels", "Levels gained" }, { "played", "Time played", "time" },
    } },
}
local BEST = {}
for _, page in ipairs(addon.PAGES) do for _, row in ipairs(page[2]) do if row[4] then BEST[row[1]] = true end end end

local db, mine
local session = {}

local function Key()
    return (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "")
end

function addon.InitDB()
    BragBookDB = BragBookDB or {}
    db = BragBookDB
    db.characters = db.characters or {}
    local k = Key()
    db.characters[k] = db.characters[k] or { since = time and time() or 0 }
    mine = db.characters[k]
    return mine
end
local function Mine() return mine or addon.InitDB() end

-- the game keeps lifetime statistics of its own, from the character's first day. Where it has one I use it; my own
-- count stays for the rest, and for any the game leaves blank ("--" does not always mean none)
local STATS = {
    kills = 1487, critters = 108, deaths = 60, falls = 114, drowned = 112, duelsWon = 319, duelsLost = 320,
    flights = 349, hearths = 353, quests = 98, fish = 1456, dungeons = 932, summoned = 2277, lols = 1066,
    meals = 347, drinks = 346, bandages = 344, richest = 334, earned = 328, questMoney = 326, vendorMoney = 921,
}
local COIN = { Gold = 10000, Silver = 100, Copper = 1 }
function addon.FromGame(key)
    local id = STATS[key]
    if not (id and GetStatistic) then return nil end
    local ok, words = pcall(GetStatistic, id)
    if not ok or type(words) ~= "string" then return nil end
    words = words:gsub(",", "")
    local money
    for n, coin in words:gmatch("(%d+)|T[^|]-(%a+)Icon[^|]*|t") do money = (money or 0) + tonumber(n) * (COIN[coin] or 0) end
    local n = money or tonumber(words:match("^%d+"))
    if n and n > 0 then return n end
end

function addon.Get(key) return addon.FromGame(key) or Mine()[key] or 0 end

-- time played over the whole account: the game does not tell addons, so I add up the characters the book has met
function addon.Account()
    Mine()
    local total, count = 0, 0
    for _, book in pairs((db and db.characters) or {}) do
        if (book.played or 0) > 0 then total, count = total + book.played, count + 1 end
    end
    return total, count
end
function addon.Session(key) return session[key] or 0 end

function addon.Add(key, n)
    if not n or n <= 0 then return end
    local m = Mine()
    m[key] = (m[key] or 0) + n
    session[key] = (session[key] or 0) + n
end

-- true when it beats the book
function addon.Best(key, value)
    if not value or value <= 0 then return false end
    if value > (session[key] or 0) then session[key] = value end
    local m = Mine()
    if value > (m[key] or 0) then m[key] = value; return true end
    return false
end

-- a tally keeps a count for each name (zones, spells); what is shown is whichever leads
local function Bump(book, key, name, n)
    book[key] = book[key] or {}
    book[key][name] = (book[key][name] or 0) + n
end
function addon.Tally(key, name, n)
    Bump(Mine(), key, name, n or 1)
    Bump(session, key, name, n or 1)
end
function addon.Top(tally)
    local best, most = nil, 0
    for name, n in pairs(tally or {}) do
        if n > most or (n == most and best and name < best) then best, most = name, n end
    end
    return best
end

-- the words for a row: this login's when "now" is set
function addon.Value(key, how, now)
    local value
    if now then value = session[key] else value = addon.FromGame(key) or Mine()[key] end
    if how == "text" then return addon.Top(value) or "-" end
    return addon.Format(value or 0, how)
end

-- is a row shown? My tick, else the row's own start
function addon.Shown(row)
    local show = db and db.show
    if show and show[row[1]] ~= nil then return show[row[1]] end
    return not row[5]
end
function addon.SetShown(key, on)
    if not db then addon.InitDB() end
    db.show = db.show or {}
    db.show[key] = on and true or false
    if addon.Redraw then addon.Redraw() end
end

function addon.Reset()
    local k = Key()
    addon.InitDB()
    db.characters[k] = { since = time and time() or 0 }
    mine, session = db.characters[k], {}
end

--------------------------------------------------------------------------------
-- How a number reads
--------------------------------------------------------------------------------
local function Commas(n)
    local s = tostring(math.floor(n + 0.5))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (out:gsub("^,", ""))
end

function addon.Format(value, how)
    value = value or 0
    if how == "yards" then
        if value >= 1760 then return string.format("%.1f miles", value / 1760) end
        return Commas(value) .. " yards"
    elseif how == "time" then
        local s = math.floor(value)
        if s >= 86400 then return string.format("%dd %dh", math.floor(s / 86400), math.floor(s / 3600) % 24) end
        if s >= 3600 then return string.format("%dh %dm", math.floor(s / 3600), math.floor(s / 60) % 60) end
        return string.format("%dm %ds", math.floor(s / 60), s % 60)
    elseif how == "money" then
        local g, s, c = math.floor(value / 10000), math.floor(value / 100) % 100, math.floor(value) % 100
        if g > 0 then return string.format("%sg %ds %dc", Commas(g), s, c) end
        if s > 0 then return string.format("%ds %dc", s, c) end
        return c .. "c"
    end
    return Commas(value)
end

-- What I picked to brag about, by clicking it in the book
function addon.Picked(key)
    return db ~= nil and db.brag ~= nil and db.brag[key] == true
end
local MOST = 12             -- enough to show off, not enough to flood the chat
function addon.TogglePick(key)
    if not db then addon.InitDB() end
    db.brag = db.brag or {}
    if db.brag[key] then db.brag[key] = nil; return false end
    local count = 0
    for _ in pairs(db.brag) do count = count + 1 end
    if count >= MOST then addon.Print("That is " .. MOST .. " brags already. Click one again to drop it."); return false end
    db.brag[key] = true
    return true
end

-- how each number is said out loud; {s} is dropped when there is only one
local PHRASES = {
    kills = "I've landed %s killing blow{s}.", critters = "I've murdered %s critter{s}.", deaths = "I've died %s time{s}.",
    life = "I once stayed alive for %s.", bestDamage = "I did %s damage in one fight.", bestDps = "I've hit %s damage a second.",
    bestHealing = "I healed %s in one fight.", damage = "I've dealt %s damage.", healing = "I've healed %s.",
    interrupts = "I've shut %s cast{s} right up.",
    foot = "I've walked and run %s.", ridden = "I've ridden %s.", swum = "I swam %s.", flights = "I've taken %s flight{s}.",
    airtime = "I've spent %s in the air.", jumps = "I've jumped %s time{s}.", hearths = "I've hearthed home %s time{s}.",
    earned = "I've earned %s.", spent = "I've blown %s.", richest = "At my richest I had %s.", bestPay = "My best payday was %s.",
    rares = "I've looted %s blue{s}.", epics = "I've looted %s purple{s}.",
    quests = "I've handed in %s quest{s}.", fish = "I've reeled in %s catch{es}.", levels = "I've gained %s level{s}.",
    played = "I've played for %s.",
    perfect = "Perfect 100s I've rolled: %s.", falls = "I've fallen to my death %s time{s}.",
    ones = "I've rolled a 1 %s time{s}.", drowned = "I've drowned %s time{s}.", deathZone = "My favourite place to die is %s.",
    afk = "I've been AFK for %s.", deadTime = "I've spent %s being dead.", repairs = "I've paid %s in repairs.",
    duelsWon = "I've won %s duel{s}.", duelsLost = "I've lost %s duel{s}.", groups = "I've joined %s group{s}.",
    dungeons = "I've walked into %s dungeon{s}.", raised = "I've been raised from the dead %s time{s}.",
    summoned = "I've been summoned %s time{s}.", lols = "I've said lol %s time{s}.", emotes = "I've emoted %s time{s}.",
    dances = "I've danced %s time{s}.",
    meals = "I've eaten %s meal{s}.", drinks = "I've sat down for %s drink{s}.", potions = "I've chugged %s potion{s}.",
    bandages = "I've used %s bandage{s}.", resting = "I've lounged in inns and cities for %s.",
    spell = "My favourite button is %s.", longFlight = "My longest flight took %s.", zone = "I practically live in %s.",
    herbs = "I've picked %s herb{s}.", ore = "I've mined %s vein{s}.", skins = "I've skinned %s hide{s}.",
    crafted = "I've crafted %s thing{s}.", cooked = "I've cooked up %s snack{s}.", rollsWon = "I've won %s loot roll{s}.",
    greys = "I've sold %s piece{s} of grey junk.", greyGold = "Grey junk has made me %s.",
    questMoney = "Quests have paid me %s.", vendorMoney = "Vendors have paid me %s.", mailMoney = "The mail has brought me %s.",
}
-- the raid icon a brag starts with, where one suits it. The game draws {rt1} to {rt8} in chat in any language
local STAR, COIN, GEM, CROSS, SKULL = "{rt1}", "{rt2}", "{rt3}", "{rt7}", "{rt8}"
local ICONS = {
    kills = SKULL, critters = SKULL, bestDamage = SKULL, bestDps = SKULL,
    deaths = CROSS, falls = CROSS, drowned = CROSS, deathZone = CROSS, deadTime = CROSS, duelsLost = CROSS,
    perfect = STAR, duelsWon = STAR, life = STAR,
    earned = COIN, spent = COIN, richest = COIN, bestPay = COIN, repairs = COIN, greyGold = COIN,
    questMoney = COIN, vendorMoney = COIN, mailMoney = COIN,
    rares = GEM, epics = GEM,
}
-- with nothing picked, the first few of these that have anything to say
local USUAL = { "falls", "perfect", "kills", "duelsWon", "bestDamage", "foot", "jumps", "earned", "quests", "deaths", "epics" }
local HANDFUL = 5

-- one row as a sentence; nil when there is nothing to say yet
local function Sentence(row)
    local key, how = row[1], row[3]
    if how ~= "text" and (addon.Get(key) or 0) == 0 then return nil end
    local value = addon.Value(key, how)
    if value == "-" then return nil end
    local words = PHRASES[key] or (row[2] .. ": %s.")
    local one = how ~= "text" and addon.Get(key) == 1
    words = words:gsub("{(%a+)}", function(ending) return one and "" or ending end)
    words = words:gsub("%%s", function() return value end)
    return ICONS[key] and (ICONS[key] .. " " .. words) or words
end

addon.Sentence = Sentence
function addon.Since() return Mine().since end

-- the lines worth saying out loud: what I picked, or a handful when I have picked nothing
function addon.Highlights()
    local byKey, chosen, any = {}, {}, false
    for _, page in ipairs(addon.PAGES) do
        for _, row in ipairs(page[2]) do
            byKey[row[1]] = row
            if addon.Picked(row[1]) and addon.Shown(row) then
                any = true
                chosen[#chosen + 1] = Sentence(row)
            end
        end
    end
    if not any then
        for _, key in ipairs(USUAL) do
            local row = byKey[key]
            if row and addon.Shown(row) and #chosen < HANDFUL then chosen[#chosen + 1] = Sentence(row) end
        end
    end
    if #chosen == 0 then return {} end
    chosen[#chosen + 1] = "Beat that."
    -- as few chat messages as they fit in
    local lines, line = {}, "My Brag Book:"
    for _, part in ipairs(chosen) do
        if #line + #part + 1 > 240 then lines[#lines + 1] = line; line = part
        else line = line .. " " .. part end
    end
    lines[#lines + 1] = line
    return lines
end
local CHANNELS = { say = "SAY", party = "PARTY", raid = "RAID", guild = "GUILD" }
function addon.Brag(where)
    local channel = CHANNELS[where or ""]
    if not channel then return end
    local lines = addon.Highlights()
    if #lines == 0 then addon.Print("Nothing to brag about yet. Go and do something."); return end
    for _, line in ipairs(lines) do
        if C_ChatInfo and C_ChatInfo.SendChatMessage then C_ChatInfo.SendChatMessage(line, channel)
        elseif SendChatMessage then SendChatMessage(line, channel) end
    end
end

--------------------------------------------------------------------------------
-- Counting
--------------------------------------------------------------------------------
local lastDeath          -- seconds played when I last died, kept in the book as aliveSince

local function Alive()
    local m = Mine()
    m.aliveSince = m.aliveSince or (m.played or 0)
    addon.Best("life", (m.played or 0) - m.aliveSince)
end

-- once a second or so: distance by my speed, time played, time in the air
-- levels need no counting from the day of install: my level says how many I have gained
function addon.Levels()
    local level = UnitLevel and Plain(UnitLevel("player"), "number")
    if level and level > 1 then Mine().levels = level - 1 end
end

-- time played: the game knows it from the character's first day, so I ask it rather than count from my own
function addon.Played(total)
    total = Plain(total, "number")
    if not total or total <= 0 then return end
    local m = Mine()
    -- the life I am timing moves along with the clock, or the jump would look like one very long life
    if m.aliveSince then m.aliveSince = m.aliveSince + (total - (m.played or 0)) end
    m.played = total
end

-- ask, without the answer being written into chat
local quiet = {}
local function Unquiet()
    for _, chat in ipairs(quiet) do chat:RegisterEvent("TIME_PLAYED_MSG") end
    quiet = {}
end
function addon.AskPlayed()
    if not RequestTimePlayed then return end
    for i = 1, _G.NUM_CHAT_WINDOWS or 10 do
        local chat = _G["ChatFrame" .. i]
        if chat and chat.IsEventRegistered and chat:IsEventRegistered("TIME_PLAYED_MSG") then
            chat:UnregisterEvent("TIME_PLAYED_MSG")
            quiet[#quiet + 1] = chat
        end
    end
    RequestTimePlayed()
    -- chat listens again in a moment, so /played still answers me
    if C_Timer then C_Timer.After(3, Unquiet) else Unquiet() end
end

function addon.Tick(elapsed)    addon.Levels()
    addon.Add("played", elapsed)    if UnitOnTaxi and UnitOnTaxi("player") then
        addon.Add("airtime", elapsed)
    else
        local speed = GetUnitSpeed and Plain(GetUnitSpeed("player"), "number") or 0
        if speed > 0 then
            local key = (IsSwimming and IsSwimming() and "swum") or (IsMounted and IsMounted() and "ridden") or "foot"
            addon.Add(key, speed * elapsed)
        end
    end
    if not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then Alive() end
end

local money
function addon.Money(now)
    if not now or Secret(now) then return end
    if money then
        local change = now - money
        if change > 0 then addon.Add("earned", change); addon.Best("bestPay", change)
        else addon.Add("spent", -change) end
    end
    money = now
    addon.Best("richest", now)
end

-- what my line in the damage meter says about the fight that just ended
local function MyRow(kind)
    local DM = _G.C_DamageMeter
    local types, sessions = Enum and Enum.DamageMeterType, Enum and Enum.DamageMeterSessionType
    if not (DM and DM.GetCombatSessionFromType and types and sessions and types[kind]) then return nil end
    local ok, s = pcall(DM.GetCombatSessionFromType, sessions.Current, types[kind])
    if not ok or type(s) ~= "table" then return nil end
    local guid = UnitGUID("player")
    for _, row in ipairs(s.combatSources or {}) do
        local me = row.isLocalPlayer
        if me == nil or Secret(me) then me = Plain(row.sourceGUID, "string") == guid end
        if me then return Plain(row.totalAmount, "number"), Plain(row.amountPerSecond, "number") end
    end
end

local function Record(key, value, words)
    local before = addon.Get(key)
    if addon.Best(key, value) and before > 0 then addon.Print("New record! " .. words .. ": " .. addon.Format(value)) end
end

function addon.FightOver()
    local damage, dps = MyRow("DamageDone")
    if damage then addon.Add("damage", damage); Record("bestDamage", damage, "most damage in a fight") end
    if dps and damage and damage > 0 then Record("bestDps", math.floor(dps), "best damage per second") end
    local healing = MyRow("HealingDone")
    if healing then addon.Add("healing", healing); Record("bestHealing", healing, "most healing in a fight") end
    local interrupts = MyRow("Interrupts")
    if interrupts then addon.Add("interrupts", interrupts) end
end

function addon.Killed(attacker, target)
    attacker, target = Plain(attacker, "string"), Plain(target, "string")
    if not attacker or (attacker ~= UnitGUID("player") and attacker ~= UnitGUID("pet")) then return end
    local critter
    for _, unit in ipairs({ "target", "mouseover" }) do
        if target and Plain(UnitGUID(unit), "string") == target and UnitCreatureType then
            critter = Plain(UnitCreatureType(unit), "string") == (_G.BRAGBOOK_CRITTER or "Critter")
            break
        end
    end
    addon.Add(critter and "critters" or "kills", 1)
end

-- only what I loot myself: the chat line says "You receive loot"
function addon.Looted(message)
    message = Plain(message, "string")
    if not message then return end
    local mineFormat = (_G.LOOT_ITEM_SELF or "You receive loot: %s."):match("^(.-)%%s")
    if not mineFormat or message:sub(1, #mineFormat) ~= mineFormat then return end
    local id = message:match("item:(%d+)")
    if not id then return end
    local quality = C_Item and C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(tonumber(id))
    if not quality and GetItemInfo then quality = select(3, GetItemInfo(tonumber(id))) end
    if quality == 3 then addon.Add("rares", 1) elseif quality == 4 then addon.Add("epics", 1) end
end

local HEARTH = { [8690] = true }
local events = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_MONEY", "PLAYER_DEAD", "PLAYER_REGEN_ENABLED", "PARTY_KILL", "CHAT_MSG_LOOT",
                     "QUEST_TURNED_IN", "PLAYER_LEVEL_UP", "TIME_PLAYED_MSG", "UNIT_SPELLCAST_SUCCEEDED", "LOOT_OPENED" }) do
    pcall(events.RegisterEvent, events, e)
end
events:SetScript("OnEvent", function(_, event, a, b, c)
    if event == "PLAYER_LOGIN" then
        addon.InitDB()
        if GetMoney then addon.Money(GetMoney()) end
        if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(1, function() addon.Tick(1) end) end
        if C_Timer then C_Timer.After(5, function() pcall(addon.AskPlayed) end) end
    elseif event == "TIME_PLAYED_MSG" then addon.Played(a)
    elseif event == "PLAYER_MONEY" then addon.Money(GetMoney())
    elseif event == "PLAYER_DEAD" then
        Alive()
        addon.Add("deaths", 1)
        Mine().aliveSince = Mine().played or 0
    elseif event == "PLAYER_REGEN_ENABLED" then
        if C_Timer then C_Timer.After(1.5, function() pcall(addon.FightOver) end) end
    elseif event == "PARTY_KILL" then addon.Killed(a, b)
    elseif event == "CHAT_MSG_LOOT" then addon.Looted(a)
    elseif event == "QUEST_TURNED_IN" then addon.Add("quests", 1)
    elseif event == "PLAYER_LEVEL_UP" then addon.Add("levels", 1)
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if a == "player" and Plain(c, "number") and HEARTH[c] then addon.Add("hearths", 1) end
    elseif event == "LOOT_OPENED" then
        if IsFishingLoot and IsFishingLoot() then addon.Add("fish", 1) end
    end
end)

if hooksecurefunc then
    if _G.JumpOrAscendStart then
        hooksecurefunc("JumpOrAscendStart", function()
            if not (IsFalling and IsFalling()) and not (IsSwimming and IsSwimming()) and not (IsFlying and IsFlying()) then addon.Add("jumps", 1) end
        end)
    end
    if _G.TakeTaxiNode then hooksecurefunc("TakeTaxiNode", function() addon.Add("flights", 1) end) end
end

local function Command(msg)
    local cmd, rest = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if cmd == "" then
        if addon.Toggle then addon.Toggle() end
    elseif CHANNELS[cmd] then addon.Brag(cmd)
    elseif cmd == "reset" and rest == "yes" then
        addon.Reset()
        addon.Print("The book is empty again.")
    elseif cmd == "reset" then addon.Print("This empties the book for this character. Type /brag reset yes to do it.")
    else addon.Print("/brag opens the book. Also: /brag say|party|raid|guild, /brag reset") end
end
addon.Command = Command

SLASH_BRAGBOOK1 = "/brag"
SLASH_BRAGBOOK2 = "/bragbook"
if SlashCmdList then SlashCmdList["BRAGBOOK"] = Command end
