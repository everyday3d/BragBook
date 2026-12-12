-- The book: a dark glass panel with rounded corners, chapters down the left and one short list at a time. Click a
-- number to brag about it. Plain lettering and one teal accent: the numbers are the show.
local ADDON, ns = ...
local addon = ns.addon

local WIDTH, SIDE, ROW, TOP = 470, 118, 22, 62
local ACCENT = { 0.20, 0.84, 0.75 }
local INK, FADED, GROUND = { 0.90, 0.92, 0.95 }, { 0.53, 0.58, 0.65 }, { 0.051, 0.071, 0.106, 0.97 }
local EDGE = { 0.14, 0.19, 0.25, 1 }
local PLAIN = "Fonts\\FRIZQT__.TTF"
local MEDIA, ROUND = "Interface\\AddOns\\BragBook\\media\\", 10
local CORNERS = { { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 }, { "BOTTOMRIGHT", 1, 0, 1, 0 } }
local TAB_NAMES = { ["Getting about"] = "Travel", Embarrassing = "Shame" }

local frame, under, times, chosen
local tabs, rows, switches = {}, {}, {}
local today = false          -- showing this login rather than all time

local function Text(parent, font, x, y, words, r, g, b)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetText(words)
    if r then fs:SetTextColor(r, g, b) end
    return fs
end

