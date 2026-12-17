--[[
    Looking Glass: the attributes as a chart. 1.12 has five attributes (Strength, Agility, Stamina,
    Intellect, Spirit), so the chart has five points, clockwise from the top in the game's own order.
    The largest attribute reaches the edge and the others are drawn in proportion to it, on a web of
    thirds. The shape with your buffs is filled; when buffs (or debuffs) change it, the shape
    without them is drawn as a thin line under it. Each point carries its name and its figure (green
    with a buff, red with a debuff, as on Blizzard's window); hover it for what it is made of.

    The lines are drawn the way the game's own flight map draws its routes (DrawRouteLine, in
    1.12's TaxiFrame.lua: one texture turned to any angle); the filled shape is laid row by row.
--]]

local LG = LookingGlass
local getn, tinsert, tsort = table.getn, table.insert, table.sort
local mmax, mcos, msin, mrad = math.max, math.cos, math.sin, math.rad

local LINE = "Interface\\AddOns\\LookingGlass\\Textures\\line"
local NAMES = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }
local DX, DY = {}, {}
local k
for k = 1, 5 do
	local a = mrad(90 - (k - 1) * 72)
	DX[k], DY[k] = mcos(a), msin(a)
end

local WEB = { 0.10, 0.07, 0.03 }
local SHAPE = { 0.45, 0.18, 0.03 }      -- the shape's edge
local WASH = { 0.62, 0.34, 0.06, 0.30 } -- its inside
local ROW = 2                            -- the fill's rows

local function Tex(c, layer, r, g, b, a)
	local t = c:CreateTexture(nil, layer)
	t:SetTexture(LINE)
	t:SetVertexColor(r, g, b, a or 1)
	return t
end

-- a line from (x1, y1) to (x2, y2), from the chart's middle, w wide
local function Line(c, t, x1, y1, x2, y2, w)
	if not DrawRouteLine then t:Hide() return end
	DrawRouteLine(t, c, x1, y1, x2, y2, w, "CENTER")
	t:Show()
end

local function Ring(c, i) return i == 5 and 1 or i + 1 end

-- the inside of a shape, row by row (the shape's edge is drawn over the rows' ends)
local function Fill(c, px, py)
	local R = c.R
	local used = 0
	local y = -R
	while y < R do
		local yc = y + ROW / 2
		local xs = {}
		local i
		for i = 1, 5 do
			local j = Ring(c, i)
			local y1, y2 = py[i], py[j]
			if (y1 <= yc and yc < y2) or (y2 <= yc and yc < y1) then
				tinsert(xs, px[i] + (yc - y1) * (px[j] - px[i]) / (y2 - y1))
			end
		end
		tsort(xs)
		for i = 1, getn(xs) - 1, 2 do
			local x1, x2 = xs[i], xs[i + 1]
			if x2 - x1 > 0.3 then
				used = used + 1
				local t = c.fill[used]
				if not t then
					t = c:CreateTexture(nil, "ARTWORK")
					t:SetTexture(WASH[1], WASH[2], WASH[3], WASH[4])
					c.fill[used] = t
				end
				t:ClearAllPoints()
				t:SetPoint("TOPLEFT", c, "CENTER", x1, yc + ROW / 2)
				t:SetWidth(x2 - x1)
				t:SetHeight(ROW)
				t:Show()
			end
		end
		y = y + ROW
	end
	local n
	for n = used + 1, getn(c.fill) do c.fill[n]:Hide() end
end

-- a point's name and figure, outside the web
local function Label(c, k)
	local R = c.R
	local b = CreateFrame("Button", nil, c)
	b:SetWidth(k == 1 and 110 or 74)
	b:SetHeight(32)
	b.label = LG.Ink(b, 12, LG.INK_LABEL)
	b.value = LG.Ink(b, 15, LG.INK)
	local d = R + 9
	local x, y = DX[k] * d, DY[k] * d
	local side = (k == 2 or k == 3) and "LEFT" or ((k == 4 or k == 5) and "RIGHT" or "")
	if k == 1 then
		b:SetPoint("BOTTOM", c, "CENTER", 0, R + 5)
	elseif k == 2 or k == 5 then
		b:SetPoint(side, c, "CENTER", x, y)
	else
		b:SetPoint("TOP" .. side, c, "CENTER", x, y + 6)
	end
	local j = side == "" and "CENTER" or side
	b.label:SetJustifyH(j)
	b.value:SetJustifyH(j)
	b.label:SetWidth(b:GetWidth())
	b.value:SetWidth(b:GetWidth())
	b.label:SetPoint("TOP", b, "TOP", 0, 0)
	b.value:SetPoint("BOTTOM", b, "BOTTOM", 0, 0)
	b.label:SetText(NAMES[k])
	b:SetScript("OnEnter", LG.RowTip)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return b
