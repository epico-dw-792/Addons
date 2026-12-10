--[[
    Folio 1.0 - the look shared by Innkeeper Rumors, Adventurer's Journal and Artisan's Ledger

    A window in dark metal with a gold portrait ring, a red close button, tabs hanging under
    it, and inside it an open book: wood band, two parchment pages, a ribbon in the fold.
    And the small things that go on the pages: headings with a curled rule, red buttons, a
    search line, thin scroll bars, gold icon frames, progress bars.

    The art comes from ModernUIClassic by vegeta1k95 (GPL-3), who took it from Blizzard's own
    modern interface; here it is cut to sizes the 1.12 client can load.

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

Folio = Folio or {}
local F = Folio
F.version = 1

local TEX = "Interface\\AddOns\\Folio\\Textures\\"
F.TEX = TEX
F.FONT = "Fonts\\FRIZQT__.TTF"
F.MORPH = "Fonts\\MORPHEUS.TTF"

local tinsert, tgetn = table.insert, table.getn
local mmax, mfloor = math.max, math.floor

-- ink on the parchment, and the gold of the frame
F.INK = { 0.141, 0.118, 0.078 }
F.GOLD = { 1, 0.82, 0 }

-- ------------------------------------------------------------
-- the atlas: { file, left, right, top, bottom }
-- ------------------------------------------------------------

local A = {
    -- the metal frame
    cornerPortrait = { "metal-corners", 0.001953, 0.294922, 0.298828, 0.591797 },
    cornerTL       = { "metal-corners", 0.001953, 0.294922, 0.001953, 0.294922 },
    cornerTR       = { "metal-corners", 0.298828, 0.591797, 0.001953, 0.294922 },
    cornerBL       = { "metal-corners", 0.298828, 0.423828, 0.298828, 0.423828 },
    cornerBR       = { "metal-corners", 0.427734, 0.552734, 0.298828, 0.423828 },
    edgeTop        = { "metal-edges", 0, 1, 0.003906, 0.589844 },
    edgeBottom     = { "metal-edges", 0, 0.5, 0.597656, 0.847656 },
    edgeLeft       = { "metal-sides", 0.001953, 0.294922, 0, 1 },
    edgeRight      = { "metal-sides", 0.298828, 0.591797, 0, 1 },
    streaks        = { "metal-streaks", 0, 1, 0.007812, 0.343750 },
    -- the red close button
    exitUp         = { "button-close", 0.152344, 0.292969, 0.007812, 0.304688 },
    exitDown       = { "button-close", 0.152344, 0.292969, 0.632812, 0.929688 },
    exitGlow       = { "button-close", 0.449219, 0.589844, 0.007812, 0.304688 },
    -- tabs hanging under the window
    tabL           = { "tab", 0.015625, 0.562500, 0.816406, 0.957031 },
    tabM           = { "tab", 0.000000, 0.015625, 0.175781, 0.316406 },
    tabR           = { "tab", 0.015625, 0.593750, 0.667969, 0.808594 },
    tabLOn         = { "tab", 0.015625, 0.562500, 0.496094, 0.660156 },
    tabMOn         = { "tab", 0.000000, 0.015625, 0.003906, 0.167969 },
    tabROn         = { "tab", 0.015625, 0.593750, 0.324219, 0.488281 },
    -- the red button: normal, pressed, disabled
    redL           = { "button-red", 0.570312, 0.792969, 0.00, 0.25 },
    redM           = { "button-red", 0.792969, 0.917969, 0.00, 0.25 },
    redR           = { "button-red", 0.000000, 0.570312, 0.00, 0.25 },
    redLDown       = { "button-red", 0.570312, 0.792969, 0.25, 0.50 },
    redMDown       = { "button-red", 0.792969, 0.917969, 0.25, 0.50 },
    redRDown       = { "button-red", 0.000000, 0.570312, 0.25, 0.50 },
    redLOff        = { "button-red", 0.570312, 0.792969, 0.50, 0.75 },
    redMOff        = { "button-red", 0.792969, 0.917969, 0.50, 0.75 },
    redROff        = { "button-red", 0.000000, 0.570312, 0.50, 0.75 },
    redGlow        = { "button-red", 0.000000, 0.861328, 0.75, 1.00 },
    -- the dark square button and its gold arrows; the dropdown bar
    squareUp       = { "dropdown", 0.841797, 0.994141, 0.001953, 0.154297 },
    squareOver     = { "dropdown", 0.783203, 0.935547, 0.166016, 0.318359 },
    squareDown     = { "dropdown", 0.158203, 0.310547, 0.673828, 0.826172 },
    squareOff      = { "dropdown", 0.626953, 0.779297, 0.166016, 0.318359 },
    dropL          = { "dropdown", 0.841797, 0.912109, 0.001953, 0.154297 },
    dropM          = { "dropdown", 0.912109, 0.923828, 0.001953, 0.154297 },
    dropR          = { "dropdown", 0.923828, 0.994141, 0.001953, 0.154297 },
    dropLOver      = { "dropdown", 0.783203, 0.853516, 0.166016, 0.318359 },
    dropMOver      = { "dropdown", 0.853516, 0.865234, 0.166016, 0.318359 },
    dropROver      = { "dropdown", 0.865234, 0.935547, 0.166016, 0.318359 },
    arrowBack      = { "dropdown", 0.767578, 0.833984, 0.357422, 0.423828 },
    arrowNext      = { "dropdown", 0.908203, 0.974609, 0.357422, 0.423828 },
    arrowNextOff   = { "dropdown", 0.767578, 0.833984, 0.462891, 0.529297 },
    -- the search line
    searchL        = { "search", 0.000000, 0.062500, 0.000, 0.620 },
    searchR        = { "search", 0.937500, 1.000000, 0.000, 0.620 },
    searchM        = { "search", 0.062500, 0.937500, 0.000, 0.620 },
    searchIcon     = { "search", 0.000000, 0.093750, 0.625, 1.000 },
    searchClear    = { "search", 0.093750, 0.171875, 0.625, 0.9375 },
    -- the thin scroll bar
    trackTop       = { "scroll-ends", 0.164062, 0.226562, 0.609375, 0.734375 },
    trackBottom    = { "scroll-ends", 0.085938, 0.148438, 0.765625, 0.890625 },
    trackMid       = { "scroll-track", 0.015625, 0.140625, 0.000000, 0.000977 },
    arrowUp        = { "scroll-ends", 0.687500, 0.820312, 0.015625, 0.187500 },
    arrowUpOver    = { "scroll-ends", 0.390625, 0.523438, 0.218750, 0.390625 },
    arrowDown      = { "scroll-ends", 0.242188, 0.375000, 0.812500, 0.984375 },
    arrowDownOver  = { "scroll-ends", 0.539062, 0.671875, 0.015625, 0.187500 },
    thumbTop       = { "scroll-thumb-ends", 0.312500, 0.437500, 0.843750, 0.968750 },
    thumbBottom    = { "scroll-thumb-ends", 0.609375, 0.734375, 0.484375, 0.609375 },
    thumbMid       = { "scroll-thumb", 0.484375, 0.609375, 0.000977, 0.699219 },
    -- the quest tracker's small gold plus and minus
    plus           = { "tracker", 0.958008, 0.989258, 0.314453, 0.376953 },
    minus          = { "tracker", 0.965820, 0.997070, 0.115234, 0.177734 },
}
F.A = A

-- a texture from the atlas
function F.Tex(t, key)
    local a = A[key]
    t:SetTexture(TEX .. a[1])
    t:SetTexCoord(a[2], a[3], a[4], a[5])
    return t
end
local Tex = F.Tex

-- a texture from a part of a file, by its pixels
function F.Cut(t, file, W, H, x, y, w, h)
    t:SetTexture(TEX .. file)
    t:SetTexCoord(x / W, (x + w) / W, y / H, (y + h) / H)
    return t
end
local Cut = F.Cut

local function New(parent, layer, key)
    local t = parent:CreateTexture(nil, layer or "ARTWORK")
    if key then Tex(t, key) end
    return t
end
F.New = New

function F.Pen(fs, size, r, g, b, font, flags)
    fs:SetFontObject(GameFontNormal)
    if flags then fs:SetFont(font or F.FONT, size or 12, flags) else fs:SetFont(font or F.FONT, size or 12) end
    if fs.SetShadowOffset then fs:SetShadowOffset(0, 0) end
    fs:SetTextColor(r or F.GOLD[1], g or F.GOLD[2], b or F.GOLD[3])
    return fs
end
local Pen = F.Pen

-- ------------------------------------------------------------
-- the window
-- ------------------------------------------------------------

local TITLE_H = 21   -- the metal title bar; the inside of the window starts below it
F.TITLE_H = TITLE_H

local function Chrome(W, portrait)
    local c = CreateFrame("Frame", nil, W)
    c:SetAllPoints(W)
    c:SetFrameLevel(W:GetFrameLevel() + 30)
    W.chrome = c
    local tl = New(c, "ARTWORK", portrait and "cornerPortrait" or "cornerTL")
    tl:SetWidth(75) tl:SetHeight(75)
    tl:SetPoint("TOPLEFT", W, "TOPLEFT", portrait and -13 or -8, 16)
    local tr = New(c, "ARTWORK", "cornerTR")
    tr:SetWidth(75) tr:SetHeight(75)
    tr:SetPoint("TOPRIGHT", W, "TOPRIGHT", 4, 16)
    local bl = New(c, "ARTWORK", "cornerBL")
    bl:SetWidth(32) bl:SetHeight(32)
    bl:SetPoint("BOTTOMLEFT", W, "BOTTOMLEFT", portrait and -13 or -8, -3)
    local br = New(c, "ARTWORK", "cornerBR")
    br:SetWidth(32) br:SetHeight(32)
    br:SetPoint("BOTTOMRIGHT", W, "BOTTOMRIGHT", 4, -3)
    local top = New(c, "ARTWORK", "edgeTop")
    top:SetHeight(75)
    top:SetPoint("TOPLEFT", tl, "TOPRIGHT", 0, 0)
    top:SetPoint("TOPRIGHT", tr, "TOPLEFT", 0, 0)
    local bottom = New(c, "ARTWORK", "edgeBottom")
    bottom:SetHeight(32)
    bottom:SetPoint("BOTTOMLEFT", bl, "BOTTOMRIGHT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT", 0, 0)
    local left = New(c, "ARTWORK", "edgeLeft")
    left:SetWidth(75)
    left:SetPoint("TOPLEFT", tl, "BOTTOMLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", bl, "TOPLEFT", 0, 0)
    local right = New(c, "ARTWORK", "edgeRight")
    right:SetWidth(75)
    right:SetPoint("TOPRIGHT", tr, "BOTTOMRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT", 0, 0)
    return c
end

-- the red X in the corner
function F.CloseButton(W, name)
    local b = CreateFrame("Button", name, W)
    b:SetWidth(24)
    b:SetHeight(24)
    b:SetPoint("TOPRIGHT", W, "TOPRIGHT", 1, 0)
    b:SetFrameLevel(W:GetFrameLevel() + 40)
    local face = New(b, "ARTWORK", "exitUp")
    face:SetAllPoints(b)
    local glow = New(b, "OVERLAY", "exitGlow")
    glow:SetAllPoints(b)
    glow:SetBlendMode("ADD")
    glow:SetAlpha(0.6)
    glow:Hide()
    b:SetScript("OnMouseDown", function() Tex(face, "exitDown") end)
    b:SetScript("OnMouseUp", function() Tex(face, "exitUp") end)
    b:SetScript("OnEnter", function() glow:Show() end)
    b:SetScript("OnLeave", function()
        glow:Hide()
        Tex(face, "exitUp")
    end)
    b:SetScript("OnClick", function() W:Hide() end)
    return b
end

--[[ F.Dress(W, opts): the frame, ring, title and close button on a window that exists.
     opts: width (for the title), title, portrait (texture path), round (a square icon: cut it
     round), noPortrait, body ("rock" = a dark stone inside), streaks. ]]
function F.Dress(W, opts)
    opts = opts or {}
    local name = W:GetName()
    if opts.body == "rock" then
        local rock = W:CreateTexture(nil, "BACKGROUND")
        rock:SetTexture(TEX .. "rock")
        rock:SetPoint("TOPLEFT", W, "TOPLEFT", 2, -TITLE_H)
        rock:SetPoint("BOTTOMRIGHT", W, "BOTTOMRIGHT", -2, 2)
        W.body = rock
    end
    -- the dark of the title bar, behind the metal
    local bar = W:CreateTexture(nil, "BACKGROUND")
    bar:SetTexture(0.06, 0.05, 0.05, 1)
    bar:SetPoint("TOPLEFT", W, "TOPLEFT", 2, -1)
    bar:SetPoint("TOPRIGHT", W, "TOPRIGHT", -2, -1)
    bar:SetHeight(TITLE_H)
    if opts.streaks then
        local st = New(W, "BORDER", "streaks")
        st:SetPoint("TOPLEFT", W, "TOPLEFT", 6, -TITLE_H)
        st:SetPoint("TOPRIGHT", W, "TOPRIGHT", -2, -TITLE_H)
        st:SetHeight(43)
    end

    local c = Chrome(W, not opts.noPortrait)
    if not opts.noPortrait then
        -- the picture in the ring, under the metal
        local disc = c:CreateTexture(nil, "BACKGROUND")
        disc:SetTexture(TEX .. "disc")
        disc:SetWidth(57)
        disc:SetHeight(57)
        disc:SetPoint("CENTER", W, "TOPLEFT", 25, -22)
        W.portraitDisc = disc
        local p = c:CreateTexture(name .. "Portrait", "BORDER")
        p:SetWidth(57)
        p:SetHeight(57)
        p:SetPoint("CENTER", W, "TOPLEFT", 25, -22)
        W.portrait = p
        W.portraitName = name .. "Portrait"
        if opts.portrait then F.SetPortrait(W, opts.portrait, opts.round) end
    end

    local title = c:CreateFontString(nil, "OVERLAY")
    Pen(title, 12)
    title:SetPoint("TOP", W, "TOP", 0, -5)
    title:SetWidth((opts.width or W:GetWidth() or 400) - 140)
    title:SetHeight(14)
    title:SetText(opts.title or "")
    W.title = title

    W.close = F.CloseButton(W, name .. "Close")
    return W
end

--[[ F.Window(name, opts): a new framed window (hidden), on the DIALOG layer by default.
     opts as for F.Dress, and height, strata. ]]
function F.Window(name, opts)
    opts = opts or {}
    local W = CreateFrame("Frame", name, UIParent)
    W:SetWidth(opts.width or 400)
    W:SetHeight(opts.height or 400)
    W:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    W:SetFrameStrata(opts.strata or "DIALOG")
    if W.SetToplevel then W:SetToplevel(true) end
    W:SetMovable(true)
    W:EnableMouse(true)
    if W.SetClampedToScreen then W:SetClampedToScreen(true) end
    W:Hide()
    return F.Dress(W, opts)
end

function F.SetTitle(W, text)
    if W.title then W.title:SetText(text or "") end
end

-- the picture in the ring: a round picture as it is, or a square icon cut round
function F.SetPortrait(W, path, round)
    local p = W.portrait
    if not p or not path then return end
    -- only when it changes (a round portrait is made anew each time)
    if W.portraitPath == path and W.portraitRound == round then return end
    W.portraitPath, W.portraitRound = path, round
    -- every picture the same size: Folio's pictures are drawn on their own dark disc at four
    -- fifths; a game icon cut round is made that size, on the disc under it
    local size = round and 45 or 57
    p:SetWidth(size)
    p:SetHeight(size)
    if round and SetPortraitToTexture then
        SetPortraitToTexture(W.portraitName, path)
    else
        p:SetTexture(path)
    end
    p:SetTexCoord(0, 1, 0, 1)
end

-- ------------------------------------------------------------
-- tabs hanging under the window
-- ------------------------------------------------------------

local function PaintTab(t, on)
    Tex(t.l, on and "tabLOn" or "tabL")
    Tex(t.m, on and "tabMOn" or "tabM")
    Tex(t.r, on and "tabROn" or "tabR")
    t:SetHeight(on and 36 or 31)
    t.label:ClearAllPoints()
    t.label:SetPoint("CENTER", t, "CENTER", -2, on and 2 or 4)
    if on then t.label:SetTextColor(1, 1, 1) else t.label:SetTextColor(F.GOLD[1], F.GOLD[2], F.GOLD[3]) end
end

--[[ F.Tabs(W, labels, onClick): tabs under W, from the left. Returns the list.
     onClick(id) is called on a click; F.SelectTab(W, id) shows which one is open. ]]
function F.Tabs(W, labels, onClick)
    W.tabs = {}
    local prev
    for i = 1, tgetn(labels) do
        local t = CreateFrame("Button", W:GetName() .. "Tab" .. i, W)
        t:SetID(i)
        t:SetHeight(31)
        t:SetFrameLevel(W:GetFrameLevel() + 1)
        t.l = t:CreateTexture(nil, "BACKGROUND")
        t.l:SetWidth(35)
        t.l:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0)
        t.l:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
        t.r = t:CreateTexture(nil, "BACKGROUND")
        t.r:SetWidth(37)
        t.r:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, 0)
        t.r:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", 0, 0)
        t.m = t:CreateTexture(nil, "BACKGROUND")
        t.m:SetPoint("TOPLEFT", t.l, "TOPRIGHT", 0, 0)
        t.m:SetPoint("BOTTOMRIGHT", t.r, "BOTTOMLEFT", 0, 0)
        t.label = t:CreateFontString(nil, "OVERLAY")
        Pen(t.label, 10)
        t.label:SetText(labels[i])
        t:SetWidth(mmax(98, (t.label:GetStringWidth() or 60) + 40))
        if prev then
            t:SetPoint("TOPLEFT", prev, "TOPRIGHT", -7, 0)
        else
            t:SetPoint("TOPLEFT", W, "BOTTOMLEFT", 23, 1)
        end
        t:SetScript("OnEnter", function() this.label:SetTextColor(1, 1, 1) end)
        t:SetScript("OnLeave", function()
            if W.selectedTab ~= this:GetID() then this.label:SetTextColor(F.GOLD[1], F.GOLD[2], F.GOLD[3]) end
        end)
        t:SetScript("OnClick", function()
            PlaySound("igCharacterInfoTab")
            if onClick then onClick(this:GetID()) end
        end)
        PaintTab(t, false)
        W.tabs[i] = t
        prev = t
    end
    return W.tabs