local function Words(parent, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetFont(PLAIN, size, "")
    fs:SetTextColor(color[1], color[2], color[3])
    return fs
end

local function Block(parent, layer, color, alpha)
    local t = parent:CreateTexture(nil, layer)
    t:SetColorTexture(color[1], color[2], color[3], alpha or color[4] or 1)
    return t
end

-- the panel: a middle band, a strip above and below it, four round corners, and a thin edge that follows them
local function Panel(f)
    local function Strip(layer, color, a, ax, ay, b, bx, by)
        local t = Block(f, layer, color)
        t:SetPoint(a, ax, ay); t:SetPoint(b, bx, by)
        return t
    end
    Strip("BACKGROUND", GROUND, "TOPLEFT", 0, -ROUND, "BOTTOMRIGHT", 0, ROUND)
    Strip("BACKGROUND", GROUND, "TOPLEFT", ROUND, 0, "TOPRIGHT", -ROUND, 0):SetHeight(ROUND)
    Strip("BACKGROUND", GROUND, "BOTTOMLEFT", ROUND, 0, "BOTTOMRIGHT", -ROUND, 0):SetHeight(ROUND)
    Strip("BORDER", EDGE, "TOPLEFT", ROUND, 0, "TOPRIGHT", -ROUND, 0):SetHeight(1)
    Strip("BORDER", EDGE, "BOTTOMLEFT", ROUND, 0, "BOTTOMRIGHT", -ROUND, 0):SetHeight(1)
    Strip("BORDER", EDGE, "TOPLEFT", 0, -ROUND, "BOTTOMLEFT", 0, ROUND):SetWidth(1)
    Strip("BORDER", EDGE, "TOPRIGHT", 0, -ROUND, "BOTTOMRIGHT", 0, ROUND):SetWidth(1)
    for _, spot in ipairs(CORNERS) do
        for _, piece in ipairs({ { "corner", "BACKGROUND", GROUND }, { "rim", "BORDER", EDGE } }) do
            local t = f:CreateTexture(nil, piece[2])
            t:SetTexture(MEDIA .. piece[1])
            t:SetTexCoord(spot[2], spot[3], spot[4], spot[5])
            t:SetSize(ROUND, ROUND)
            t:SetPoint(spot[1])
            t:SetVertexColor(piece[3][1], piece[3][2], piece[3][3], piece[3][4])
        end
    end
end

-- words that can be clicked: no box, just a brighter word under the pointer
local function Link(parent, words, width, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 20)
    b.label = Words(b, 12, INK)
    b.label:SetPoint("CENTER")
    b.label:SetText(words)
    local glow = Block(b, "HIGHLIGHT", ACCENT, 0.12)
    glow:SetAllPoints()
    b:SetScript("OnClick", onClick)
    return b
end

-- in the window money wears real coins; chat cannot send pictures, so brags keep the letters
local COINS = { g = "Gold", s = "Silver", c = "Copper" }
function addon.Shows(key, how)
    local words = addon.Value(key, how, today)
    if how ~= "money" then return words end
    return (words:gsub("(%d)([gsc])", function(digit, coin)
        return digit .. "|TInterface\\MoneyFrame\\UI-" .. COINS[coin] .. "Icon:0|t"
    end))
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

local function Line(i)
    local r = rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, frame)
    r:SetSize(WIDTH - SIDE - 28, ROW)
    r:SetPoint("TOPLEFT", SIDE + 14, -TOP - (i - 1) * ROW)
    r.mark = CreateFrame("Frame", nil, r)
    r.mark:SetAllPoints()
    local wash = Block(r.mark, "BACKGROUND", ACCENT, 0.10)
    wash:SetAllPoints()
    local bar = Block(r.mark, "ARTWORK", ACCENT)
    bar:SetPoint("TOPLEFT", 0, -3); bar:SetPoint("BOTTOMLEFT", 0, 3); bar:SetWidth(2)
    local rule = Block(r, "BORDER", EDGE, 0.7)
    rule:SetPoint("BOTTOMLEFT"); rule:SetPoint("BOTTOMRIGHT"); rule:SetHeight(1)
    local glow = Block(r, "HIGHLIGHT", INK, 0.06)
    glow:SetAllPoints()
    r.name = Words(r, 12, INK); r.name:SetPoint("LEFT", 8, 0)
    r.value = Words(r, 12, INK); r.value:SetPoint("RIGHT", -4, 0)
    r:SetScript("OnClick", function(self) addon.TogglePick(self.key); addon.Redraw() end)
    rows[i] = r
    return r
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

    for i = 1, math.max(#chapters, #tabs) do
        local tab, c = tabs[i], chapters[i]
        if not tab then
            tab = Link(frame, "", SIDE - 20, function(self) chosen = self.chapter; addon.Redraw() end)
            tab:SetPoint("TOPLEFT", 10, -TOP - (i - 1) * 24)
            tab.label:ClearAllPoints(); tab.label:SetPoint("LEFT", 8, 0)
            tabs[i] = tab
        end
        if c then
            tab.chapter = c.name
            tab.label:SetText(c.title)
            local color = c.name == chosen and ACCENT or FADED
            tab.label:SetTextColor(color[1], color[2], color[3])
            tab:Show()
        else
            tab:Hide()
        end
    end

    local list = open and open.rows or {}
    for i = 1, math.max(#list, #rows) do
        local row = list[i]
        if row then
            local r = Line(i)
            r.key = row[1]
            r.name:SetText(row[2])
            r.value:SetText(addon.Shows(row[1], row[3]))
            if addon.Picked(row[1]) then r.mark:Show() else r.mark:Hide() end
            r:Show()
        else
            rows[i]:Hide()
        end
    end

    local who = (UnitName and UnitName("player")) or ""
    under:SetText(who)
    times:SetText(addon.Times())
    for _, s in ipairs(switches) do
        local color = s.today == today and ACCENT or FADED
        s.label:SetTextColor(color[1], color[2], color[3])
    end

    -- as tall as the longest of the two columns, so nothing ever needs scrolling
    local most = 0
    for _, c in ipairs(chapters) do most = math.max(most, #c.rows) end
    frame:SetSize(WIDTH, TOP + math.max(most * ROW, #chapters * 24, 5 * ROW) + 48)
end
addon.Redraw = Fill

local function Build()
    frame = CreateFrame("Frame", "BragBook_Window", UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetPoint("CENTER")
    frame:SetSize(WIDTH, 340)
    frame:SetMovable(true); frame:EnableMouse(true); frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    Panel(frame)

    local title = Words(frame, 15, INK)
    title:SetPoint("TOPLEFT", 18, -15)
    title:SetText("Brag Book")
    local split = Block(frame, "BORDER", EDGE)
    split:SetPoint("TOPLEFT", SIDE, -12); split:SetPoint("BOTTOMLEFT", SIDE, 12); split:SetWidth(1)

    under = Words(frame, 11, FADED)
    under:SetPoint("TOPLEFT", SIDE + 22, -17)
    times = Words(frame, 11, INK)
    times:SetPoint("TOPLEFT", SIDE + 22, -40)
    local close = Link(frame, "x", 20, function() frame:Hide() end)
    close:SetPoint("TOPRIGHT", -10, -12)
    switches = {}
    for i, words in ipairs({ "All time", "This login" }) do
        local s = Link(frame, words, i == 1 and 56 or 68, function() today = i == 2; Fill() end)
        s.today = i == 2
        s:SetPoint("TOPRIGHT", i == 1 and -110 or -36, -12)
        switches[i] = s
    end

    local lead = Words(frame, 11, FADED)
    lead:SetPoint("BOTTOMLEFT", SIDE + 22, 19)
    lead:SetText("Click a number, then brag to")
    for i, where in ipairs({ "say", "party", "guild" }) do
        local b = Link(frame, (where:gsub("^%l", string.upper)), 44, function() addon.Brag(where) end)
        b:SetPoint("BOTTOMRIGHT", -14 - (3 - i) * 48, 14)
        -- hovering shows the very lines the click would send
        b:SetScript("OnEnter", function(self) addon.Preview(self, where) end)
        b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end

    local since = 0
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
        local drawn = line:gsub("{rt(%d)}", "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%1:0|t")
        tip:AddLine(drawn, 1, 1, 1, true)
    end
    tip:Show()
end

function addon.Toggle()
    if not frame then Build() end
    if frame:IsShown() then frame:Hide() else Fill(); frame:Show() end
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