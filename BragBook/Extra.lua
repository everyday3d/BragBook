-- The rest of the book. Everything is counted from the start; most of it is only shown once ticked in the options,
-- so a page turned on later already has its history. Things known by spell name are read from an English game.
local ADDON, ns = ...
local addon = ns.addon

local function Secret(v) return _G.issecretvalue and _G.issecretvalue(v) or false end
local function Plain(v, kind) if v == nil or Secret(v) or type(v) ~= kind then return nil end return v end

-- rows: key, words, how it reads, best, off until ticked
local function Page(title, rows) addon.PAGES[#addon.PAGES + 1] = { title, rows } end
Page("Embarrassing", {
    { "perfect", "Perfect 100 rolls" },
    { "falls", "Deaths by falling" },
    { "ones", "Rolls of 1", nil, false, true },
    { "drowned", "Deaths by drowning", nil, false, true },
    { "deathZone", "Favourite place to die", "text", false, true },
    { "afk", "Time spent away (AFK)", "time", false, true },
    { "deadTime", "Time spent dead", "time", false, true },
    { "repairs", "Repair bills paid", "money", false, true },
})
Page("Social", {
    { "duelsWon", "Duels won" },
    { "duelsLost", "Duels lost", nil, false, true },
    { "groups", "Groups joined", nil, false, true },
    { "dungeons", "Dungeons entered", nil, false, true },
    { "raised", "Resurrections accepted", nil, false, true },
    { "summoned", "Summons accepted", nil, false, true },
    { "lols", "Times I said lol", nil, false, true },
    { "emotes", "Emotes", nil, false, true },
    { "dances", "Dances", nil, false, true },
})
Page("Habits", {
    { "meals", "Meals eaten", nil, false, true },
    { "drinks", "Drinks", nil, false, true },
    { "potions", "Potions", nil, false, true },
    { "bandages", "Bandages", nil, false, true },
    { "resting", "Time in inns and cities", "time", false, true },
    { "spell", "Most used spell", "text", false, true },
    { "longFlight", "Longest flight", "time", true, true },
    { "zone", "Favourite zone", "text", false, true },
})
Page("Work", {
    { "herbs", "Herbs picked", nil, false, true },
    { "ore", "Veins mined", nil, false, true },
    { "skins", "Hides skinned", nil, false, true },
    { "crafted", "Things crafted", nil, false, true },
    { "cooked", "Food and drink made", nil, false, true },
    { "rollsWon", "Loot rolls won", nil, false, true },
    { "greys", "Grey junk sold", nil, false, true },
    { "greyGold", "Gold from grey junk", "money", false, true },
    { "questMoney", "Gold from quests", "money", false, true },
    { "vendorMoney", "Gold from vendors", "money", false, true },
    { "mailMoney", "Gold from mail and auctions", "money", false, true },
})

local function Name() return UnitName("player") end

local function Zone()
    local z = GetZoneText and Plain(GetZoneText(), "string")
    return z ~= "" and z or nil
end

--------------------------------------------------------------------------------
-- Once a second, and the watch kept for falling
--------------------------------------------------------------------------------
local fellAt, breathing, flight = -100, false, 0
function addon.Falling() if IsFalling and IsFalling() then fellAt = GetTime() end end

local tick = addon.Tick
function addon.Tick(elapsed)
    tick(elapsed)
    if UnitIsAFK then
        local away = UnitIsAFK("player")
        if not Secret(away) and away then addon.Add("afk", elapsed) end
    end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then addon.Add("deadTime", elapsed) end
    if IsResting and IsResting() then addon.Add("resting", elapsed) end
    if UnitOnTaxi and UnitOnTaxi("player") then
        flight = flight + elapsed
        addon.Best("longFlight", flight)
    else
        flight = 0
    end
    local zone = Zone()
    if zone then addon.Tally("zone", zone, elapsed) end
end

function addon.Died()
    if breathing and IsSwimming and IsSwimming() then addon.Add("drowned", 1)
    elseif GetTime() - fellAt < 1.5 then addon.Add("falls", 1) end
    local zone = Zone()
    if zone then addon.Tally("deathZone", zone, 1) end
end

--------------------------------------------------------------------------------
-- Money: what it was for, by what was open when it moved
--------------------------------------------------------------------------------
local repairAt, last = -100, nil
local function Open(frame) return frame and frame.IsShown and frame:IsShown() end

local moneyWas = addon.Money
function addon.Money(now)
    if now and not Secret(now) then
        local change = last and (now - last) or 0
        if change < 0 and GetTime() - repairAt < 2 then addon.Add("repairs", -change); repairAt = -100
        elseif change > 0 and Open(_G.MerchantFrame) then addon.Add("vendorMoney", change)
        elseif change > 0 and Open(_G.MailFrame) then addon.Add("mailMoney", change) end
        last = now
    end
    moneyWas(now)
end

--------------------------------------------------------------------------------
-- What I cast, say in the chat log, and click
--------------------------------------------------------------------------------
local BY_SPELL = { Food = "meals", Drink = "drinks", ["First Aid"] = "bandages", ["Herb Gathering"] = "herbs",
                   Herbalism = "herbs", Mining = "ore", Skinning = "skins" }
local lastCast, lastCastAt
function addon.Cast(name)
    name = Plain(name, "string")
    if not name then return end
    -- a channelled cast is told twice: count it once
    if name == lastCast and GetTime() - lastCastAt < 1 then return end
    lastCast, lastCastAt = name, GetTime()
    local key = BY_SPELL[name]
    if not key and (name:find("Potion") or name == "Restore Mana" or name == "Restore Health") then key = "potions" end
    if key then addon.Add(key, 1) else addon.Tally("spell", name, 1) end
end

-- a game message format turned into a pattern; the captures come back in the order of the numbered holes
local function Match(message, format)
    if not format then return nil end
    local order = {}
    local pattern = format:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%(%d?)%%?%$?([sd])", function(n, kind)
        order[#order + 1] = tonumber(n) or (#order + 1)
        return kind == "d" and "(%d+)" or "(.-)"
    end)
    local found = { message:match("^" .. pattern .. "$") }
    if #found == 0 then return nil end
    local out = {}
    for i, value in ipairs(found) do out[order[i]] = value end
    return out
end
addon.Match = Match

function addon.System(message)
    message = Plain(message, "string")
    if not message then return end
    local me = Name()
    local roll = Match(message, _G.RANDOM_ROLL_RESULT or "%s rolls %d (%d-%d)")
    if roll then
        if roll[1] == me and roll[4] == "100" then
            if roll[2] == "100" then addon.Add("perfect", 1) elseif roll[2] == "1" then addon.Add("ones", 1) end
        end
        return
    end
    -- %1$s is the winner in both of these
    local duel = Match(message, _G.DUEL_WINNER_KNOCKOUT or "%1$s has defeated %2$s in a duel")
        or Match(message, _G.DUEL_WINNER_RETREAT or "%2$s has fled from %1$s in a duel")
    if duel then
        if duel[1] == me then addon.Add("duelsWon", 1) elseif duel[2] == me then addon.Add("duelsLost", 1) end
    end
end

local function Quality(id)
    local quality = C_Item and C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(id)
    if not quality and GetItemInfo then quality = select(3, GetItemInfo(id)) end
    return quality
end

function addon.LootLine(message)
    message = Plain(message, "string")
    if not message then return end
    local made = (_G.LOOT_ITEM_CREATED_SELF or "You create: %s."):match("^(.-)%%s")
    local won = (_G.LOOT_ROLL_YOU_WON or "You won: %s"):match("^(.-)%%s")
    local id = tonumber(message:match("item:(%d+)"))
    if won and won ~= "" and message:sub(1, #won) == won then addon.Add("rollsWon", 1)
    elseif made and made ~= "" and message:sub(1, #made) == made then
        addon.Add("crafted", 1)
        local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
        if id and instant then
            local class, sub = select(6, instant(id))
            if class == 0 and sub == 5 then addon.Add("cooked", 1) end
        end
    end
end

function addon.Said(message)
    message = Plain(message, "string")
    if message and (" " .. message:lower() .. " "):find("%Wlo+l%W") then addon.Add("lols", 1) end
end

-- using a bag slot while a vendor is open sells what is in it
function addon.Used(bag, slot)
    if not Open(_G.MerchantFrame) then return end
    local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
    if not (info and info.itemID) or Quality(info.itemID) ~= 0 then return end
    local price = GetItemInfo and select(11, GetItemInfo(info.itemID))
    if not price or Secret(price) or price <= 0 then return end
    addon.Add("greys", info.stackCount or 1)
    addon.Add("greyGold", price * (info.stackCount or 1))
end

--------------------------------------------------------------------------------
-- Listening
--------------------------------------------------------------------------------
local inGroup, inside
local function Where()
    local is, kind = false, nil
    if IsInInstance then is, kind = IsInInstance() end
    local dungeon = is and (kind == "party" or kind == "raid") or false
    if dungeon and inside == false then addon.Add("dungeons", 1) end
    inside = dungeon
end

local function Grouped()
    local now = IsInGroup and IsInGroup() and true or false
    if now and inGroup == false then addon.Add("groups", 1) end
    inGroup = now
end

local events = CreateFrame("Frame")
for _, e in ipairs({ "CHAT_MSG_SYSTEM", "CHAT_MSG_LOOT", "PLAYER_DEAD", "QUEST_TURNED_IN", "PLAYER_ENTERING_WORLD",
                     "GROUP_ROSTER_UPDATE", "MIRROR_TIMER_START", "MIRROR_TIMER_STOP", "UNIT_SPELLCAST_SUCCEEDED",
                     "UNIT_SPELLCAST_CHANNEL_START" }) do
    pcall(events.RegisterEvent, events, e)
end
events:SetScript("OnEvent", function(_, event, a, b, c)
    if event == "CHAT_MSG_SYSTEM" then addon.System(a)
    elseif event == "CHAT_MSG_LOOT" then addon.LootLine(a)
    elseif event == "PLAYER_DEAD" then addon.Died()
    elseif event == "QUEST_TURNED_IN" then addon.Add("questMoney", Plain(c, "number"))
    elseif event == "PLAYER_ENTERING_WORLD" then Where(); Grouped()
    elseif event == "GROUP_ROSTER_UPDATE" then Grouped()
    elseif event == "MIRROR_TIMER_START" then if a == "BREATH" then breathing = true end
    elseif event == "MIRROR_TIMER_STOP" then if a == "BREATH" then breathing = false end
    elseif a == "player" and Plain(c, "number") then
        local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(c)) or (GetSpellInfo and GetSpellInfo(c))
        addon.Cast(name)
    end
end)
events:SetScript("OnUpdate", function() addon.Falling() end)

if hooksecurefunc then
    local function Hook(name, fn, holder)
        if holder then
            if holder[name] then hooksecurefunc(holder, name, fn) end
        elseif _G[name] then hooksecurefunc(name, fn) end
    end
    Hook("RepairAllItems", function(guild) if not guild then repairAt = GetTime() end end)
    Hook("AcceptResurrect", function() addon.Add("raised", 1) end)
    Hook("ConfirmSummon", function() addon.Add("summoned", 1) end)
    if C_SummonInfo then Hook("ConfirmSummon", function() addon.Add("summoned", 1) end, C_SummonInfo) end
    Hook("DoEmote", function(token)
        addon.Add("emotes", 1)
        if type(token) == "string" and token:upper() == "DANCE" then addon.Add("dances", 1) end
    end)
    if C_ChatInfo and C_ChatInfo.SendChatMessage then Hook("SendChatMessage", function(m) addon.Said(m) end, C_ChatInfo)
    else Hook("SendChatMessage", function(m) addon.Said(m) end) end
    if C_Container and C_Container.UseContainerItem then Hook("UseContainerItem", function(bag, slot) addon.Used(bag, slot) end, C_Container)
    else Hook("UseContainerItem", function(bag, slot) addon.Used(bag, slot) end) end
end