end

--[[ LG.Chart(parent, R): the web, the shape, the five labels; R = the web's radius.
     c:Set(shown, base, tips, colors): shown[k] = the attribute with buffs, base[k] = without them,
     tips[k] = its tooltip line, colors[k] = LG.GREEN / LG.RED / nil. ]]
function LG.Chart(parent, R)
	local c = CreateFrame("Frame", nil, parent)
	c:SetWidth(2 * R)
	c:SetHeight(2 * R)
	c.R = R
	c.fill = {}
	local i, n
	-- the web: thirds, and the spokes
	for n = 1, 3 do
		local r = R * n / 3
		for i = 1, 5 do
			local j = Ring(c, i)
			local t = Tex(c, "BORDER", WEB[1], WEB[2], WEB[3], n == 3 and 0.42 or 0.20)
			Line(c, t, DX[i] * r, DY[i] * r, DX[j] * r, DY[j] * r, n == 3 and 2.6 or 1.8)
		end
	end
	for i = 1, 5 do
		local t = Tex(c, "BORDER", WEB[1], WEB[2], WEB[3], 0.20)
		Line(c, t, 0, 0, DX[i] * R, DY[i] * R, 1.8)
	end
	c.edge, c.baseEdge, c.dots, c.labels = {}, {}, {}, {}
	for i = 1, 5 do
		c.baseEdge[i] = Tex(c, "OVERLAY", WEB[1], WEB[2], WEB[3], 0.55)
		c.edge[i] = Tex(c, "OVERLAY", SHAPE[1], SHAPE[2], SHAPE[3], 0.95)
		c.dots[i] = Tex(c, "OVERLAY", SHAPE[1], SHAPE[2], SHAPE[3], 1)
		c.labels[i] = Label(c, i)
	end
	-- the middle: what the chart is
	local mid = CreateFrame("Button", nil, c)
	mid:SetWidth(R)
	mid:SetHeight(R)
	mid:SetPoint("CENTER", c, "CENTER", 0, 0)
	mid.label = { GetText = function() return "Attributes" end }
	mid.tip = "The largest of your five attributes reaches the edge; the others are drawn in proportion"
		.. " to it, on a web of thirds. The thin line: without your buffs."
	mid:SetScript("OnEnter", LG.RowTip)
	mid:SetScript("OnLeave", function() GameTooltip:Hide() end)

	function c:Set(shown, base, tips, colors)
		local top = 1
		for i = 1, 5 do top = mmax(top, shown[i] or 0, base[i] or 0) end
		local px, py, bx, by = {}, {}, {}, {}
		local differs = false
		for i = 1, 5 do
			local r = R * mmax(0, shown[i] or 0) / top
			local rb = R * mmax(0, base[i] or 0) / top
			px[i], py[i] = DX[i] * r, DY[i] * r
			bx[i], by[i] = DX[i] * rb, DY[i] * rb
			if (shown[i] or 0) ~= (base[i] or 0) then differs = true end
		end
		Fill(self, px, py)
		for i = 1, 5 do
			local j = Ring(self, i)
			Line(self, self.edge[i], px[i], py[i], px[j], py[j], 3.2)
			if differs then Line(self, self.baseEdge[i], bx[i], by[i], bx[j], by[j], 1.8) else self.baseEdge[i]:Hide() end
			Line(self, self.dots[i], px[i] - 2.6, py[i] - 2.6, px[i] + 2.6, py[i] + 2.6, 7)
			local b = self.labels[i]
			b.value:SetText(shown[i] or 0)
			LG.Paint(b.value, (colors and colors[i]) or LG.INK)
			b.tip = tips and tips[i]
		end
	end
	return c
end