end

function F.SelectTab(W, id)
    W.selectedTab = id
    for i = 1, tgetn(W.tabs or {}) do PaintTab(W.tabs[i], i == id) end
end

function F.ShowTab(W, id, shown)
    local t = W.tabs and W.tabs[id]
    if not t then return end
    if shown then t:Show() else t:Hide() end
end

-- ------------------------------------------------------------
-- the open book inside a window
-- ------------------------------------------------------------

F.BAND_H = 34
--[[ F.Book(W): the wood band under the title bar and the two pages (the ribbon in the fold is
     painted into the pages).
     Returns { band = a frame over the band, left = a frame over the left page,
     right = a frame over the right page }. ]]
function F.Book(W)
    local bandH = F.BAND_H
    local band = W:CreateTexture(nil, "BACKGROUND")
    band:SetTexture(TEX .. "book-band")
    band:SetTexCoord(0, 1, 0, 37 / 64)
    band:SetPoint("TOPLEFT", W, "TOPLEFT", 2, -TITLE_H)
    band:SetPoint("TOPRIGHT", W, "TOPRIGHT", -2, -TITLE_H)
    band:SetHeight(bandH)
    local half = (W:GetWidth() - 4) / 2
    local left = W:CreateTexture(nil, "BORDER")
    left:SetTexture(TEX .. "book-left")
    left:SetTexCoord(0, 805 / 1024, 0, 807 / 1024)
    left:SetPoint("TOPLEFT", W, "TOPLEFT", 2, -TITLE_H - bandH + 3)
    left:SetPoint("BOTTOMLEFT", W, "BOTTOMLEFT", 2, 2)
    left:SetWidth(half)
    local right = W:CreateTexture(nil, "BORDER")
    right:SetTexture(TEX .. "book-right")
    right:SetTexCoord(0, 809 / 1024, 0, 807 / 1024)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", W, "BOTTOMRIGHT", -2, 2)

    local function Over(region, x)
        local f = CreateFrame("Frame", nil, W)
        f:SetPoint("TOPLEFT", region, "TOPLEFT", 0, 0)
        f:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 0, 0)
        f:SetFrameLevel(W:GetFrameLevel() + 2)
        return f
    end
    local book = { bandTex = band, leftTex = left, rightTex = right }
    book.band = Over(band)
    book.band:SetFrameLevel(W:GetFrameLevel() + 3)
    book.left = Over(left)
    book.right = Over(right)
    book.half = half
    W.book = book
    return book
