-- The book: a dark window with one big headline number, chapters as pills, and a card for each number. Click a
-- card to brag about it.
local ADDON, ns = ...
local addon = ns.addon

local WIDTH, PAD, TOP = 480, 18, 170
local CARD_W, CARD_H, GAP = 142, 76, 9
local ACCENT, ON_ACCENT = { 0.20, 0.84, 0.75 }, { 0.02, 0.14, 0.12 }
local INK, FADED = { 0.95, 0.96, 0.98 }, { 0.55, 0.58, 0.65 }
local GROUND, CARD = { 0.043, 0.059, 0.086, 0.98 }, { 0.082, 0.106, 0.149, 1 }
local MEDIA = "Interface\\AddOns\\BragBook\\media\\"
local PLAIN = "Fonts\\FRIZQT__.TTF"
local CORNERS = { { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 }, { "BOTTOMRIGHT", 1, 0, 1, 0 } }
local TAB_NAMES = { ["Getting about"] = "Travel", Embarrassing = "Shame" }

-- the game's own pictures, one for each number
local ICONS = {
    kills = "INV_Sword_04", critters = "Ability_Hunter_BeastCall", deaths = "INV_Misc_Bone_HumanSkull_01",
    life = "INV_Misc_PocketWatch_01", bestDamage = "Ability_Warrior_SavageBlow", bestDps = "Spell_Nature_Lightning",
    bestHealing = "Spell_Holy_Heal", damage = "Ability_DualWield", healing = "Spell_Holy_FlashHeal", interrupts = "Ability_Kick",
    foot = "INV_Boots_05", ridden = "Ability_Mount_RidingHorse", swum = "Ability_Druid_AquaticForm", flights = "INV_Feather_01",
    airtime = "INV_Feather_02", jumps = "Ability_Rogue_Sprint", hearths = "INV_Misc_Rune_01",
    earned = "INV_Misc_Coin_01", spent = "INV_Misc_Coin_05", richest = "INV_Misc_Coin_02", bestPay = "INV_Misc_Bag_10",
    rares = "INV_Misc_Gem_Sapphire_02", epics = "INV_Misc_Gem_Amethyst_02",
    quests = "INV_Misc_Note_01", fish = "INV_Misc_Fish_02", levels = "Spell_ChargePositive", played = "INV_Misc_PocketWatch_02",
    perfect = "INV_Misc_Dice_01", falls = "Spell_Magic_FeatherFall", duelsWon = "INV_BannerPVP_02",
    meals = "INV_Misc_Food_14", drinks = "INV_Drink_07", potions = "INV_Potion_51",
}

local frame, who, account, hero, heroWords, chosen
local tabs, cards, switches, brags = {}, {}, {}, {}
local lettering = {}          -- every string in my own font
local today = false          -- showing this login rather than all time

local function Text(parent, font, x, y, words, r, g, b)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetText(words)
    if r then fs:SetTextColor(r, g, b) end
    return fs
end

-- my own lettering (Inter), and the game's if that will not load
local function Face(fs, size, bold)
    if not fs:SetFont(MEDIA .. (bold and "Inter-SemiBold.ttf" or "Inter-Regular.ttf"), size, "") then fs:SetFont(PLAIN, size, "") end
end

