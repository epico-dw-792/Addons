--[[
	Vanilla+ setup: Ctrl + mouse wheel scales a window around its centre, and the bottom-right
	resize corner gets a visible grip. Used by the spellbook and the talent window.
--]]

MSB_SCALE_MIN, MSB_SCALE_MAX = 0.5, 1.5

-- scale a frame by one step, keeping its centre where it is; returns the new scale and centre
function MSB_ScaleStep(frame, delta)
	local old = frame:GetScale() or 1
	local new = math.floor((old + (delta > 0 and 0.05 or -0.05)) * 100 + 0.5) / 100
	new = math.max(MSB_SCALE_MIN, math.min(MSB_SCALE_MAX, new))
	if (new == old) then return nil end
	local x, y = frame:GetCenter()
	frame:SetScale(new)
	if (x and y) then
		x, y = x * old / new, y * old / new
		frame:ClearAllPoints()
		frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
	end
	return new, x, y
end

-- two short diagonal strokes in the corner, so the resize handle can be found
function MSB_AddGrip(handle)
	local tex = "Interface\\AddOns\\ModernSpellBook\\Assets\\Talents\\line-d"
	local a = handle:CreateTexture(nil, "OVERLAY")
	a:SetTexture(tex)
	a:SetWidth(14)
	a:SetHeight(14)
	a:SetPoint("BOTTOMRIGHT", handle, "BOTTOMRIGHT", 0, 0)
	a:SetVertexColor(1, 0.82, 0.3)
	a:SetAlpha(0.8)
	local b = handle:CreateTexture(nil, "OVERLAY")
	b:SetTexture(tex)
	b:SetWidth(8)
	b:SetHeight(8)
	b:SetPoint("BOTTOMRIGHT", handle, "BOTTOMRIGHT", 0, 0)
	b:SetVertexColor(1, 0.82, 0.3)
	b:SetAlpha(0.8)
	handle:SetScript("OnEnter", function()
		GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
		GameTooltip:SetText("Resize")
		GameTooltip:AddLine("Drag this corner, or hold Ctrl and turn the mouse wheel.", 1, 1, 1, 1)
		GameTooltip:Show()
	end)
	handle:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
