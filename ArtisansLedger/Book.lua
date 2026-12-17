--[[
    Artisan's Ledger - the book (1.1)

    1.1: the book wears Folio's look, the same as Innkeeper Rumors: a dark metal frame with a
    portrait ring and a red close button, tabs hanging under it, and an open spellbook inside.

    One open book for what your hands have learned: your trades and their recipes, your
    weapon and other skills, and where you stand with the factions of the world. The same
    leather and parchment as the Innkeeper Rumors book, the same ink.

    This file is the book itself: the leaves, the list on the left, the page on the right,
    the buttons and the tabs. What is written in it comes from the tabs (Trades.lua,
    Skills.lua), which hand the book a "page": a list of items and how to show one.

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

ArtisansLedger = {}
local AL = ArtisansLedger
local F = Folio

local tinsert, tgetn = table.insert, table.getn
local sfind, slower = string.find, string.lower
local mmax, mmin, mfloor = math.max, math.min, math.floor

local FONT = "Fonts\\FRIZQT__.TTF"
local MORPH = "Fonts\\MORPHEUS.TTF"
local W_W, W_H = 1000, 560
local LIST_X, LIST_Y, LIST_W = 34, -66, 404
local ROW_H, ROWS = 19, 19
local LIST_H = ROWS * ROW_H
local TEXT_X, TEXT_Y, PAGE_W, PAGE_H = 40, -24, 412, 412
local TEXT_W = PAGE_W - 14
AL.TEXT_W = TEXT_W

AL.TAB_TRADES, AL.TAB_SKILLS, AL.TAB_REP = 1, 2, 3
AL.pages = {}

function AL.Settings()
    if type(ArtisansLedgerDB) ~= "table" then ArtisansLedgerDB = {} end
    local s = ArtisansLedgerDB
    if type(s.collapsed) ~= "table" then s.collapsed = {} end
    if type(s.filters) ~= "table" then s.filters = {} end
    return s
end

function AL.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffd8b070Artisan's Ledger:|r " .. msg)
end

-- ------------------------------------------------------------
-- ink: the same type as the Innkeeper Rumors book, no shadows
-- ------------------------------------------------------------

local STYLE = {
    PageTitle = { MORPH, 20, 0.22, 0.12, 0.02 },
    Title     = { MORPH, 18, 0.20, 0.11, 0.02 },
    Heading   = { MORPH, 16, 0.27, 0.15, 0.04 },
    Text      = { FONT, 13, 0.10, 0.07, 0.03 },
    Meta      = { FONT, 12, 0.30, 0.20, 0.09 },
    Talk      = { FONT, 12, 0.24, 0.15, 0.06 },   -- 1.2: the line of talk under a recipe
    Row       = { FONT, 13, 0.18, 0.11, 0.03 },
    Tag       = { FONT, 11, 0.30, 0.21, 0.10 },
    Small     = { FONT, 11, 0.30, 0.20, 0.09 },
}

function AL.Pen(fs, name)
    local st = STYLE[name] or STYLE.Text
    fs:SetFontObject(GameFontBlack)
    fs:SetFont(st[1], st[2])
    if fs.SetShadowOffset then fs:SetShadowOffset(0, 0) end
    fs:SetTextColor(st[3], st[4], st[5])
end
local Pen = AL.Pen

-- 1.2: the dot before a recipe: how much it still teaches you, in the game's own colours
-- (a small bead, white with a dark rim, tinted)
AL.DOT_TEX = "Interface\\AddOns\\ArtisansLedger\\Textures\\dot"
AL.DOT = {
    optimal = { 1.00, 0.50, 0.25 },  -- orange: always
    medium  = { 1.00, 1.00, 0.00 },  -- yellow: often
    easy    = { 0.25, 0.75, 0.25 },  -- green: sometimes
    trivial = { 0.50, 0.50, 0.50 },  -- grey: never
}
-- 1.2: a row you lack the reagents for: faded ink
AL.FADED = { 0.46, 0.37, 0.26 }

-- colours of the game made readable on parchment
AL.INK = {
    optimal = { 0.72, 0.26, 0.02 },  -- orange: always a skill point
    medium  = { 0.55, 0.42, 0.00 },  -- yellow: often
    easy    = { 0.10, 0.42, 0.06 },  -- green: now and then
    trivial = { 0.42, 0.39, 0.34 },  -- grey: never
    header  = { 0.34, 0.16, 0.02 },
    red     = { 0.62, 0.06, 0.04 },
    good    = { 0.08, 0.38, 0.05 },
    gold    = { 0.50, 0.34, 0.00 },
}

-- ------------------------------------------------------------
-- the book
-- ------------------------------------------------------------

local W = F.Window("ArtisansLedgerWindow", { width = W_W, height = W_H, title = "Artisan's Ledger",
    portrait = F.TEX .. "portrait-book" })
AL.W = W
W:EnableMouseWheel(true)
W:RegisterForDrag("LeftButton")
tinsert(UISpecialFrames, "ArtisansLedgerWindow")
W:SetScript("OnDragStart", function() this:StartMoving() end)
W:SetScript("OnDragStop", function()
    this:StopMovingOrSizing()
    local point, _, relPoint, x, y = this:GetPoint(1)
    if point then
        local s = AL.Settings()
        s.point, s.relPoint, s.x, s.y = point, relPoint, x, y
    end
end)

local BOOK = F.Book(W)
local LP, RP = BOOK.left, BOOK.right
local HALF = BOOK.half
AL.LP, AL.RP, AL.BOOK = LP, RP, BOOK

LP.title = F.Heading(LP, LIST_W + 10, 20, nil, "ArtisansLedgerHeading")
LP.title:SetPoint("TOPLEFT", LP, "TOPLEFT", LIST_X - 4, -10)

local function Track(scroll)
    F.SkinScroll(scroll, true)
end

-- a line to write on, in ink: a faint tint and a rule under it
function AL.InkLine(name, parent, w, hint)
    local e = CreateFrame("EditBox", name, parent)
    e:SetWidth(w)
    e:SetHeight(20)
    e:SetAutoFocus(false)
    e:EnableMouse(true)
    e:SetFontObject(ChatFontNormal)
    if e.SetFont then e:SetFont(FONT, 13) end
    if e.SetShadowOffset then e:SetShadowOffset(0, 0) end
    e:SetTextColor(0.10, 0.07, 0.03)
    e:SetTextInsets(4, 4, 0, 0)
    local fill = e:CreateTexture(nil, "BACKGROUND")
    fill:SetTexture(1, 0.96, 0.82, 0.30)
    fill:SetAllPoints(e)
    local rule = e:CreateTexture(nil, "BORDER")
    rule:SetTexture(0.34, 0.21, 0.07, 0.85)
    rule:SetHeight(1)
    rule:SetPoint("BOTTOMLEFT", e, "BOTTOMLEFT", 0, 0)
    rule:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", 0, 0)
    e.hint = e:CreateFontString(nil, "ARTWORK")
    Pen(e.hint, "Meta")
    e.hint:SetPoint("LEFT", e, "LEFT", 5, 0)
    e.hint:SetText(hint or "")
    e:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    e:SetScript("OnEnterPressed", function() this:ClearFocus() end)
    return e
end

function AL.Button(name, text, w, parent)
    return F.Button(name, parent or W, text, w, 24)
end

-- ------------------------------------------------------------
-- state
-- ------------------------------------------------------------

local ui = { tab = AL.TAB_TRADES }
AL.ui = ui
local rows = {}
local listScroll, detailScroll, detailChild
local blocks, nBlocks = {}, 0
local icons, nIcons = {}, 0
local bars, nBars = {}, 0
local Refresh, UpdateList, ShowDetail

local function Page() return AL.pages[ui.tab] or {} end

local function KeyOf(q)
    if not q then return nil end
    if q.isHeader then return q.ckey end
    return q.key
end

function AL.Collapsed(key)
    return not ui.searching and AL.Settings().collapsed[key] and true or false
end

-- ------------------------------------------------------------
-- the page on the right: a chain of paragraphs, icons and bars
-- ------------------------------------------------------------

local function ClearDetail()
    for i = 1, nBlocks do blocks[i]:Hide() end
    nBlocks = 0
    for i = 1, nIcons do icons[i]:Hide() end
    nIcons = 0
    for i = 1, nBars do bars[i]:Hide() end
    nBars = 0
    ui.chain = {}
    if ui.rule then ui.rule:Hide() end
end

function AL.Chain(region, gap, x)
    local chain = ui.chain
    region:ClearAllPoints()
    local last = chain[tgetn(chain)]
    -- an indent belongs to its own region: the next one goes back to the margin
    region.chainX = x or 0
    if last then
        region:SetPoint("TOPLEFT", last, "BOTTOMLEFT", (x or 0) - (last.chainX or 0), -(gap or 4))
    else
        region:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 6 + (x or 0), -6)
    end
    tinsert(chain, region)
end
local Chain = AL.Chain

-- a paragraph in one of the styles above
function AL.Add(style, text, gap, r, g, b)
    if not text or text == "" then return nil end
    nBlocks = nBlocks + 1
    local fs = blocks[nBlocks]
    if not fs then
        fs = detailChild:CreateFontString(nil, "ARTWORK")
        fs:SetJustifyH("LEFT")
        blocks[nBlocks] = fs
    end
    Pen(fs, style)
    fs:SetWidth(TEXT_W)
    Chain(fs, gap)
    fs:SetText(text)
    if r then fs:SetTextColor(r, g, b) end
    fs:Show()
    return fs
end
local Add = AL.Add

function AL.Heading(text) return Add("Heading", text, 12) end

-- the curled rule under the title of the page
function AL.Rule()
    if not ui.rule then
        ui.rule = F.Rule(detailChild)
        ui.rule:SetWidth(TEXT_W)
    end
    Chain(ui.rule, 3)
    ui.rule:Show()
end

-- the title of the page, with the rule under it
function AL.Title(text)
    local fs = AL.Add("Title", text, 0)
    if fs then AL.Rule() end
    return fs
end

-- an icon with a line or two beside it; hovering shows a tooltip, Shift-click links it
-- opts: { size, texture, count, text, style, sub, subStyle, r, g, b, tip = function(), link = function(), dim,
--         dot = { r, g, b } (1.2: the recipe's dot before the title) }
function AL.Icon(opts, gap)
    nIcons = nIcons + 1
    local b = icons[nIcons]
    if not b then
        b = CreateFrame("Button", nil, detailChild)
        b.tex = b:CreateTexture(nil, "ARTWORK")
        b.tex:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        -- a frame round the icon: the spellbook's gold one for the big icon, a thin dark one for reagents
        b.frame = b:CreateTexture(nil, "OVERLAY")
        b.edge = b:CreateTexture(nil, "BORDER")
        b.edge:SetTexture(0.16, 0.10, 0.04, 0.9)
        b.edge:SetPoint("TOPLEFT", b.tex, "TOPLEFT", -1, 1)
        b.edge:SetPoint("BOTTOMRIGHT", b.tex, "BOTTOMRIGHT", 1, -1)
        b.count = b:CreateFontString(nil, "OVERLAY")
        b.count:SetFont(FONT, 11, "OUTLINE")
        b.count:SetPoint("BOTTOMRIGHT", b.tex, "BOTTOMRIGHT", -1, 2)
        b.text = b:CreateFontString(nil, "ARTWORK")
        b.text:SetJustifyH("LEFT")
        b.text:SetPoint("TOPLEFT", b.tex, "TOPRIGHT", 8, -1)
        b.sub = b:CreateFontString(nil, "ARTWORK")
        b.sub:SetJustifyH("LEFT")
        b.sub:SetPoint("TOPLEFT", b.text, "BOTTOMLEFT", 0, -2)
        b.dot = b:CreateTexture(nil, "ARTWORK")
        b.dot:SetTexture(AL.DOT_TEX)
        b.dot:SetWidth(11)
        b.dot:SetHeight(11)
        b.dot:Hide()
        b:RegisterForClicks("LeftButtonUp")
        b:SetScript("OnEnter", function()
            if this.tip then
                GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
                this.tip()
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b:SetScript("OnClick", function()
            if IsShiftKeyDown() and this.link then
                local link = this.link()
                if link and ChatFrameEditBox and ChatFrameEditBox:IsVisible() then ChatFrameEditBox:Insert(link) end
            elseif IsControlKeyDown() and this.link and DressUpItemLink then
                local link = this.link()
                if link then DressUpItemLink(link) end
            end
        end)
        icons[nIcons] = b
    end
    local size = opts.size or 28
    b.tex:SetWidth(size)
    b.tex:SetHeight(size)
    b.tex:SetTexture(opts.texture or "Interface\\Icons\\INV_Misc_QuestionMark")
    b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.frame:ClearAllPoints()
    b.tex:ClearAllPoints()
    -- the gold frame has a leaf on its left: the big icon stands in from the margin
    if size >= 32 then b.tex:SetPoint("TOPLEFT", b, "TOPLEFT", mfloor(size * 0.55), -6)
    else b.tex:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -1) end
    if size >= 32 then
        F.GoldFrame(b.frame, b.tex)
        b.frame:Show()
        b.edge:Hide()
    else
        b.frame:Hide()
        b.edge:Show()
    end
    if opts.dim then b.tex:SetVertexColor(0.55, 0.55, 0.55) else b.tex:SetVertexColor(1, 1, 1) end
    b.count:SetText(opts.count or "")
    Pen(b.text, opts.style or "Text")
    local inset = size >= 32 and mfloor(size * 0.55) or 2
    -- the title starts after the dot; the line under it stays under the dot
    local dotW = opts.dot and 15 or 0
    b.text:ClearAllPoints()
    b.text:SetPoint("TOPLEFT", b.tex, "TOPRIGHT", 8 + dotW, -1)
    b.sub:ClearAllPoints()
    b.sub:SetPoint("TOPLEFT", b.text, "BOTTOMLEFT", -dotW, -2)
    if opts.dot then
        b.dot:ClearAllPoints()
        b.dot:SetPoint("LEFT", b.text, "TOPLEFT", -dotW, -10)   -- beside the title's first line
        b.dot:SetVertexColor(opts.dot[1], opts.dot[2], opts.dot[3])
        b.dot:Show()
    else
        b.dot:Hide()
    end
    b.text:SetWidth(TEXT_W - size - 12 - inset - dotW)
    b.text:SetText(opts.text or "")
    if opts.r then b.text:SetTextColor(opts.r, opts.g, opts.b) end
    Pen(b.sub, opts.subStyle or "Meta")
    b.sub:SetWidth(TEXT_W - size - 12 - inset)
    b.sub:SetText(opts.sub or "")
    if opts.sr then b.sub:SetTextColor(opts.sr, opts.sg, opts.sb) end
    b.tip, b.link = opts.tip, opts.link
    b:SetWidth(TEXT_W)
    -- as tall as the icon, or as its lines if a long name wraps
    b:SetHeight(mmax(size + (size >= 32 and 12 or 2), 30, (b.text:GetHeight() or 0) + (b.sub:GetHeight() or 0) + 4))
    Chain(b, gap or 4)
    b:Show()
    return b
end

-- a bar in the professions' frame: the rank of a skill, the standing with a faction
-- (r, g, b: its colour; nil = the green of the professions)
function AL.Bar(value, maxValue, label, r, g, b, gap)
    nBars = nBars + 1
    local f = bars[nBars]
    if not f then
        f = F.Bar(detailChild, TEXT_W - 40, 16)
        bars[nBars] = f
    end
    f:SetBarWidth(TEXT_W - 40)
    f:SetColor(r, g, b)
    f:SetValue(value, maxValue)
    f:SetText(label)
    Chain(f, gap or 6, 12)
    f:Show()
    return f
end

local function FinishDetail(scrollTop)
    local h = 16
    local chain = ui.chain
    for i = 1, tgetn(chain) do h = h + (chain[i]:GetHeight() or 0) + 6 end
    detailChild:SetHeight(mmax(h, 50))
    if detailScroll.UpdateScrollChildRect then detailScroll:UpdateScrollChildRect() end
    if scrollTop then
        detailScroll:SetVerticalScroll(0)
        local bar = getglobal(detailScroll:GetName() .. "ScrollBar")
        if bar then bar:SetValue(0) end
    end
end

-- ------------------------------------------------------------
-- the list on the left
-- ------------------------------------------------------------

local function SearchWords()
    local words = {}
    local text = ui.search and ui.search:GetText() or ""
    for w in string.gfind(slower(text), "%S+") do tinsert(words, w) end
    return words
end

-- every word of the search somewhere in the text
function AL.Matches(text, words)
    if tgetn(words) == 0 then return true end
    local hay = slower(text or "")
    for i = 1, tgetn(words) do
        if not sfind(hay, words[i], 1, true) then return false end
    end
    return true
end

local function FindItem(key)
    if not key then return nil end
    local items = ui.items or {}
    for i = 1, tgetn(items) do
        if KeyOf(items[i]) == key then return items[i], i end
    end
    return nil
end

local function ResetScroll()
    FauxScrollFrame_SetOffset(listScroll, 0)
    local bar = getglobal(listScroll:GetName() .. "ScrollBar")
    if bar then bar:SetValue(0) end
end
AL.ResetScroll = ResetScroll

local function ScrollTo(i)
    local offset = FauxScrollFrame_GetOffset(listScroll) or 0
    if i > offset and i <= offset + ROWS then return end
    local o = mmax(0, mmin(i - 1, tgetn(ui.items or {}) - ROWS))
    FauxScrollFrame_SetOffset(listScroll, o)
    local bar = getglobal(listScroll:GetName() .. "ScrollBar")
    if bar then bar:SetValue(o * ROW_H) end
end

local function FillRow(row, q)
    row.q = q
    row.icon:Hide()
    row.text:ClearAllPoints()
    Pen(row.tag, "Tag")
    if q.isHeader then row.strip:Show() else row.strip:Hide() end
    row.dot:Hide()
    if q.isHeader then
        F.FoldIcon(row.icon, AL.Collapsed(q.ckey))
        row.icon:SetWidth(13)
        row.icon:SetHeight(13)
        row.icon:ClearAllPoints()
        row.icon:SetPoint("LEFT", row, "LEFT", 3, 0)
        row.icon:Show()
        row.text:SetPoint("LEFT", row, "LEFT", 20, 0)
        row.text:SetWidth(LIST_W - 80)
        row.text:SetText(q.text or "")
        row.text:SetTextColor(AL.INK.header[1], AL.INK.header[2], AL.INK.header[3])
        row.tag:SetText(q.tag or "")
        return
    end
    local x = 6 + (q.indent or 0)
    if q.dot then
        row.dot:ClearAllPoints()
        row.dot:SetPoint("LEFT", row, "LEFT", x, 0)
        row.dot:SetVertexColor(q.dot[1], q.dot[2], q.dot[3])
        row.dot:Show()
        x = x + 14
    end
    if q.icon then
        row.icon:SetTexture(q.icon)
        row.icon:SetWidth(16)
        row.icon:SetHeight(16)
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.icon:ClearAllPoints()
        row.icon:SetPoint("LEFT", row, "LEFT", x, 0)
        row.icon:Show()
        x = x + 19
    end
    row.text:SetPoint("LEFT", row, "LEFT", x, 0)
    row.text:SetWidth(LIST_W - x - (q.tagW or 76))
    row.text:SetText(q.text or "")
    local c = q.color or STYLE.Row
    if q.dim then
        row.text:SetTextColor(AL.FADED[1], AL.FADED[2], AL.FADED[3])
    elseif q.color then row.text:SetTextColor(c[1], c[2], c[3]) else row.text:SetTextColor(STYLE.Row[3], STYLE.Row[4], STYLE.Row[5]) end
    row.tag:SetText(q.tag or "")
    if q.tagColor then row.tag:SetTextColor(q.tagColor[1], q.tagColor[2], q.tagColor[3]) end
end

UpdateList = function()
    local items = ui.items or {}
    local n = tgetn(items)
    FauxScrollFrame_Update(listScroll, n, ROWS, ROW_H)
    local offset = FauxScrollFrame_GetOffset(listScroll) or 0
    ui.hl:Hide()
    for i = 1, ROWS do
        local row = rows[i]
        local q = items[i + offset]
        if q then
            FillRow(row, q)
            row:Show()
            if ui.sel and ui.sel == KeyOf(q) then
                ui.hl:ClearAllPoints()
                ui.hl:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
                ui.hl:Show()
            end
        else
            row.q = nil
            row:Hide()
        end
    end
end
AL.UpdateList = function() UpdateList() end

-- ------------------------------------------------------------
-- buttons on the right page
-- ------------------------------------------------------------

function AL.SetButton(i, text, enabled)
    local b = ui.btn[i]
    if not text then
        b:Hide()
        return
    end
    b:SetText(text)
    if enabled then b:Enable() else b:Disable() end
    b:Show()
end

local function UpdateButtons()
    for i = 1, 4 do ui.btn[i]:Hide() end
    ui.count:Hide()
    ui.minus:Hide()
    ui.plus:Hide()
    local p = Page()
    if p.Buttons then p.Buttons(ui.selQ) end
end
AL.UpdateButtons = UpdateButtons

-- the count box (how many to make): shown by a page that wants it, left of the buttons
function AL.ShowCount(n)
    ui.count:Show()
    ui.minus:Show()
    ui.plus:Show()
    if n then ui.count:SetText(n) end
end
function AL.Count()
    return mmax(1, mmin(100, tonumber(ui.count:GetText() or "") or 1))
end

ShowDetail = function(scrollTop)
    ClearDetail()
    local q = ui.selQ
    local p = Page()
    if q and p.Detail then p.Detail(q)
    elseif p.Intro then p.Intro() end
    FinishDetail(scrollTop)
    UpdateButtons()
end
AL.ShowDetail = function(scrollTop) ShowDetail(scrollTop) end

local function UpdateHeader()
    local p = Page()
    local title, sub, counter
    if p.Header then title, sub, counter = p.Header() end
    LP.title:SetText(title or "")
    ui.sub:SetText(sub or "")
    ui.counter:SetText(counter or "")
    -- the name on the frame, the picture in the ring and beside the heading, the rank bar
    local look = p.Look and p.Look() or {}
    local pic = look.portrait or (F.TEX .. "portrait-book")
    F.SetTitle(W, look.title or "Artisan's Ledger")
    F.SetPortrait(W, pic, look.round)
    LP.title:SetPicture(pic, look.round)
    if look.rank then
        ui.rank:SetValue(look.rank, look.max)
        ui.rank:SetText(look.rank .. " / " .. look.max)
        ui.rank:Show()
        ui.sub:SetWidth(HALF - 290)
    else
        ui.rank:Hide()
        ui.sub:SetWidth(HALF - 110)
    end
    if p.FilterMenu and (not p.HasFilter or p.HasFilter()) then ui.filter:Show() else ui.filter:Hide() end
end

-- 1.1: a page may lay out both pages itself (the professions' banners): then the list, the
-- text and the search are put away, and the page draws its spread
local function Spread(p)
    local spread = p.IsSpread and p.IsSpread() and true or false
    for i = 1, 3 do
        local other = AL.pages[i]
        if other and other.DrawSpread and (other ~= p or not spread) then other.DrawSpread(false) end
    end
    if spread then
        listScroll:Hide()
        detailScroll:Hide()
        ui.search:Hide()
        ui.filter:Hide()
    else
        detailScroll:Show()
        ui.search:Show()
    end
    ui.spread = spread
    return spread
end

Refresh = function()
    if not W:IsVisible() then return end
    local p = Page()
    if Spread(p) then
        ui.items = {}
        ui.sel, ui.selQ = nil, nil
        UpdateHeader()
        ui.filter:Hide()
        UpdateList()
        listScroll:Hide()
        ClearDetail()
        UpdateButtons()
        p.DrawSpread(true)
        return
    end
    local words = SearchWords()
    ui.searching = tgetn(words) > 0
    ui.items = p.Items and p.Items(words) or {}
    local q = FindItem(ui.sel)
    if not q and p.autoSelect then
        for i = 1, tgetn(ui.items) do
            if not ui.items[i].isHeader and not ui.items[i].noSelect then
                q = ui.items[i]
                break
            end
        end
    end
    ui.selQ = q
    ui.sel = q and KeyOf(q) or nil
    if q and p.Select then p.Select(q) end
    UpdateHeader()
    UpdateList()
    ShowDetail(false)
end
AL.Refresh = function() Refresh() end

local function Select(q)
    if q and (q.isHeader or q.noSelect) then return end
    ui.sel = q and KeyOf(q) or nil
    ui.selQ = q
    local p = Page()
    if q and p.Select then p.Select(q) end
    UpdateHeader()
    UpdateList()
    ShowDetail(true)
end
AL.Select = Select

-- select by key, scrolled into view (after the page's list changed)
function AL.SelectKey(key)
    ui.sel = key
    Refresh()
    local _, pos = FindItem(key)
    if pos then
        ScrollTo(pos)
        UpdateList()
    end
end

local function RowClick()
    local q = this.q
    if not q then return end
    if q.isHeader then
        local c = AL.Settings().collapsed
        if c[q.ckey] then c[q.ckey] = nil else c[q.ckey] = true end
        Refresh()
        return
    end
    local p = Page()
    if p.RowClick and p.RowClick(q, arg1) then return end
    PlaySound("igMainMenuOptionCheckBoxOn")
    Select(q)
end

local function RowEnter()
    local p = Page()
    if this.q and p.RowTip then
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        if p.RowTip(this.q) then GameTooltip:Show() else GameTooltip:Hide() end
    end
end

-- ------------------------------------------------------------
-- building it
-- ------------------------------------------------------------

local function BuildTop()
    -- the wood band: search and filter over the left page, the count at its end,
    -- a running head over the right page
    local band = BOOK.band
    local search = F.Search("ArtisansLedgerSearch", band, 210, "Search...")
    search:SetPoint("LEFT", band, "LEFT", 62, 0)
    search:SetScript("OnTextChanged", function()
        F.SearchChanged(this)
        if not ui.quiet then
            ResetScroll()
            Refresh()
        end
    end)
    ui.search = search

    local filter = F.MenuButton("ArtisansLedgerFilter", band, "Filter", 88)
    filter:SetPoint("LEFT", search, "RIGHT", 12, 0)
    ui.filter = filter
    ui.menu = CreateFrame("Frame", "ArtisansLedgerFilterMenu", LP, "UIDropDownMenuTemplate")
    filter:SetScript("OnClick", function()
        local p = Page()
        if not p.FilterMenu then return end
        UIDropDownMenu_Initialize(ui.menu, p.FilterMenu, "MENU")
        ToggleDropDownMenu(1, nil, ui.menu, "ArtisansLedgerFilter", 0, 0)
    end)

    ui.counter = band:CreateFontString(nil, "OVERLAY")
    F.Pen(ui.counter, 11, 0.93, 0.84, 0.66)
    ui.counter:SetPoint("RIGHT", band, "LEFT", HALF - 30, 0)
    ui.counter:SetJustifyH("RIGHT")

    ui.sub = band:CreateFontString(nil, "OVERLAY")
    F.Pen(ui.sub, 11, 0.93, 0.84, 0.66)
    ui.sub:SetPoint("LEFT", band, "LEFT", HALF + 36, 0)
    ui.sub:SetWidth(HALF - 110)
    ui.sub:SetHeight(14)
    ui.sub:SetJustifyH("LEFT")

    -- the rank of the open trade, on the band over the right page
    ui.rank = F.Bar(band, 200, 16)
    ui.rank:SetPoint("RIGHT", band, "RIGHT", -40, 0)
    ui.rank:Hide()
end

local function BuildList()
    listScroll = CreateFrame("ScrollFrame", "ArtisansLedgerList", LP, "FauxScrollFrameTemplate")
    listScroll:SetWidth(LIST_W)
    listScroll:SetHeight(LIST_H)
    listScroll:SetPoint("TOPLEFT", LP, "TOPLEFT", LIST_X, LIST_Y)
    listScroll:SetScript("OnVerticalScroll", function()
        FauxScrollFrame_OnVerticalScroll(ROW_H, UpdateList)
    end)
    Track(listScroll)

    -- the chosen row: a light patch, and a thin gold line under it
    ui.hl = CreateFrame("Frame", nil, LP)
    ui.hl:SetFrameLevel(LP:GetFrameLevel())   -- under the rows
    ui.hl:SetWidth(LIST_W)
    ui.hl:SetHeight(ROW_H)
    local hlTex = F.Glow(ui.hl, "BACKGROUND")
    hlTex:SetPoint("TOPLEFT", ui.hl, "TOPLEFT", -10, 4)
    hlTex:SetPoint("BOTTOMRIGHT", ui.hl, "BOTTOMRIGHT", 10, -4)
    hlTex:SetAlpha(0.95)
    local line = ui.hl:CreateTexture(nil, "BORDER")
    line:SetTexture(0.55, 0.36, 0.10, 0.55)
    line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT", ui.hl, "BOTTOMLEFT", 4, 0)
    line:SetPoint("BOTTOMRIGHT", ui.hl, "BOTTOMRIGHT", -4, 0)
    ui.hl:Hide()

    for i = 1, ROWS do
        local row = CreateFrame("Button", "ArtisansLedgerRow" .. i, LP)
        row:SetWidth(LIST_W)
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT", LP, "TOPLEFT", LIST_X, LIST_Y - (i - 1) * ROW_H)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        local over = F.Glow(row, "HIGHLIGHT")
        over:SetAllPoints(row)
        over:SetAlpha(0.45)
        -- 1.1.2: a heading sits on a thin strip, like the professions' banners
        row.strip = F.Strip(row)
        row.strip:Hide()
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
        row.dot = row:CreateTexture(nil, "ARTWORK")
        row.dot:SetTexture(AL.DOT_TEX)
        row.dot:SetWidth(9)
        row.dot:SetHeight(9)
        row.dot:Hide()
        row.text = row:CreateFontString(nil, "ARTWORK")
        Pen(row.text, "Row")
        row.text:SetJustifyH("LEFT")
        row.text:SetHeight(ROW_H)
        row.text:SetWidth(LIST_W - 100)
        row.tag = row:CreateFontString(nil, "ARTWORK")
        Pen(row.tag, "Tag")
        row.tag:SetJustifyH("RIGHT")
        row.tag:SetPoint("RIGHT", row, "RIGHT", -2, 0)
        row:Hide()
        row:SetScript("OnClick", RowClick)
        row:SetScript("OnEnter", RowEnter)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rows[i] = row
    end
end

local function BuildPage()
    detailScroll = CreateFrame("ScrollFrame", "ArtisansLedgerPage", RP, "UIPanelScrollFrameTemplate")
    detailScroll:SetWidth(PAGE_W)
    detailScroll:SetHeight(PAGE_H)
    detailScroll:SetPoint("TOPLEFT", RP, "TOPLEFT", TEXT_X, TEXT_Y)
    Track(detailScroll)
    detailChild = CreateFrame("Frame", "ArtisansLedgerPageChild", detailScroll)
    detailChild:SetWidth(PAGE_W)
    detailChild:SetHeight(100)
    detailScroll:SetScrollChild(detailChild)
end

local function BuildButtons()
    ui.btn = {}
    for i = 1, 4 do
        local b = AL.Button("ArtisansLedgerButton" .. i, "", 100, RP)
        b:SetPoint("BOTTOMLEFT", RP, "BOTTOMLEFT", TEXT_X + (i - 1) * 104, 22)
        b:SetID(i)
        b:SetScript("OnClick", function()
            local p = Page()
            if p.Click then p.Click(this:GetID(), ui.selQ) end
        end)
        b:Hide()
        ui.btn[i] = b
    end
    -- how many to make: [-] [ n ] [+], left of the buttons on the trades page
    local count = AL.InkLine("ArtisansLedgerCount", RP, 40, "")
    count:SetPoint("BOTTOMLEFT", RP, "BOTTOMLEFT", TEXT_X + 28, 24)
    if count.SetNumeric then count:SetNumeric(true) end
    if count.SetMaxLetters then count:SetMaxLetters(3) end
    if count.SetJustifyH then count:SetJustifyH("CENTER") end
    count:SetText("1")
    count:Hide()
    ui.count = count
    local function step(name, label, x, d)
        local b = F.Square(name, RP, label == "-" and "back" or "next", 22)
        b:SetPoint("BOTTOMLEFT", RP, "BOTTOMLEFT", x, 23)
        b:SetScript("OnClick", function()
            count:SetText(mmax(1, mmin(100, AL.Count() + d)))
        end)
        b:Hide()
        return b
    end
    ui.minus = step("ArtisansLedgerMinus", "-", TEXT_X, -1)
    ui.plus = step("ArtisansLedgerPlus", "+", TEXT_X + 74, 1)
end

-- ------------------------------------------------------------
-- tabs under the book, and opening it
-- ------------------------------------------------------------


-- (an open trade stays open while you read the other tabs; closing the book ends it)
local function SelectTab(id)
    ui.tab = id
    F.SelectTab(W, id)
    if ui.shownTab ~= id then
        ui.sel, ui.selQ = nil, nil
        ui.quiet = true
        ui.search:SetText("")
        ui.quiet = false
        ui.search:ClearFocus()
        ResetScroll()
        ui.shownTab = id
        local p = AL.pages[id]
        if p and p.Enter then p.Enter() end
    end
    Refresh()
end
AL.SelectTab = SelectTab

local function BuildTabs()
    F.Tabs(W, { "Professions", "Skills", "Reputation" }, function(id) SelectTab(id) end)
    F.SelectTab(W, AL.TAB_TRADES)
end

BuildTop()
BuildList()
BuildPage()
BuildButtons()
BuildTabs()

-- Ctrl + mouse wheel: bigger or smaller, where it is
local function ScaleBy(delta)
    local s = AL.Settings()
    local old = W:GetScale() or 1
    local new = mfloor((old + (delta > 0 and 0.05 or -0.05)) * 100 + 0.5) / 100
    new = mmax(0.6, mmin(1.5, new))
    if new == old then return end
    local x, y = W:GetCenter()
    W:SetScale(new)
    s.scale = new
    if x and y then
        x, y = x * old / new, y * old / new
        W:ClearAllPoints()
        W:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
        s.point, s.relPoint, s.x, s.y = "CENTER", "BOTTOMLEFT", x, y
    end
end
local function WheelScales(f)
    local base = f:GetScript("OnMouseWheel")
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function()
        if IsControlKeyDown() then ScaleBy(arg1 or 0)
        elseif base then base() end
    end)
end
WheelScales(W)
WheelScales(listScroll)
WheelScales(detailScroll)

local function Place()
    local s = AL.Settings()
    W:ClearAllPoints()
    if s.point then
        W:SetPoint(s.point, UIParent, s.relPoint or s.point, s.x or 0, s.y or 0)
    else
        W:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    end
    W:SetScale(s.scale or 1)
end

-- one book open at a time: the Innkeeper Rumors book closes when this one opens
local function OtherBook() return getglobal("InnkeeperRumorsWindow") end

function AL.Open(tab)
    tab = tab or ui.tab
    if not W:IsShown() then
        local other = OtherBook()
        if other and other:IsShown() then other:Hide() end
        Place()
        W:Show()
    end
    SelectTab(tab)
end

function AL.Toggle(tab)
    tab = tab or ui.tab
    if W:IsShown() and ui.tab == tab then W:Hide() else AL.Open(tab) end
end

W:SetScript("OnShow", function()
    PlaySound("igSpellBookOpen")
end)
W:SetScript("OnHide", function()
    PlaySound("igSpellBookClose")
    if ui.search then ui.search:ClearFocus() end
    if ui.count then ui.count:ClearFocus() end
    for i = 1, 3 do
        local p = AL.pages[i]
        if p and p.Leave then p.Leave() end
        if p and p.DrawSpread then p.DrawSpread(false) end
    end
    ui.shownTab = nil
    CloseDropDownMenus()
end)

-- and the other way round: when the Innkeeper Rumors book opens, this one closes
local hookOther = CreateFrame("Frame")
hookOther:RegisterEvent("PLAYER_LOGIN")
hookOther:SetScript("OnEvent", function()
    local other = OtherBook()
    if not other then return end
    local base = other:GetScript("OnShow")
    other:SetScript("OnShow", function()
        if W:IsShown() then W:Hide() end
        if base then base() end
    end)
end)

-- an event from a page's game data: refresh if that page is open
function AL.Changed(tab)
    if W:IsVisible() and ui.tab == tab then Refresh() end
end