local function Words(parent, size, color, bold)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    Face(fs, size, bold)
    fs:SetTextColor(color[1], color[2], color[3])
    lettering[#lettering + 1] = fs
    return fs
end

-- The game reads a font file the first time it is wanted, and a string written before then can stay blank: its
-- words are all there but never drawn. So ask for both files as I load, and write each string afresh on a redraw
local early = CreateFrame("Frame", nil, UIParent)
for _, bold in ipairs({ false, true }) do
    local fs = early:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    Face(fs, 12, bold)
    fs:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT", 0, 0)          -- off the screen
    fs:SetText("Brag Book")
end

local function Rewrite()
    for _, fs in ipairs(lettering) do
        local words = fs:GetText()
        if words then fs:SetText(""); fs:SetText(words) end
    end
end

local function Tint(texture, color, alpha)
    texture:SetVertexColor(color[1], color[2], color[3], alpha or color[4] or 1)
end

-- a rounded shape: three bands and four corners. Returns how to repaint it
local function Round(f, radius, color, layer)
    local flat, curved = {}, {}
    local function Band(a, ax, ay, b, bx, by, height)
        local t = f:CreateTexture(nil, layer or "BACKGROUND")
        t:SetPoint(a, ax, ay); t:SetPoint(b, bx, by)
        if height then t:SetHeight(height) end
        flat[#flat + 1] = t
    end
    Band("TOPLEFT", 0, -radius, "BOTTOMRIGHT", 0, radius)
    Band("TOPLEFT", radius, 0, "TOPRIGHT", -radius, 0, radius)
    Band("BOTTOMLEFT", radius, 0, "BOTTOMRIGHT", -radius, 0, radius)
    for _, spot in ipairs(CORNERS) do
        local t = f:CreateTexture(nil, layer or "BACKGROUND")
        t:SetTexture(MEDIA .. "corner")
        t:SetTexCoord(spot[2], spot[3], spot[4], spot[5])
        t:SetSize(radius, radius)
        t:SetPoint(spot[1])
        curved[#curved + 1] = t
    end
    local function Paint(c)
        for _, t in ipairs(flat) do t:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
        for _, t in ipairs(curved) do Tint(t, c) end
    end
    Paint(color)
    return Paint
end

-- the outline of a picked card
local function Outline(f, radius)
    local all = {}
    local function Line(a, ax, ay, b, bx, by)
        local t = f:CreateTexture(nil, "BORDER")
        t:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        t:SetPoint(a, ax, ay); t:SetPoint(b, bx, by)
        all[#all + 1] = t
        return t
    end
    Line("TOPLEFT", radius, 0, "TOPRIGHT", -radius, 0):SetHeight(1.5)
    Line("BOTTOMLEFT", radius, 0, "BOTTOMRIGHT", -radius, 0):SetHeight(1.5)
    Line("TOPLEFT", 0, -radius, "BOTTOMLEFT", 0, radius):SetWidth(1.5)
    Line("TOPRIGHT", 0, -radius, "BOTTOMRIGHT", 0, radius):SetWidth(1.5)
    for _, spot in ipairs(CORNERS) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetTexture(MEDIA .. "rim")
        t:SetTexCoord(spot[2], spot[3], spot[4], spot[5])
        t:SetSize(radius, radius)
        t:SetPoint(spot[1])
        Tint(t, ACCENT, 1)
        all[#all + 1] = t
    end
    return function(on) for _, t in ipairs(all) do if on then t:Show() else t:Hide() end end end
end

local function Pill(parent, words, width, height, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height)
    b.paint = Round(b, height / 2, CARD)
    b.label = Words(b, 12, INK, true)
    b.label:SetPoint("CENTER")
    b.label:SetText(words)
    b.light = function(on)
        b.paint(on and ACCENT or CARD)
        local c = on and ON_ACCENT or INK
        b.label:SetTextColor(c[1], c[2], c[3])
    end
    b:SetScript("OnClick", onClick)
    return b
end

-- in the window money wears real coins; chat cannot send pictures, so brags keep the letters
local COINS = { g = "Gold", s = "Silver", c = "Copper" }
-- names too long for a card
local SHORT = { bestDps = "Best per second", mailMoney = "Gold from mail" }

local function Coins(words)
    return (words:gsub("(%d)([gsc])", function(digit, coin)
        return digit .. "|TInterface\\MoneyFrame\\UI-" .. COINS[coin] .. "Icon:0|t"
    end))
end
function addon.Shows(key, how)
    local words = addon.Value(key, how, today)
    if how ~= "money" then return words end
    return Coins(words)
end

-- the chapters that have anything ticked, and the ticked rows of each
local function Chapters()
    local out = {}
    for _, page in ipairs(addon.PAGES) do
        local list = {}
        for _, row in ipairs(page[2]) do if addon.Shown(row) then list[#list + 1] = row end end
        if #list > 0 then out[#out + 1] = { name = page[1], title = TAB_NAMES[page[1]] or page[1], rows = list } end
    end
    return out
end

-- the headline: the first number I picked to brag about, else my killing blows
local function Headline()
    local first
    for _, page in ipairs(addon.PAGES) do
        for _, row in ipairs(page[2]) do
            if addon.Picked(row[1]) then return row end
            if row[1] == "kills" then first = row end
        end
    end
    return first
end

-- what each number is, for the card under the mouse
local ABOUT = {
    kills = "Enemies you finished off.", critters = "Harmless little animals you killed.", deaths = "Every time you hit the floor.",
    life = "Your longest stretch without dying.", bestDamage = "Your biggest total for one fight, from the game's damage meter.",
    bestDps = "Your fastest damage in one fight.", bestHealing = "Your biggest healing total for one fight.",
    damage = "All the damage you have done, fight by fight.", healing = "All the healing you have done, fight by fight.",
    interrupts = "Enemy casts you stopped.",
    foot = "Distance on your own two feet.", ridden = "Distance on a mount.", swum = "Distance in the water.",
    flights = "Flight paths you have taken.", airtime = "Time spent on flight paths.", jumps = "Every hop, needed or not.",
    hearths = "Times you used your hearthstone.",
    earned = "All the money that has come your way.", spent = "All the money that has left your bags.",
    richest = "The most money you have held at once.", bestPay = "The most money you got in one go.",
    rares = "Blue items you looted.", epics = "Purple items you looted.",
    quests = "Quests you have finished.", fish = "Everything that came up on your fishing line.",
    levels = "Levels since level 1.", played = "Time played on this character.",
    perfect = "Times you rolled 100 out of 100.", falls = "Times the ground won.", ones = "Times you rolled 1 out of 100.",
    drowned = "Times you ran out of breath.", deathZone = "Where you have died the most.", afk = "Time marked away from keyboard.",
    deadTime = "Time spent dead or running back.", repairs = "Money paid to fix your gear.",
    duelsWon = "Duels you have won.", duelsLost = "Duels you have lost.", groups = "Groups you have been part of.",
    dungeons = "Times you walked into a dungeon.", raised = "Resurrections you accepted.", summoned = "Summons you accepted.",
    lols = "Times you typed lol.", emotes = "Emotes you have used.", dances = "Times you danced.",
    meals = "Times you sat down to eat.", drinks = "Times you sat down to drink.", potions = "Potions you have used.",
    bandages = "Bandages you have used.", resting = "Time spent resting in inns and cities.",
    spell = "The spell you cast the most.", longFlight = "Your longest single flight.", zone = "Where you spend the most time.",
    herbs = "Herbs you have gathered.", ore = "Veins you have mined.", skins = "Hides you have skinned.",
    crafted = "Things you have made.", cooked = "Food and drink you have made.", rollsWon = "Loot rolls you have won.",
    greys = "Grey items you have sold.", greyGold = "Money made from grey items.", questMoney = "Money paid out by quests.",
    vendorMoney = "Money paid out by vendors.", mailMoney = "Money that came out of the mailbox.",
}

local function Drawn(line)
    return (line:gsub("{rt(%d)}", "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%1:0|t"))
end

-- where the all time number comes from, so nobody has to guess
local function Source(row)
    local key = row[1]
    if addon.FromGame(key) then return "All time is the game's own total." end
    if key == "played" then return "All time is the game's own time played." end
    if key == "levels" then return "Worked out from your level." end
    local since = addon.Since()
    local from = (date and since and since > 0) and (" since " .. date("%b %d, %Y", since)) or ""
    return "Counted by Brag Book" .. from .. "."
end

function addon.About(owner, row)
    local tip = _G.GameTooltip
    if not (tip and row) then return end
    local key, how = row[1], row[3]
    local function Read(now)
        local words = addon.Value(key, how, now)
        return how == "money" and Coins(words) or words
    end
    tip:SetOwner(owner, "ANCHOR_RIGHT")
    tip:AddLine(row[2], ACCENT[1], ACCENT[2], ACCENT[3])
    if ABOUT[key] then tip:AddLine(ABOUT[key], 0.75, 0.78, 0.85, true) end
    tip:AddLine(" ")
    tip:AddDoubleLine("All time", Read(false), 0.6, 0.63, 0.7, 1, 1, 1)
    tip:AddDoubleLine("This login", Read(true), 0.6, 0.63, 0.7, 1, 1, 1)
    tip:AddLine(Source(row), 0.6, 0.63, 0.7, true)
    local line = addon.Sentence(row)
    if line then
        tip:AddLine(" ")
        tip:AddLine("Bragged as: " .. Drawn(line), 1, 1, 1, true)
    end
    tip:AddLine(addon.Picked(key) and "Picked. Click to drop it." or "Click to brag about it.", ACCENT[1], ACCENT[2], ACCENT[3])
    tip:Show()
end

local function Card(i)    local c = cards[i]
    if c then return c end
    c = CreateFrame("Button", nil, frame)
    c:SetSize(CARD_W, CARD_H)
    local column, line = (i - 1) % 3, math.floor((i - 1) / 3)
    c:SetPoint("TOPLEFT", PAD + column * (CARD_W + GAP), -TOP - line * (CARD_H + GAP))
    Round(c, 12, CARD)
    c.outline = Outline(c, 12)
    local glow = c:CreateTexture(nil, "HIGHLIGHT")
    glow:SetColorTexture(1, 1, 1, 0.04)
    glow:SetPoint("TOPLEFT", 4, -4); glow:SetPoint("BOTTOMRIGHT", -4, 4)
    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetSize(18, 18)
    c.icon:SetPoint("TOPLEFT", 12, -10)
    c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)          -- without the game's square frame
    c.value = Words(c, 19, INK, true); c.value:SetPoint("TOPLEFT", 12, -32)
    c.name = Words(c, 10, FADED); c.name:SetPoint("TOPLEFT", 12, -58)
    c.name:SetWidth(CARD_W - 18); c.name:SetJustifyH("LEFT"); c.name:SetWordWrap(false)
    c:SetScript("OnClick", function(self)
        addon.TogglePick(self.key); addon.Redraw()
        addon.About(self, self.row)
    end)
    c:SetScript("OnEnter", function(self) addon.About(self, self.row) end)
    c:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    cards[i] = c
    return c
end

-- time played: this character, and everyone on the account that the book has met
function addon.Times()
    local total, count = addon.Account()
    return "Played " .. addon.Value("played", "time") .. "  \194\183  account " .. addon.Format(total, "time")
        .. " (" .. count .. (count == 1 and " character)" or " characters)")
end

local function Fill()
    if not frame then return end
    local chapters = Chapters()
    local open = chapters[1]
    for _, c in ipairs(chapters) do if c.name == chosen then open = c end end
    chosen = open and open.name or nil

    local level = UnitLevel and UnitLevel("player")
    who:SetText(((UnitName and UnitName("player")) or "") .. (level and ("  \194\183  level " .. level) or ""))
    account:SetText(addon.Times())
    local head = Headline()
    hero:SetText(head and addon.Shows(head[1], head[3]) or "")
    heroWords:SetText(head and head[2]:lower() or "")

    local x = PAD
    for i = 1, math.max(#chapters, #tabs) do
        local tab, c = tabs[i], chapters[i]
        if not tab then
            tab = Pill(frame, "", 60, 24, function(self) chosen = self.chapter; addon.Redraw() end)
            tabs[i] = tab
        end
        if c then
            tab.chapter = c.name
            tab.label:SetText(c.title)
            local width = math.floor((tab.label:GetStringWidth() or 0) + 24)
            tab:SetSize(math.max(width, 48), 24)
            tab:ClearAllPoints()
            tab:SetPoint("TOPLEFT", x, -134)
            x = x + math.max(width, 48) + 6
            tab.light(c.name == chosen)
            tab:Show()
        else
            tab:Hide()
        end
    end

    local list = open and open.rows or {}
    for i = 1, math.max(#list, #cards) do
        local row = list[i]
        if row then
            local c = Card(i)
            c.key, c.row = row[1], row
            local words = addon.Shows(row[1], row[3])
            Face(c.value, (row[3] == "money" or #words > 9) and 14 or 19, true)
            c.value:SetText(words)
            c.name:SetText(SHORT[row[1]] or row[2])
            c.icon:SetTexture("Interface\\Icons\\" .. (ICONS[row[1]] or "INV_Misc_Book_09"))
            c.outline(addon.Picked(row[1]))
            c:Show()
        else
            cards[i]:Hide()
        end
    end

    for _, s in ipairs(switches) do s.light(s.today == today) end
    -- the brag most likely wanted is lit: the party when I am in one
    local likely = (IsInGroup and IsInGroup()) and "party" or "say"
    for _, b in ipairs(brags) do b.light(b.where == likely) end

    -- as tall as the fullest chapter, so it does not jump about and never scrolls
    local most = 3
    for _, c in ipairs(chapters) do most = math.max(most, #c.rows) end
    frame:SetSize(WIDTH, TOP + math.ceil(most / 3) * (CARD_H + GAP) + 52)
    Rewrite()
end
function addon.OldStyle() return BragBookDB ~= nil and BragBookDB.oldStyle == true end
function addon.Redraw() if addon.OldStyle() then ns.old.Fill() else Fill() end end

local function Build()
    frame = CreateFrame("Frame", "BragBook_Window", UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetPoint("CENTER")
    frame:SetSize(WIDTH, 480)
    frame:SetMovable(true); frame:EnableMouse(true); frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    Round(frame, 20, GROUND)

    who = Words(frame, 14, INK, true)
    who:SetPoint("TOPLEFT", PAD, -16)
    account = Words(frame, 11, FADED)
    account:SetPoint("TOPLEFT", PAD, -38)
    hero = Words(frame, 44, INK, true)
    hero:SetPoint("TOPLEFT", PAD, -60)
    heroWords = Words(frame, 13, ACCENT)
    heroWords:SetPoint("TOPLEFT", PAD, -110)

    local close = Pill(frame, "x", 22, 22, function() frame:Hide() end)
    close:SetPoint("TOPRIGHT", -12, -12)
    switches = {}
    for i, words in ipairs({ "All time", "This login" }) do
        local s = Pill(frame, words, i == 1 and 68 or 80, 22, function() today = i == 2; Fill() end)
        s.today = i == 2
        s:SetPoint("TOPRIGHT", i == 1 and -124 or -40, -12)
        switches[i] = s
    end

    brags = {}
    local wide = (WIDTH - 2 * PAD - 2 * GAP) / 3
    for i, where in ipairs({ "say", "party", "guild" }) do
        local b = Pill(frame, "Brag to " .. where, wide, 32, function() addon.Brag(where) end)
        b.where = where
        b:SetPoint("BOTTOMLEFT", PAD + (i - 1) * (wide + GAP), 14)
        -- hovering shows the very lines the click would send
        b:SetScript("OnEnter", function(self) addon.Preview(self, where) end)
        b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        brags[i] = b
    end

    -- redrawn each second, and on the very next frame after opening
    local since = 0
    frame:SetScript("OnShow", function() since = 1 end)
    frame:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since >= 1 then since = 0; Fill() end
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, "BragBook_Window") end
    frame:Hide()
    Fill()
end
function addon.Preview(owner, where)
    local tip = _G.GameTooltip
    if not tip then return end
    tip:SetOwner(owner, "ANCHOR_TOP")
    tip:AddLine("Clicking says this in " .. where .. " (all time):", ACCENT[1], ACCENT[2], ACCENT[3])
    local lines = addon.Highlights()
    if #lines == 0 then tip:AddLine("Nothing to brag about yet.", 0.6, 0.63, 0.7) end
    for _, line in ipairs(lines) do
        tip:AddLine(Drawn(line), 1, 1, 1, true)
    end
    tip:Show()
end

function addon.Toggle()
    if addon.OldStyle() then ns.old.Toggle() return end
    if not frame then Build() end
    if frame:IsShown() then frame:Hide() else Fill(); frame:Show() end
end
-- swap the look; whichever window was open stays open, in the new one
function addon.SetOldStyle(on)
    local open = (frame ~= nil and frame:IsShown()) or ns.old.Shown()
    if frame then frame:Hide() end
    ns.old.Hide()
    if not BragBookDB then addon.InitDB() end
    BragBookDB.oldStyle = on and true or false
    if open then addon.Toggle() end
end

-- the page under the game's own Options, AddOns: a tick for every row, two to a line
local panel = CreateFrame("Frame", "BragBook_Options", UIParent)
panel.name = "Brag Book"
panel:Hide()
local built
panel:SetScript("OnShow", function()
    if built then return end
    built = true
    Text(panel, "GameFontNormalLarge", 16, -16, "Brag Book")
    Text(panel, "GameFontHighlightSmall", 16, -40, "Tick what the book shows. Everything is counted either way.")
    Text(panel, "GameFontHighlightSmall", 16, -56, "Part of the Forever Lazy project.")
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT", 16, -74)
    b:SetSize(220, 22)
    b:SetText("Open my Brag Book")
    b:SetScript("OnClick", function() addon.Toggle() end)

    local old = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    old:SetPoint("TOPLEFT", 252, -74)
    old:SetSize(22, 22)
    Text(panel, "GameFontHighlightSmall", 278, -79, "Old style window")
    old:SetChecked(addon.OldStyle())
    old:SetScript("OnClick", function(self) addon.SetOldStyle(self:GetChecked() and true or false) end)

    local list = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    list:SetPoint("TOPLEFT", 8, -104)
    list:SetPoint("BOTTOMRIGHT", -30, 8)
    local holder = CreateFrame("Frame", nil, list)
    list:SetScrollChild(holder)
    local y = 0
    for _, page in ipairs(addon.PAGES) do
        Text(holder, "GameFontNormal", 8, y - 4, page[1], ACCENT[1], ACCENT[2], ACCENT[3])
        y = y - 24
        for i, row in ipairs(page[2]) do
            local column = (i - 1) % 2
            local box = CreateFrame("CheckButton", nil, holder, "UICheckButtonTemplate")
            box:SetPoint("TOPLEFT", 8 + column * 250, y)
            box:SetSize(22, 22)
            Text(holder, "GameFontHighlightSmall", 32 + column * 250, y - 5, row[2])
            box:SetChecked(addon.Shown(row))
            box:SetScript("OnClick", function(self) addon.SetShown(row[1], self:GetChecked() and true or false) end)
            if column == 1 or i == #page[2] then y = y - 24 end
        end
        y = y - 6
    end
    holder:SetSize(520, -y)
end)
if Settings and Settings.RegisterCanvasLayoutCategory then
    Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, "Brag Book"))
elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
end