end

-- ------------------------------------------------------------
-- buttons
-- ------------------------------------------------------------

-- give a button our own label: SetText/GetText write on it
local function Label(b, size)
    local fs = b:CreateFontString(nil, "OVERLAY")
    Pen(fs, size or 12)
    fs:SetPoint("CENTER", b, "CENTER", 0, 1)
    b.label = fs
    b.SetText = function(self, t) self.label:SetText(t) end
    b.GetText = function(self) return self.label:GetText() end
    return fs
end

-- keep a button's look in step with Enable/Disable
local function Stateful(b, paint)
    local en, dis = b.Enable, b.Disable
    b.Enable = function(self)
        en(self)
        self.off = nil
        paint(self, "up")
    end
    b.Disable = function(self)
        dis(self)
        self.off = true
        if self.glow then self.glow:Hide() end
        paint(self, "off")
    end
    b:SetScript("OnMouseDown", function() if not this.off then paint(this, "down") end end)
    b:SetScript("OnMouseUp", function() if not this.off then paint(this, "up") end end)
    b:SetScript("OnEnter", function()
        if not this.off then
            if this.glow then this.glow:Show() end
            this.label:SetTextColor(1, 1, 1)
        end
        if this.tip then
            GameTooltip:SetOwner(this, "ANCHOR_TOP")
            GameTooltip:SetText(this.tip)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function()
        if this.glow then this.glow:Hide() end
        if not this.off then
            this.label:SetTextColor(F.GOLD[1], F.GOLD[2], F.GOLD[3])
            paint(this, "up")
        end
        if this.tip then GameTooltip:Hide() end
    end)
    -- hidden under the cursor: no glow or white label left behind
    b:SetScript("OnHide", function()
        if this.glow then this.glow:Hide() end
        if not this.off then paint(this, "up") end
    end)
    paint(b, "up")
