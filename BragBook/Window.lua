-- The book itself, as a trophy board: a dark panel with a gold line, three big numbers, the rest listed below, and a switch
-- between all time and this login. Below it, buttons to brag with.
local ADDON, ns = ...
local addon = ns.addon

local WIDTH, ROW, TALLEST = 480, 20, 320
local GOLD = { 0.88, 0.70, 0.32 }
local BRIGHT = { 0.95, 0.84, 0.54 }
local ACCENT = GOLD
local DISPLAY, PLAIN = "Fonts\\MORPHEUS.TTF", "Fonts\\FRIZQT__.TTF"
local WHITE = "Interface\\Buttons\\WHITE8X8"
-- the numbers that get a big card, in this order: the first three that are ticked
local HEROES = { "kills", "perfect", "falls", "duelsWon", "deaths", "quests", "bestDamage", "jumps" }

local frame, body, scroll, thumb
local heroes, tabs, cells, made, clicks = {}, {}, {}, {}, {}
local today = false          -- showing this login rather than all time

local function Text(parent, font, x, y, words, r, g, b)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetText(words)
    if r then fs:SetTextColor(r, g, b) end
    return fs
end

local function Line(parent, layer, r, g, b, a)
    local t = parent:CreateTexture(nil, layer)
    t:SetColorTexture(r, g, b, a)
    return t
end

local function Face(fs, path, size) fs:SetFont(path, size, ""); return fs end

-- a flat card: a fill and a one pixel edge
local function Card(parent, fill, edge)
    local bg = Line(parent, "BACKGROUND", fill[1], fill[2], fill[3], fill[4] or 1)
    bg:SetAllPoints()
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 },
                            { "TOPLEFT", "BOTTOMLEFT", 1 }, { "TOPRIGHT", "BOTTOMRIGHT", 1 } }) do
        local t = Line(parent, "BORDER", edge[1], edge[2], edge[3], edge[4] or 1)
        t:SetPoint(side[1]); t:SetPoint(side[2])
        if side[3] then t:SetWidth(side[3]) end
        if side[4] then t:SetHeight(side[4]) end
    end
    return bg
end

local function Button(parent, words, width, height, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height)
    b.bg = Card(b, { 0.090, 0.114, 0.160 }, { GOLD[1], GOLD[2], GOLD[3], 0.35 })
    b.label = Face(b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"), PLAIN, 11)
    b.label:SetPoint("CENTER")
    b.label:SetText(words)
    local glow = Line(b, "HIGHLIGHT", GOLD[1], GOLD[2], GOLD[3], 0.18)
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

local function Fill()
    for _, c in ipairs(cells) do
        c.value:SetText(addon.Shows(c.key, c.how))
        if addon.Picked(c.key) then c.click.mark:Show() else c.click.mark:Hide() end
    end    for _, h in ipairs(heroes) do
        if h.key then
            h.value:SetText(addon.Shows(h.key, h.how))
            if addon.Picked(h.key) then h.mark:Show() else h.mark:Hide() end
        end    end
    for _, tab in ipairs(tabs) do
        local on = tab.today == today
        if on then tab.bg:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 1); tab.label:SetTextColor(0.09, 0.07, 0.04)
        else tab.bg:SetColorTexture(0.090, 0.114, 0.160, 1); tab.label:SetTextColor(0.59, 0.63, 0.72) end
    end
end

local function RowFor(key)
    for _, page in ipairs(addon.PAGES) do
        for _, row in ipairs(page[2]) do if row[1] == key then return row end end
    end
end

-- where the little gold bar sits beside the list
local function Thumb()
    local range = scroll:GetVerticalScrollRange() or 0
    local view = scroll:GetHeight() or 0
    if range <= 0 or view <= 0 then thumb:Hide(); return end
    local size = math.max(24, view * view / (view + range))
    thumb:SetHeight(size)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 8, -(view - size) * (scroll:GetVerticalScroll() or 0) / range)
    thumb:Show()
end