end

local RED = { up = { "redL", "redM", "redR" }, down = { "redLDown", "redMDown", "redRDown" }, off = { "redLOff", "redMOff", "redROff" } }
local function PaintRed(b, state)
    local k = RED[state]
    Tex(b.l, k[1]) Tex(b.m, k[2]) Tex(b.r, k[3])
    if state == "off" then
        b.label:SetTextColor(0.55, 0.50, 0.45)
    else
        if MouseIsOver and MouseIsOver(b) then b.label:SetTextColor(1, 1, 1)
        else b.label:SetTextColor(F.GOLD[1], F.GOLD[2], F.GOLD[3]) end
        if state == "down" then
            b.label:SetPoint("CENTER", b, "CENTER", -1, 0)
        else
            b.label:SetPoint("CENTER", b, "CENTER", 0, 1)
        end
    end
end

-- a red button, as on the quest pages of the modern interface
function F.Button(name, parent, text, w, h)
    h = h or 24
    local b = CreateFrame("Button", name, parent)
    b:SetWidth(w or 100)
    b:SetHeight(h)
    local k = h / 128
    b.l = b:CreateTexture(nil, "ARTWORK")
    b.l:SetWidth(mfloor(114 * k + 0.5))
    b.l:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b.l:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    b.r = b:CreateTexture(nil, "ARTWORK")
    b.r:SetWidth(mfloor(146 * k + 0.5))
    b.r:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
    b.r:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    b.m = b:CreateTexture(nil, "BACKGROUND")
    b.m:SetPoint("TOPLEFT", b.l, "TOPRIGHT", -2, 0)
    b.m:SetPoint("BOTTOMRIGHT", b.r, "BOTTOMLEFT", 2, 0)
    -- the right piece is long: only its end is used, the middle fills the rest
    b.r:SetTexCoord(0.285, 0.570312, 0, 0.25)
    b.glow = New(b, "HIGHLIGHT", "redGlow")
    b.glow:SetPoint("TOPLEFT", b, "TOPLEFT", -4, 2)
    b.glow:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 4, -2)
    b.glow:SetBlendMode("ADD")
    b.glow:SetAlpha(0.35)
    b.glow:Hide()
    Label(b, h >= 24 and 12 or 11)
    b:SetText(text or "")
    Stateful(b, function(self, state)
        PaintRed(self, state)
        local k2 = RED[state]
        -- keep the short end of the right piece
        local a = A[k2[3]]
        self.r:SetTexCoord(0.285, a[3], a[4], a[5])
    end)
    return b