-- the big numbers, then the rows that are ticked, page by page
local function Layout()
    if not body then return end
    local big, chosen = {}, 0
    for _, key in ipairs(HEROES) do
        local row = RowFor(key)
        if row and chosen < 3 and addon.Shown(row) then
            chosen = chosen + 1
            local h = heroes[chosen]
            h.key, h.how = key, row[3]
            h.words:SetText(row[2])
            big[key] = true
        end
    end
    for i = 1, 3 do
        local h = heroes[i]
        if i <= chosen then h.frame:Show() else h.key = nil; h.frame:Hide() end
    end
    -- the fourth card is always the time played, unless I have unticked it
    local played, last = RowFor("played"), heroes[4]
    if played and addon.Shown(played) then
        last.key, last.how = "played", played[3]
        last.words:SetText(played[2])
        last.frame:Show()
        big.played = true
    else
        last.key = nil
        last.frame:Hide()
    end

    for _, piece in ipairs(made) do piece:Hide() end
    local used = 0
    local function Put(point, x, y, words, color, size, face)
        used = used + 1
        local fs = made[used]
        if not fs then fs = body:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); made[used] = fs end
        fs:SetFont(face or PLAIN, size or 12, "")
        fs:ClearAllPoints()
        fs:SetPoint(point, x, y)
        fs:SetText(words)
        fs:SetTextColor(color[1], color[2], color[3])
        fs:Show()
        return fs
    end
    cells = {}
    for _, click in ipairs(clicks) do click:Hide() end
    -- the whole row is the button that picks it
    local function Click(y, key)
        local n = #cells + 1
        local b = clicks[n]
        if not b then
            b = CreateFrame("Button", nil, body)
            b:SetSize(WIDTH - 40, ROW)
            b.mark = CreateFrame("Frame", nil, b)
            b.mark:SetAllPoints()
            local wash = Line(b.mark, "BACKGROUND", GOLD[1], GOLD[2], GOLD[3], 0.14)
            wash:SetAllPoints()
            local bar = Line(b.mark, "ARTWORK", GOLD[1], GOLD[2], GOLD[3], 1)
            bar:SetPoint("TOPLEFT", 0, -2); bar:SetPoint("BOTTOMLEFT", 0, 2); bar:SetWidth(2)
            local glow = Line(b, "HIGHLIGHT", 1, 1, 1, 0.07)
            glow:SetAllPoints()
            b:SetScript("OnClick", function(self) addon.TogglePick(self.key); Fill() end)
            clicks[n] = b
        end
        b.key = key
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", 0, y)
        b:Show()
        return b
    end
    local y = 0    for _, page in ipairs(addon.PAGES) do
        local rows = {}
        for _, row in ipairs(page[2]) do if addon.Shown(row) and not big[row[1]] then rows[#rows + 1] = row end end
        if #rows > 0 then
            Put("TOPLEFT", 4, y - 4, page[1], GOLD, 15, DISPLAY)
            y = y - ROW - 4
            for _, row in ipairs(rows) do
                local click = Click(y, row[1])
                Put("TOPLEFT", 8, y - 4, row[2], { 0.86, 0.88, 0.93 })
                cells[#cells + 1] = { key = row[1], how = row[3], click = click, value = Put("TOPRIGHT", -4, y - 4, "", BRIGHT) }
                y = y - ROW
            end
            y = y - 6
        end
    end
    local height = math.max(-y, ROW)
    local view = math.min(height, TALLEST)
    body:SetSize(WIDTH - 40, height)
    scroll:SetSize(WIDTH - 40, view)
    frame:SetSize(WIDTH, view + 206)
    scroll:SetVerticalScroll(0)
    Fill()
    Thumb()
end
addon.Redraw = function() if frame then Layout() end end

function addon.Preview(owner, where)
    local tip = _G.GameTooltip
    if not tip then return end
    tip:SetOwner(owner, "ANCHOR_TOP")
    tip:AddLine("Clicking says this in " .. where .. " (all time):", GOLD[1], GOLD[2], GOLD[3])
    local lines = addon.Highlights()
    if #lines == 0 then tip:AddLine("Nothing to brag about yet.", 0.6, 0.63, 0.7) end
    for _, line in ipairs(lines) do
        local drawn = line:gsub("{rt(%d)}", "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%1:0|t")
        tip:AddLine(drawn, 1, 1, 1, true)
    end
    tip:Show()
end

local function Build()
    frame = CreateFrame("Frame", "BragBook_Window", UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetPoint("CENTER")
    frame:SetSize(WIDTH, 420)
    frame:SetMovable(true); frame:EnableMouse(true); frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    Card(frame, { 0.051, 0.067, 0.094, 0.97 }, { 0.23, 0.27, 0.34 })
    local top = Line(frame, "ARTWORK", GOLD[1], GOLD[2], GOLD[3], 1)
    top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(2)

    Face(Text(frame, "GameFontNormalLarge", 20, -14, "Brag Book", 1, 1, 1), DISPLAY, 24)
    Face(Text(frame, "GameFontHighlightSmall", 20, -40, (UnitName and UnitName("player") or ""), 0.59, 0.63, 0.72), PLAIN, 11)

    local close = Button(frame, "x", 20, 20, function() frame:Hide() end)
    close:SetPoint("TOPRIGHT", -12, -12)
    tabs = {}
    for i, words in ipairs({ "All time", "This login" }) do
        local tab = Button(frame, words, 78, 20, function() today = i == 2; Fill() end)
        tab.today = i == 2
        tab:SetPoint("TOPRIGHT", -40 - (2 - i) * 82, -12)
        tabs[i] = tab
    end

    heroes = {}
    local wide = (WIDTH - 40 - 24) / 4
    for i = 1, 4 do
        local card = CreateFrame("Button", nil, frame)
        card:SetSize(wide, 62)
        card:SetPoint("TOPLEFT", 20 + (i - 1) * (wide + 8), -60)
        Card(card, { 0.090, 0.114, 0.160 }, { GOLD[1], GOLD[2], GOLD[3], 0.25 })
        local value = Face(card:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"), DISPLAY, 22)
        value:SetPoint("TOP", 0, -12)
        value:SetTextColor(BRIGHT[1], BRIGHT[2], BRIGHT[3])
        local words = Face(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"), PLAIN, 10)
        words:SetPoint("BOTTOM", 0, 9)
        words:SetTextColor(0.59, 0.63, 0.72)
        local mark = CreateFrame("Frame", nil, card)
        mark:SetAllPoints()
        local bar = Line(mark, "ARTWORK", GOLD[1], GOLD[2], GOLD[3], 1)
        bar:SetPoint("TOPLEFT"); bar:SetPoint("TOPRIGHT"); bar:SetHeight(3)
        local glow = Line(card, "HIGHLIGHT", 1, 1, 1, 0.07)
        glow:SetAllPoints()
        heroes[i] = { frame = card, value = value, words = words, mark = mark }
        card:SetScript("OnClick", function() if heroes[i].key then addon.TogglePick(heroes[i].key); Fill() end end)    end

    scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", 20, -134)
    body = CreateFrame("Frame", nil, scroll)
    scroll:SetScrollChild(body)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange() or 0
        self:SetVerticalScroll(math.max(0, math.min(range, (self:GetVerticalScroll() or 0) - delta * ROW * 3)))
        Thumb()
    end)
    thumb = Line(frame, "ARTWORK", GOLD[1], GOLD[2], GOLD[3], 0.6)
    thumb:SetTexture(WHITE); thumb:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.6); thumb:SetWidth(3)

    Text(frame, "GameFontHighlightSmall", 20, 0, "Click a stat to pick what you brag about.", 0.59, 0.63, 0.72):SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 20, 56)
    local x = 20    for _, where in ipairs({ "say", "party", "guild" }) do
        local b = Button(frame, "Brag to " .. where, 141, 24, function() addon.Brag(where) end)
        b:SetPoint("BOTTOMLEFT", x, 14)
        -- hovering shows the very lines the click would send
        b:SetScript("OnEnter", function(self) addon.Preview(self, where) end)
        b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        x = x + 149
    end
    local since = 0
    frame:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since >= 1 then since = 0; Fill(); Thumb() end
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, "BragBook_Window") end
    frame:Hide()
    Layout()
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