end

-- a small dark square with a gold arrow (or a sign): for "-", "+", page arrows
function F.Square(name, parent, kind, size)
    local b = CreateFrame("Button", name, parent)
    size = size or 22
    b:SetWidth(size)
    b:SetHeight(size)
    b.face = New(b, "ARTWORK", "squareUp")
    b.face:SetAllPoints(b)
    b.sign = b:CreateTexture(nil, "OVERLAY")
    b.sign:SetWidth(size * 0.55)
    b.sign:SetHeight(size * 0.55)
    b.sign:SetPoint("CENTER", b, "CENTER", 0, 0)
    if kind == "back" then Tex(b.sign, "arrowBack")
    elseif kind == "next" then Tex(b.sign, "arrowNext")
    elseif kind == "plus" then Tex(b.sign, "plus")
    elseif kind == "minus" then Tex(b.sign, "minus") end
    Label(b, 12)
    b.label:SetText("")
    Stateful(b, function(self, state)
        if state == "down" then Tex(self.face, "squareDown")
        elseif state == "off" then Tex(self.face, "squareOff")
        else Tex(self.face, "squareUp") end
        if state == "off" then self.sign:SetVertexColor(0.5, 0.5, 0.5) else self.sign:SetVertexColor(1, 1, 1) end
    end)
    local enter = b:GetScript("OnEnter")
    b:SetScript("OnEnter", function()
        if not this.off then Tex(this.face, "squareOver") end
        enter()
    end)
    return b
end

-- the dark bar with an arrow: a menu button ("Filter")
function F.MenuButton(name, parent, text, w)
    local b = CreateFrame("Button", name, parent)
    b:SetWidth(w or 90)
    b:SetHeight(22)
    b.l = New(b, "ARTWORK", "dropL")
    b.l:SetWidth(10)
    b.l:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b.l:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    b.r = New(b, "ARTWORK", "dropR")
    b.r:SetWidth(10)
    b.r:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
    b.r:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    b.m = New(b, "ARTWORK", "dropM")
    b.m:SetPoint("TOPLEFT", b.l, "TOPRIGHT", 0, 0)
    b.m:SetPoint("BOTTOMRIGHT", b.r, "BOTTOMLEFT", 0, 0)
    b.arrow = New(b, "OVERLAY", "arrowNext")
    b.arrow:SetWidth(11)
    b.arrow:SetHeight(11)
    b.arrow:SetPoint("RIGHT", b, "RIGHT", -6, 0)
    Label(b, 11)
    b.label:ClearAllPoints()
    b.label:SetPoint("CENTER", b, "CENTER", -6, 0)
    b:SetText(text or "")
    Stateful(b, function(self, state)
        local over = state == "down"
        Tex(self.l, over and "dropLOver" or "dropL")
        Tex(self.m, over and "dropMOver" or "dropM")
        Tex(self.r, over and "dropROver" or "dropR")
        if state == "off" then Tex(self.arrow, "arrowNextOff") else Tex(self.arrow, "arrowNext") end
        self.label:ClearAllPoints()
        self.label:SetPoint("CENTER", self, "CENTER", -6, 0)
    end)
    return b
end

-- ------------------------------------------------------------
-- the search line
-- ------------------------------------------------------------

function F.Search(name, parent, w, hint)
    local e = CreateFrame("EditBox", name, parent)
    e:SetWidth(w or 180)
    e:SetHeight(20)
    e:SetAutoFocus(false)
    e:EnableMouse(true)
    e:SetFontObject(ChatFontNormal)
    if e.SetFont then e:SetFont(F.FONT, 12) end
    if e.SetShadowOffset then e:SetShadowOffset(0, 0) end
    e:SetTextColor(0.95, 0.92, 0.85)
    e:SetTextInsets(20, 18, 0, 0)
    local l = New(e, "BACKGROUND", "searchL")
    l:SetWidth(8)
    l:SetPoint("TOPLEFT", e, "TOPLEFT", -2, 0)
    l:SetPoint("BOTTOMLEFT", e, "BOTTOMLEFT", -2, 0)
    local r = New(e, "BACKGROUND", "searchR")
    r:SetWidth(8)
    r:SetPoint("TOPRIGHT", e, "TOPRIGHT", 2, 0)
    r:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", 2, 0)
    local m = New(e, "BACKGROUND", "searchM")
    m:SetPoint("TOPLEFT", l, "TOPRIGHT", 0, 0)
    m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT", 0, 0)
    local icon = New(e, "ARTWORK", "searchIcon")
    icon:SetWidth(12)
    icon:SetHeight(12)
    icon:SetPoint("LEFT", e, "LEFT", 5, 0)
    e.hint = e:CreateFontString(nil, "ARTWORK")
    Pen(e.hint, 11, 0.55, 0.52, 0.48)
    e.hint:SetPoint("LEFT", e, "LEFT", 21, 0)
    e.hint:SetText(hint or SEARCH or "Search")
    local clear = CreateFrame("Button", nil, e)
    clear:SetWidth(14)
    clear:SetHeight(14)
    clear:SetPoint("RIGHT", e, "RIGHT", -3, 0)
    local x = New(clear, "ARTWORK", "searchClear")
    x:SetAllPoints(clear)
    clear:SetScript("OnClick", function()
        e:SetText("")
        e:ClearFocus()
    end)
    clear:Hide()
    e.clear = clear
    e:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    e:SetScript("OnEnterPressed", function() this:ClearFocus() end)
    return e
end

-- call from the box's OnTextChanged: the hint and the clear button follow the text
function F.SearchChanged(e)
    if (e:GetText() or "") == "" then
        e.hint:Show()
        e.clear:Hide()
    else
        e.hint:Hide()
        e.clear:Show()
    end
end

-- ------------------------------------------------------------
-- thin scroll bars for Blizzard's scroll frame templates
-- ------------------------------------------------------------

function F.SkinScroll(scroll, ink)
    local sb = getglobal(scroll:GetName() .. "ScrollBar")
    if not sb or sb.folio then return end
    sb.folio = true
    local up = getglobal(sb:GetName() .. "ScrollUpButton")
    local down = getglobal(sb:GetName() .. "ScrollDownButton")
    local thumb = getglobal(sb:GetName() .. "ThumbTexture")
    sb:ClearAllPoints()
    sb:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, -14)
    sb:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 14)
    sb:SetWidth(10)
    -- the track
    local top = New(sb, "BACKGROUND", "trackTop")
    top:SetWidth(8) top:SetHeight(8)
    top:SetPoint("TOP", sb, "TOP", 0, 4)
    local bottom = New(sb, "BACKGROUND", "trackBottom")
    bottom:SetWidth(8) bottom:SetHeight(8)
    bottom:SetPoint("BOTTOM", sb, "BOTTOM", 0, -4)
    local mid = New(sb, "BACKGROUND", "trackMid")
    mid:SetWidth(8)
    mid:SetPoint("TOP", top, "BOTTOM", 0, 0)
    mid:SetPoint("BOTTOM", bottom, "TOP", 0, 0)
    -- the thumb, and its rounded ends (they follow it in and out of sight)
    local tt, tb
    if thumb then
        Tex(thumb, "thumbMid")
        thumb:SetWidth(8)
        thumb:SetHeight(36)
        tt = New(sb, "ARTWORK", "thumbTop")
        tt:SetWidth(8) tt:SetHeight(8)
        tt:SetPoint("BOTTOM", thumb, "TOP", 0, 0)
        tb = New(sb, "ARTWORK", "thumbBottom")
        tb:SetWidth(8) tb:SetHeight(8)
        tb:SetPoint("TOP", thumb, "BOTTOM", 0, 0)
        if ink then
            thumb:SetVertexColor(0.85, 0.72, 0.52)
            tt:SetVertexColor(0.85, 0.72, 0.52)
            tb:SetVertexColor(0.85, 0.72, 0.52)
        end
    end
    -- small arrows at the ends, in place of Blizzard's
    if up then up:Hide() end
    if down then down:Hide() end
    local function Arrow(key, over, dir)
        local a = CreateFrame("Button", nil, sb)
        a:SetWidth(14)
        a:SetHeight(10)
        if dir < 0 then a:SetPoint("BOTTOM", sb, "TOP", 0, 6) else a:SetPoint("TOP", sb, "BOTTOM", 0, -6) end
        local face = New(a, "ARTWORK", key)
        face:SetAllPoints(a)
        a:SetScript("OnEnter", function() Tex(face, over) end)
        a:SetScript("OnLeave", function() Tex(face, key) end)
        a:SetScript("OnClick", function()
            sb:SetValue(sb:GetValue() + dir * sb:GetHeight() / 2)
            PlaySound("UChatScrollButton")
        end)
        return a
    end
    sb.upArrow = Arrow("arrowUp", "arrowUpOver", -1)
    sb.downArrow = Arrow("arrowDown", "arrowDownOver", 1)
    -- Blizzard's template shows its arrows again and hides or shows the thumb whenever the
    -- scroll range changes: put ours back each time
    local function Settle()
        if up then up:Hide() end
        if down then down:Hide() end
        if tt then
            if thumb:IsShown() then tt:Show() tb:Show() else tt:Hide() tb:Hide() end
        end
    end
    local base = scroll:GetScript("OnScrollRangeChanged")
    scroll:SetScript("OnScrollRangeChanged", function()
        if base then base() end
        Settle()
    end)
    Settle()
    return sb
end

-- ------------------------------------------------------------
-- on the page
-- ------------------------------------------------------------

-- the curled rule under a heading
function F.Rule(parent, layer)
    local t = parent:CreateTexture(nil, layer or "ARTWORK")
    Cut(t, "book-elements", 1024, 1024, 255, 421, 658, 11)
    t:SetHeight(10)
    return t
end

-- the soft light patch behind a heading or a chosen line
function F.Glow(parent, layer)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND")
    Cut(t, "book-elements", 1024, 1024, 24, 326, 224, 70)
    return t
end

--[[ F.Heading(parent, width, size, font, name): a page heading like the spellbook's: a round
     picture in a copper ring, the name, the curled rule under it.
     h:SetText(text); h:SetPicture(path, round): the same picture as the window's ring (round =
     a square game icon to cut round; needs a name for the heading); nil = no picture. ]]
function F.Heading(parent, width, size, font, name)
    local h = CreateFrame("Frame", nil, parent)
    h:SetWidth(width or 360)
    h:SetHeight(46)
    h.rule = F.Rule(h)
    h.rule:SetPoint("BOTTOMLEFT", h, "BOTTOMLEFT", -6, 2)
    h.rule:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", 6, 2)
    h.glow = F.Glow(h)
    h.glow:SetWidth(240)
    h.glow:SetHeight(56)
    h.glow:SetPoint("LEFT", h, "LEFT", -24, 4)
    h.glow:SetAlpha(0.55)
    h.pictureName = name and (name .. "Picture") or nil
    h.disc = h:CreateTexture(nil, "BORDER")
    h.disc:SetTexture(TEX .. "disc")
    h.disc:SetWidth(29)
    h.disc:SetHeight(29)
    h.disc:SetPoint("CENTER", h, "LEFT", 21, 4)
    h.icon = h:CreateTexture(h.pictureName, "ARTWORK")
    h.icon:SetWidth(29)
    h.icon:SetHeight(29)
    h.icon:SetPoint("CENTER", h, "LEFT", 21, 4)
    h.ring = h:CreateTexture(nil, "OVERLAY")
    h.ring:SetTexture(TEX .. "prof-parts")
    h.ring:SetTexCoord(111 / 256, 185 / 256, 19 / 128, 93 / 128)
    h.ring:SetWidth(36)
    h.ring:SetHeight(36)
    h.ring:SetPoint("CENTER", h.icon, "CENTER", 0, 0)
    h.text = h:CreateFontString(nil, "OVERLAY")
    Pen(h.text, size or 20, F.INK[1], F.INK[2], F.INK[3], font)
    h.text:SetJustifyH("LEFT")
    h.text:SetHeight(28)
    h.SetText = function(self, t) self.text:SetText(t or "") end
    h.SetPicture = function(self, path, round)
        self.text:ClearAllPoints()
        if path then
            if self.picPath ~= path or self.picRound ~= round then
                self.picPath, self.picRound = path, round
                local size = round and 23 or 29
                self.icon:SetWidth(size)
                self.icon:SetHeight(size)
                if round and SetPortraitToTexture and self.pictureName then
                    SetPortraitToTexture(self.pictureName, path)
                else
                    self.icon:SetTexture(path)
                end
                self.icon:SetTexCoord(0, 1, 0, 1)
            end
            self.icon:Show()
            self.disc:Show()
            self.ring:Show()
            self.text:SetPoint("LEFT", self, "LEFT", 44, 4)
        else
            self.icon:Hide()
            self.disc:Hide()
            self.ring:Hide()
            self.text:SetPoint("LEFT", self, "LEFT", 2, 4)
        end
        self.text:SetPoint("RIGHT", self, "RIGHT", 0, 4)
    end
    h:SetPicture(nil)
    return h
end

-- the spellbook's gold frame round an icon texture. In its 138 x 128 pixels the gold runs to
-- x 32 and from x 127, y 10 and from y 103, with a black line of 5 inside it; the opening is
-- x 38-121, y 16-97. The icon fills the opening, so the black line shows evenly all round.
function F.GoldFrame(frame, icon)
    Cut(frame, "book-elements", 1024, 1024, 877, 141, 138, 128)
    local w, h = icon:GetWidth() or 36, icon:GetHeight() or 36
    -- the see-through hole of this 138x128 cut is x 37..120 and y 15..98 (84x84), ringed by a
    -- 4px black line on every side; the icon covers the hole exactly, so the black line shows
    -- equally all round (an off-by-one here showed as the icon leaning right)
    local kx, ky = w / 84, h / 84
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", icon, "TOPLEFT", -37 * kx, 15 * ky)
    frame:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 17 * kx, -29 * ky)
    return frame
end

-- an icon in a frame: "gold" (the spellbook's) or "ring" (the professions' round one)
function F.IconFrame(parent, size, kind)
    local f = CreateFrame("Button", nil, parent)
    size = size or 36
    f:SetWidth(size)
    f:SetHeight(size)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -2)
    f.icon:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 2)
    f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    f.frame = f:CreateTexture(nil, "OVERLAY")
    if kind == "ring" then
        f.frame:SetTexture(TEX .. "prof-parts")
        f.frame:SetTexCoord(111 / 256, 185 / 256, 19 / 128, 93 / 128)
        f.frame:SetPoint("TOPLEFT", f, "TOPLEFT", -size * 0.12, size * 0.12)
        f.frame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", size * 0.12, -size * 0.12)
    else
        f.icon:ClearAllPoints()
        f.icon:SetAllPoints(f)
        f.icon:SetWidth(size)
        f.icon:SetHeight(size)
        F.GoldFrame(f.frame, f.icon)
    end
    return f
end

--[[ F.Bar(parent, width): a progress bar in the professions' frame.
     b:SetValue(value, max), b:SetText(text), b:SetColor(r, g, b) (nil = the green fill).
     The fill is three pieces of bar-ends, each the bar's full height: a rounded end in each cap
     (cut to the inside of the cap's curve) and, between them, one straight column of an end
     stretched, so the three match row for row; all three are cut short where the progress ends.
     The dark ground under the track is made the same way. ]]
local CAP = 13                -- a cap's width on screen (17 texels of prof-parts)
local END_IN = 3.2 * 13 / 17  -- where the rounded end's first lit pixel is, from the bar's edge

-- part: "L", "R" or "M" (a straight column of the left end)
local function EndCoords(t, part, white)
    local y = white and 64 or 0
    if part == "M" then
        t:SetTexCoord(66 / 256, 67 / 256, y / 128, (y + 60) / 128)
        return
    end
    local x = part == "R" and 72 or 0
    t.u0, t.u1, t.v0, t.v1 = x / 256, (x + 68) / 256, y / 128, (y + 60) / 128
end

-- show the first `a` pixels of a piece `full` wide (a <= 0: none)
local function Crop(t, a, full)
    if a <= 0 then t:Hide() return end
    if a > full then a = full end
    t:SetWidth(a)
    t:SetTexCoord(t.u0, t.u0 + (t.u1 - t.u0) * a / full, t.v0, t.v1)
    t:Show()
end

local function PaintBar(b)
    local w, share = b.w, b.share or 0
    local edge = 0
    if share > 0 then edge = END_IN + (w - 2 * END_IN) * share end
    Crop(b.endL, edge, CAP)
    local m = edge - CAP
    if m > w - 2 * CAP then m = w - 2 * CAP end
    if m > 0 then b.fill:SetWidth(m) b.fill:Show() else b.fill:Hide() end
    Crop(b.endR, edge - (w - CAP), CAP)
end

function F.Bar(parent, width, height)
    local b = CreateFrame("Frame", nil, parent)
    width = width or 200
    height = height or 14
    b:SetWidth(width)
    b:SetHeight(height)
    b.w = width
    -- the track: two rounded caps and a stretched middle, a dark see-through strip with copper
    -- edges, all under the fill
    local capL = b:CreateTexture(nil, "BORDER")
    Cut(capL, "prof-parts", 256, 128, 1, 62, 17, 15)
    capL:SetWidth(CAP)
    capL:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    capL:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    local capR = b:CreateTexture(nil, "BORDER")
    Cut(capR, "prof-parts", 256, 128, 0, 80, 17, 15)
    capR:SetWidth(CAP)
    capR:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
    capR:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    local mid = b:CreateTexture(nil, "BORDER")
    Cut(mid, "prof-parts", 256, 128, 0, 1, 256, 15)
    mid:SetPoint("TOPLEFT", capL, "TOPRIGHT", 0, 0)
    mid:SetPoint("BOTTOMRIGHT", capR, "BOTTOMLEFT", 0, 0)
    -- a dark ground under the track, the shape of its inside: rounded at the two ends (a square
    -- one showed its corners through the round caps)
    local back = b:CreateTexture(nil, "BACKGROUND")
    back:SetTexture(TEX .. "bar-ends")
    back:SetTexCoord(210 / 256, 211 / 256, 0, 60 / 128)
    back:SetPoint("TOPLEFT", b, "TOPLEFT", CAP, 0)
    back:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -CAP, 0)
    local backL = b:CreateTexture(nil, "BACKGROUND")
    backL:SetTexture(TEX .. "bar-ends")
    backL:SetTexCoord(144 / 256, 212 / 256, 0, 60 / 128)
    backL:SetWidth(CAP)
    backL:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    backL:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    local backR = b:CreateTexture(nil, "BACKGROUND")
    backR:SetTexture(TEX .. "bar-ends")
    backR:SetTexCoord(144 / 256, 212 / 256, 64 / 128, 124 / 128)
    backR:SetWidth(CAP)
    backR:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
    backR:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    -- the fill: rounded ends over the caps, the middle between them
    local fill = b:CreateTexture(nil, "ARTWORK")
    fill:SetTexture(TEX .. "bar-ends")
    fill:SetPoint("TOPLEFT", b, "TOPLEFT", CAP, 0)
    fill:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", CAP, 0)
    fill:SetWidth(1)
    EndCoords(fill, "M", false)
    b.fill = fill
    local endL = b:CreateTexture(nil, "ARTWORK")
    endL:SetTexture(TEX .. "bar-ends")
    endL:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    endL:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    EndCoords(endL, "L", false)
    b.endL = endL
    local endR = b:CreateTexture(nil, "ARTWORK")
    endR:SetTexture(TEX .. "bar-ends")
    endR:SetPoint("TOPLEFT", b, "TOPRIGHT", -CAP, 0)
    endR:SetPoint("BOTTOMLEFT", b, "BOTTOMRIGHT", -CAP, 0)
    EndCoords(endR, "R", false)
    b.endR = endR
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetFont(F.FONT, 10, "OUTLINE")
    b.text:SetTextColor(1, 1, 1)
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.SetValue = function(self, v, max)
        local share = (max and max > 0) and (v or 0) / max or 0
        if share < 0 then share = 0 elseif share > 1 then share = 1 end
        self.share = share
        PaintBar(self)
    end
    b.SetText = function(self, t) self.text:SetText(t or "") end
    b.SetColor = function(self, r, g, bl)
        local white = r and true or false
        EndCoords(self.fill, "M", white)
        EndCoords(self.endL, "L", white)
        EndCoords(self.endR, "R", white)
        if not white then r, g, bl = 1, 1, 1 end
        self.fill:SetVertexColor(r, g, bl)
        self.endL:SetVertexColor(r, g, bl)
        self.endR:SetVertexColor(r, g, bl)
        PaintBar(self)
    end
    b.SetBarWidth = function(self, w)
        self:SetWidth(w)
        self.w = w
        PaintBar(self)
    end
    PaintBar(b)
    return b
end

-- ------------------------------------------------------------
-- banners: the professions page's strips, cleaned (rounded, edged, with a soft shadow)
-- ------------------------------------------------------------

-- in banners.tga (512 x 512): top and height of each piece; each is a 496 wide banner with 8
-- pixels of shadow and air round it
F.BANNER = { primary = { 0, 108 }, primary2 = { 108, 108 }, ["Cooking"] = { 216, 86 },
    ["Fishing"] = { 302, 86 }, ["First Aid"] = { 388, 86 }, strip = { 474, 38 } }

-- a banner behind a frame: the banner covers the frame, its shadow goes a little outside
function F.BannerTex(t, key, frame)
    local b = F.BANNER[key] or F.BANNER.strip
    t:SetTexture(TEX .. "banners")
    t:SetTexCoord(0, 1, b[1] / 512, (b[1] + b[2]) / 512)
    local w, h = frame:GetWidth() or 400, frame:GetHeight() or 60
    local kx, ky = w / 496, h / (b[2] - 16)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", frame, "TOPLEFT", -8 * kx, 8 * ky)
    t:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 8 * kx, -8 * ky)
    return t
end

-- the thin strip behind a heading row of a list
function F.Strip(row, layer)
    local t = row:CreateTexture(nil, layer or "BACKGROUND")
    t:SetTexture(TEX .. "banners")
    t:SetTexCoord(0, 1, 474 / 512, 1)
    -- 22 of its 38 pixels are the strip: fit those to the row, a little wider than it
    local h = row:GetHeight() or 19
    local ky = (h + 2) / 22
    t:SetPoint("TOPLEFT", row, "TOPLEFT", -8 - 8 * ky, 1 + 8 * ky)
    t:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 4 + 8 * ky, -1 - 8 * ky)
    return t
end

-- the thin gold ring of the quest marks, for an emblem
function F.GoldRing(t)
    t:SetTexture(TEX .. "poi-glyphs")
    t:SetTexCoord(0.8125, 0.9375, 0, 1)
    return t
end

-- the small gold + and - of a heading that folds
function F.FoldIcon(t, folded)
    Tex(t, folded and "plus" or "minus")
    return t
end
