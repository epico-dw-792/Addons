--[[
	CTalentTree: Top-level talent tree window.
	Standalone test window opened via /msbt.
	Shows 3 spec panels side by side with CTalentIcon grid.
--]]

local CELL_SIZE = 60
local GRID_COLS_DEFAULT = 4
local GRID_COLS_MAX = 7
local GRID_ROWS = 7
local PANEL_PADDING = 20
local HEADER_HEIGHT = 40
local PANEL_INNER_PAD = 10
local FRAME_PAD = PANEL_PADDING + 10
local PANEL_WIDTH = GRID_COLS_MAX * CELL_SIZE + PANEL_INNER_PAD * 2
local GRID_VERT_PAD = 10
local PANEL_HEIGHT = GRID_ROWS * CELL_SIZE + HEADER_HEIGHT + GRID_VERT_PAD * 2 + 20
local TOTAL_WIDTH = 3 * PANEL_WIDTH + 4 * PANEL_PADDING + 20
local TOTAL_HEIGHT = PANEL_HEIGHT + 120
local VERT_OFFSET = (TOTAL_HEIGHT - PANEL_HEIGHT) / 2

local EXPANDED_HORIZONTAL_PADDING = 350

local TALENT_ASSETS = "Interface\\AddOns\\ModernSpellBook\\Assets\\Talents\\"

-- Shared constants for CExpandedSpecFrame
MSB_TALENT_CONSTANTS = {
	CELL_SIZE = CELL_SIZE,
	GRID_COLS_DEFAULT = GRID_COLS_DEFAULT,
	GRID_COLS_MAX = GRID_COLS_MAX,
	GRID_ROWS = GRID_ROWS,
	PANEL_INNER_PAD = PANEL_INNER_PAD,
	HEADER_HEIGHT = HEADER_HEIGHT,
	GRID_VERT_PAD = GRID_VERT_PAD,
	TOTAL_WIDTH = TOTAL_WIDTH,
	TOTAL_HEIGHT = TOTAL_HEIGHT,
	EXPANDED_HORIZONTAL_PADDING = EXPANDED_HORIZONTAL_PADDING,
	SPEC_DESCRIPTIONS = nil, -- set below after table is defined
}

-- Indexed by english class name then specIndex (1-3)
local SPEC_HAZE_COLORS = {
	WARRIOR = {{0.000, 0.800, 1.000}, {1.000, 0.600, 0.000}, {1.000, 0.240, 0.000}},  -- Arms, Fury, Protection
	PALADIN = {{1.000, 1.000, 0.000}, {1.000, 0.230, 0.000}, {1.000, 0.800, 0.000}},  -- Holy, Protection, Retribution
	HUNTER  = {{0.000, 0.500, 1.000}, {1.000, 1.000, 0.000}, {1.000, 0.300, 0.000}},  -- Beast Mastery, Marksmanship, Survival
	ROGUE   = {{0.400, 1.000, 0.000}, {0.000, 0.800, 1.000}, {0.540, 0.000, 1.000}},  -- Assassination, Combat, Subtlety
	PRIEST  = {{0.000, 0.750, 1.000}, {1.000, 1.000, 0.000}, {0.637, 0.000, 1.000}},  -- Discipline, Holy, Shadow
	SHAMAN  = {{1.000, 0.500, 0.000}, {0.300, 0.170, 1.000}, {0.000, 1.000, 0.600}},  -- Elemental, Enhancement, Restoration
	MAGE    = {{0.850, 0.545, 1.000}, {1.000, 0.350, 0.000}, {0.000, 0.350, 1.000}},  -- Arcane, Fire, Frost
	WARLOCK = {{0.620, 0.420, 1.000}, {0.860, 0.170, 0.110}, {1.000, 0.700, 0.000}},  -- Affliction, Demonology, Destruction
	DRUID   = {{0.350, 0.000, 1.000}, {1.000, 0.100, 0.150}, {0.000, 1.000, 0.000}},  -- Balance, Feral Combat, Restoration
}
local DEFAULT_HAZE_COLOR = {0.2, 0.2, 0.4}

-- Indexed by english class name then specIndex (1-3)
-- Vanilla+: rewritten for the server's reworked specs (goralia.sk/wiki/classes.html)
local SPEC_DESCRIPTIONS = {
	WARRIOR = {
		"The disciplined master of the battlefield. Wielding a massive two-handed weapon and shifting between stances with strict martial training, this warrior waits for the perfect opening to land a crippling, precise blow. Their rending wounds now bite as deep as the arm that cuts them, and long years of drill teach them to call on every technique again sooner than any other fighter.",
		"A reckless engine of momentum and pure wrath. Abandoning defense for sheer offensive output, this combatant keeps their blood boiling with twin blades and a death wish. The closer they come to falling, the harder they hit: wounds only feed their berserker's blood, and they mend in the thick of battle, overwhelming the enemy before their own vitality runs dry.",
		"The iron bulwark holding the front line. Behind heavy plate and a scarred shield they hold every enemy's attention with roars and crushing counterblows, each Revenge striking with the full weight of their weapon. Their constitution is forged in battle itself: strength drawn from sheer health, and a body that shrugs off poison and plague when it matters most."
	},
	PALADIN = {
		"The stalwart anchor of the vanguard. Wearing heavy plate while channeling divine light, they sustain an endless stream of quick, radiant mending through grueling wars of attrition. Their devotion reaches beyond the raid: new teachings carry the Light onto the open road, into the press of many foes and the trials of single combat.",
		"The bastion of the raid. Where once their order only stood against the undead, now they hold the line against any foe, a true shield for forty. Behind holy barriers they absorb punishment and return it as searing light, and every mending the healers send them becomes a second wind, refilling the reserves that keep their shield blazing.",
		"The zealous crusader, reforged. Every Crusader Strike quickens the next, building a holy fervor that drives their two-handed weapon faster and faster. They break their enemies' defenses with judgement and auras of sanctity, turning fleeting moments of weakness into crushing, righteous blows of wrath."
	},
	HUNTER = {
		"A bonded survivalist fighting in perfect synchronization with an apex predator. Taming has grown harder, but the reward is greater: every family of beast now brings skills of its own to the hunt. Through shared instinct and roaring commands their companion becomes a frenzied force, tearing through flesh while the archer provides covering fire.",
		"The patient, lethal sniper. Operating at the absolute limits of range, they keep their quarry beyond the ten paces where a bow is useless, controlling the skirmish with concussive blasts and disorienting volleys. They time every draw for the perfect moment, unleashing heavy, armor-piercing arrows that drop a target before it knows it is hunted.",
		"The rugged frontiersman who closes the distance. This tracker trades the safety of range for the blade, fighting in melee with axe, spear or twin weapons, every close strike sharpened beyond what other hunters know. Hidden traps and venomous stings still shape the ground, but here the hunt ends face to face."
	},
	ROGUE = {
		"The quiet executioner. Relying on potent, lingering venoms and pinpoint strikes to vital organs, this killer waits in the shadows for the singular, perfect opening. Those they blind, sap or gouge stay helpless longer than anyone else could keep them, and by the time the victim stirs, their lifeblood is already gone.",
		"The pragmatic frontline duelist. Forsaking the shadows for sheer martial prowess, this fighter stands toe-to-toe with their prey, weaving swords and maces in a blur of steel. Their blades flurry across several foes every half minute, and when they tap their reserves of adrenaline, not even terror can make them flee.",
		"The unseen manipulator of the battlefield. Dictating exactly when and how a fight begins, they are a phantom in the dark, chaining precise, stunning blows that lock the enemy down. Halfway into their art they learn to wrap themselves in a cloak of shadows that sheds every hostile spell, and if the odds still turn, they vanish into thin air."
	},
	PRIEST = {
		"The ascetic channeler of absolute willpower. They anticipate incoming trauma, wrapping allies in shimmering barriers of faith and bolstering the minds of their comrades. Yet discipline is not only defense: a priest of this path may turn the same focus outward, burning the unworthy with holy Smite while their shields still hold.",
		"The devout conduit of mending miracles. Commanding the most versatile restorative magic in the realm, their prayers now wash over a whole band of allies at once, pulling entire groups back from the brink of death. And when no one needs saving, the same Light becomes a weapon, searing foes with Smite and holy fire.",
		"The orthodox outcast wielding forbidden magic. Slipping into a dark, ethereal form, they tear apart the minds of their enemies with lingering curses and void energy. Their dark arts have grown more versatile and more self-sufficient, siphoning the fading life of their adversaries to sustain both their own reserves and their allies."
	},
	SHAMAN = {
		"The destructive channeler of earth and sky. Calling upon the raw forces of storm and flame, they plant carved totems with a swift gesture and bend lightning to their will. They bypass armor entirely with sudden thunder, and when the battle calls for mending instead, the same mastery of the elements flows into chains of healing.",
		"The tribal warrior imbued with the fury of the storm. Wielding a heavy weapon, twin axes or fist weapons, they trust the ancestral spirits to guide every strike. Their path can lead two ways: into the frenzy of damage, or behind mail and shield as a tank, standing in the front line like the earth itself.",
		"The spiritual mender of the whole host. Their healing leaps from ally to ally in great chains, sustaining raids and holding groups together through wave after wave of harm. Their totems are raised in a heartbeat, and when the wounded are few, they can turn the storm against the enemy without abandoning their charge."
	},
	MAGE = {
		"The master of raw, unfettered magical essence. Tapping directly into the world's leylines, they bend time and power to their will, now with a strength to rival any school. Around them glows the Brilliance Aura, an arcane presence that restores the mana of every caster who fights at their side.",
		"The volatile pyromancer, risen from the shadow of frost. Focused on destructive throughput, they weave molten embers and searing blasts into layers of terrifying heat, chaining explosive critical strikes until the battlefield burns. Their fire now carries as much control and as much power as the coldest of their peers.",
		"The pragmatic controller of the battlefield. Dictating the pace of every engagement, they rely on chilling magic to slow charging enemies to a frozen crawl. Shielded by barriers of ice and armed with shattering cold, they turn every frozen moment into an opening, outlasting what they cannot outrun."
	},
	WARLOCK = {
		"The harbinger of inevitable decay. Layering their target in dark hexes and vile corruptions, they let lingering magic secure victory. When the end is near, they tear out what remains with a short, ravenous Drain Soul, and they tap their own life for power in an instant, without missing a beat of the curse.",
		"The dark summoner. Drawing power from the chaotic nether, they treat their summoned horrors not as servants but as a shield: bound by forbidden pacts, their demons can hold an enemy's attention and stand in front of their master. Life poured through the funnel also hardens the demon, which takes far less harm while being fed.",
		"The reckless caster of fel fire. Channeling the burning energy of the abyss, they hurl massive bolts of shadow and flame, feeding on harvested souls for even greater ruin. Tapping their own life is now as quick as a breath, so the barrage never stops to refill."
	},
	DRUID = {
		"The warden of nature's cosmic equilibrium. Commanding the astral energies of the moon and the wrath of the sun, they take the form of a mystical moonkin far earlier in their training than before, its aura now split into separate gifts. Their Wrath cannot be broken by blows, and they stand firm while the heavens fall on their foes.",
		"The primal shapeshifter. Taking the form of a great cat or a mighty bear, they adapt to the physical demands of raw combat, prowling unseen or holding the line. The old trick of shifting endlessly for energy is gone; instead their changes follow a rhythm of their own, and the fury once found in a mighty war hammer is now part of their own nature.",
		"The cultivator of wild life. Excelling at sustaining their allies through layered, blooming magic, they create a buffer of constant mending that lets their group push through heavy, sustained damage. Seeds of renewal blossom at a touch, turning near-fatal wounds into a memory."
	}
}
local DEFAULT_SPEC_DESCRIPTION = ""
MSB_TALENT_CONSTANTS.SPEC_DESCRIPTIONS = SPEC_DESCRIPTIONS

class "CTalentTree"
{
	__init = function(self)
		local tree = self
		local panel_width = PANEL_WIDTH
		local total_width = TOTAL_WIDTH
		local total_height = TOTAL_HEIGHT

		-- Main frame
		self.frame = CreateFrame("Frame", "ModernTalentTreeFrame", UIParent)
		self.frame:SetWidth(total_width)
		self.frame:SetHeight(total_height)
		self.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		-- Vanilla+ setup: WIIIUI keeps its chat frames on DIALOG; the talent window stays above them
		self.frame:SetFrameStrata("DIALOG")
		self.frame:SetFrameLevel(5)
		self.frame:SetBackdrop({
			bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32,
			insets = { left = 8, right = 8, top = 8, bottom = 8 }
		})
		self.frame:SetBackdropColor(0.03, 0.03, 0.06, 0.97)
		self.frame:EnableMouse(true)
		self.frame:SetMovable(true)
		self.frame:RegisterForDrag("LeftButton")
		self.frame:SetScript("OnDragStart", function() this:StartMoving() end)
		self.frame:SetScript("OnDragStop", function()
			this:StopMovingOrSizing()
			local point, _, relPoint, x, y = this:GetPoint()
			ModernSpellBook_DB.talentPosition = { point = point, relPoint = relPoint, x = x, y = y }
		end)
		self.frame:Hide()
		table.insert(UISpecialFrames, "ModernTalentTreeFrame")

		-- Restore saved position and scale
		if (ModernSpellBook_DB and ModernSpellBook_DB.talentPosition) then
			local pos = ModernSpellBook_DB.talentPosition
			self.frame:ClearAllPoints()
			self.frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
		end
		if (ModernSpellBook_DB and ModernSpellBook_DB.talentScale) then
			self.frame:SetScale(ModernSpellBook_DB.talentScale)
		end

		-- Close button (high frame level so it stays above expanded view)
		self.frame.CloseButton = CreateFrame("Button", nil, self.frame, "UIPanelCloseButton")
		self.frame.CloseButton:SetPoint("TOPRIGHT", self.frame, "TOPRIGHT", 6, 6)
		self.frame.CloseButton:SetFrameLevel(self.frame:GetFrameLevel() + 20)

		-- Settings
		self.settings = CTalentSettings(self.frame, self)

		-- Resize handle (bottom-right corner)
		local resizeHandle = CreateFrame("Button", nil, self.frame)
		resizeHandle:SetWidth(16)
		resizeHandle:SetHeight(16)
		resizeHandle:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -4, 4)
		resizeHandle:SetFrameLevel(self.frame:GetFrameLevel() + 20)
		resizeHandle:SetScript("OnMouseDown", function()
			local startX, startY = GetCursorPosition()
			local startScale = self.frame:GetScale()
			local left, top = self.frame:GetLeft(), self.frame:GetTop()
			local es = self.frame:GetEffectiveScale()
			local screenLeft = left * es
			local screenTop = top * es
			resizeHandle:SetScript("OnUpdate", function()
				local curX, curY = GetCursorPosition()
				local dx = curX - startX
				local dy = startY - curY
				local delta = (dx + dy) / 2
				local newScale = math.max(MSB_SCALE_MIN, math.min(MSB_SCALE_MAX, startScale + delta / 500))
				self.frame:SetScale(newScale)
				local nes = self.frame:GetEffectiveScale()
				self.frame:ClearAllPoints()
				self.frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", screenLeft / nes, screenTop / nes)
			end)
		end)
		resizeHandle:SetScript("OnMouseUp", function()
			resizeHandle:SetScript("OnUpdate", nil)
			ModernSpellBook_DB.talentScale = self.frame:GetScale()
			local point, _, relPoint, x, y = self.frame:GetPoint()
			ModernSpellBook_DB.talentPosition = { point = point, relPoint = relPoint, x = x, y = y }
		end)
		MSB_AddGrip(resizeHandle)

		-- Vanilla+ setup: Ctrl + mouse wheel makes the window bigger or smaller
		self.frame:EnableMouseWheel(true)
		self.frame:SetScript("OnMouseWheel", function()
			if (not IsControlKeyDown()) then return end
			local s, x, y = MSB_ScaleStep(this, arg1 or 0)
			if (s) then
				ModernSpellBook_DB.talentScale = s
				ModernSpellBook_DB.talentPosition = { point = "CENTER", relPoint = "BOTTOMLEFT", x = x, y = y }
			end
		end)

		-- Title
		self.title = self.frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		self.title:SetPoint("TOP", self.frame, "TOP", 12, -24)
		self.title:SetFont("Fonts\\MORPHEUS.TTF", 16)
		self.title:SetTextColor(1, 0.82, 0)

		-- Points display
		self.points_text = self.frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		self.points_text:SetPoint("BOTTOM", self.frame, "BOTTOM", 0, 30)
		self.points_text:SetFont("Fonts\\FRIZQT__.TTF", 15)
		self.points_text:SetTextColor(1.0, 1.0, 1.0)

		-- Vanilla+ setup: says so when the game itself cannot show some talents
		self.warn_text = self.frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		self.warn_text:SetPoint("BOTTOM", self.frame, "BOTTOM", 0, 12)
		self.warn_text:SetFont("Fonts\\FRIZQT__.TTF", 12)
		self.warn_text:SetTextColor(1, 0.55, 0.2)
		self.warn_text:Hide()

		self.enabled = true

		-- Event handling
		self.event_frame = CreateFrame("Frame")
		self.event_frame:RegisterEvent("PLAYER_TALENT_UPDATE")
		self.event_frame:RegisterEvent("CHARACTER_POINTS_CHANGED")
		self.event_frame:SetScript("OnEvent", function()
			if (tree.frame:IsVisible()) then
				tree:Refresh()
			else
				-- epico-dw-792: the window open but hidden for a moment (a conversation, a flight,
				-- Alt+Z) when the points changed (a level gained while talking): refreshed when it is
				-- back, as the spellbook does (spellUpdateRequired)
				tree.stale = true
			end
		end)
		self.frame:SetScript("OnShow", function()
			if (tree.stale and tree.built) then
				tree.stale = nil
				tree:Refresh()
			end
		end)

		self.specs = {}
		self.built = false
		self.expanded_spec = nil

		-- Expanded detail view
		self.expanded_view = CExpandedSpecFrame(self.frame, MSB_TALENT_CONSTANTS)
		self.expanded_view.parent_tree = self

		-- Back button (high frame level so it stays above expanded view)
		self.back_btn = CreateFrame("Button", nil, self.frame, "UIPanelButtonTemplate")
		self.back_btn:SetWidth(60)
		self.back_btn:SetHeight(22)
		self.back_btn:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 12, -12)
		self.back_btn:SetText("Back")
		self.back_btn:SetFrameLevel(self.frame:GetFrameLevel() + 20)
		self.back_btn:Hide()
		self.back_btn:SetScript("OnClick", function()
			tree:CollapseSpec()
		end)

	end;

	-- ======================== TOGGLE =============================

	Toggle = function(self)
		if (self.frame:IsVisible()) then
			self.frame:Hide()
		else
			if (not self.built) then
				self:BuildSpecs()
				self.built = true
				self:RestoreLayout()
			end
			self:Refresh()
			self.frame:Show()
		end
	end;

	-- Vanilla+ setup: the window is made while the addon's files load, before the game has read
	-- ModernSpellBook_DB, so the saved place and size were never put back after a login or
	-- /reload. Put them back the first time the window opens.
	RestoreLayout = function(self)
		if (not ModernSpellBook_DB) then return end
		if (ModernSpellBook_DB.talentScale) then
			self.frame:SetScale(ModernSpellBook_DB.talentScale)
		end
		local pos = ModernSpellBook_DB.talentPosition
		if (pos and pos.point and pos.relPoint and pos.x and pos.y) then
			self.frame:ClearAllPoints()
			self.frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
		end
	end;

	-- ===================== BUILD SPECS ===========================

	BuildSpecs = function(self)
		local className, englishClass = UnitClass("player")
		self.title:SetText(className .. " Talents")

		-- Class icon before title
		local titleIconFrame = CreateFrame("Frame", nil, self.frame)
		titleIconFrame:SetWidth(24)
		titleIconFrame:SetHeight(24)
		titleIconFrame:SetFrameLevel(self.frame:GetFrameLevel() + 20)
		titleIconFrame:SetPoint("RIGHT", self.title, "LEFT", -8, 0)
		self.title_icon_frame = titleIconFrame
		local titleIcon = titleIconFrame:CreateTexture(nil, "OVERLAY")
		titleIcon:SetAllPoints(titleIconFrame)
		titleIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		titleIcon:SetTexture("Interface\\AddOns\\ModernSpellBook\\Assets\\Talents\\classicon-" .. string.lower(englishClass))

		local numTabs = GetNumTalentTabs()
		-- Offset to center 4-col layout within 7-col panel
		local col_offset = (GRID_COLS_MAX - GRID_COLS_DEFAULT) * CELL_SIZE / 2

		for t = 1, numTabs do
			local tabName, tabIcon, pointsSpent = GetTalentTabInfo(t)
			local numTalents = GetNumTalents(t)

			-- Spec panel container
			-- Anchor by CENTER so SetScale scales from center naturally
			local centerX = FRAME_PAD + (t - 1) * (PANEL_WIDTH + PANEL_PADDING) + PANEL_WIDTH / 2
			local centerY = -VERT_OFFSET - PANEL_HEIGHT / 2

			local panel = CreateFrame("Frame", nil, self.frame)
			panel:SetWidth(PANEL_WIDTH)
			panel:SetHeight(PANEL_HEIGHT)
			panel:SetPoint("CENTER", self.frame, "TOPLEFT", centerX, centerY)
			panel:SetBackdrop({
				bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				tile = true, tileSize = 16, edgeSize = 12,
				insets = { left = 3, right = 3, top = 3, bottom = 3 }
			})
			panel:SetBackdropColor(0.06, 0.06, 0.1, 0.9)


			-- Spec background texture (two 512x512 halves, right-cropped to fit panel)
			local bgBase = "Interface\\AddOns\\ModernSpellBook\\Assets\\Talents\\Backgrounds\\talentbg-" .. string.lower(englishClass) .. "-" .. t
			-- Original image is 1024x512 (2:1). Scale to fit panel height, crop left.
			local scaledWidth = PANEL_HEIGHT * 2
			local visibleFraction = PANEL_WIDTH / scaledWidth
			local leftCrop = 1 - visibleFraction
			-- leftCrop is in 0..1 of the full 1024 image
			-- Left half covers 0..0.5, right half covers 0.5..1.0
			local bgTexLeft = panel:CreateTexture(nil, "ARTWORK")
			local bgTexRight = panel:CreateTexture(nil, "ARTWORK")
			bgTexLeft:SetTexture(bgBase .. "-left")
			bgTexRight:SetTexture(bgBase .. "-right")
			bgTexLeft:SetAlpha(0.6)
			bgTexRight:SetAlpha(0.6)
			if (leftCrop >= 0.5) then
				-- Entire visible area is in the right half
				local rightStart = (leftCrop - 0.5) * 2
				bgTexRight:SetPoint("TOPLEFT", panel, "TOPLEFT", 4, -4)
				bgTexRight:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -4, 4)
				bgTexRight:SetTexCoord(rightStart, 1, 0, 1)
				bgTexLeft:Hide()
			else
				-- Visible area spans both halves
				local leftStart = leftCrop * 2
				local leftVisibleFrac = (0.5 - leftCrop) / (1 - leftCrop)
				local splitX = PANEL_WIDTH * leftVisibleFrac
				bgTexLeft:SetPoint("TOPLEFT", panel, "TOPLEFT", 4, -4)
				bgTexLeft:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 4, 4)
				bgTexLeft:SetWidth(splitX)
				bgTexLeft:SetTexCoord(leftStart, 1, 0, 1)
				bgTexRight:SetPoint("TOPLEFT", bgTexLeft, "TOPRIGHT", 0, 0)
				bgTexRight:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -4, 4)
				bgTexRight:SetTexCoord(0, 1, 0, 1)
			end


			-- Spec header
			local header = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			header:SetPoint("TOP", panel, "TOP", 0, -12)
			header:SetFont("Fonts\\FRIZQT__.TTF", 17, "OUTLINE")
			header:SetText(string.upper(tabName))
			header:SetTextColor(1, 1, 1)

			-- Points counter
			local ptsText = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			ptsText:SetPoint("TOP", header, "BOTTOM", 0, -4)
			ptsText:SetFont("Fonts\\FRIZQT__.TTF", 13)
            if (pointsSpent == 0) then
			    ptsText:SetTextColor(0.6, 0.6, 0.6)
            else
                ptsText:SetTextColor(1.0, 1.0, 1.0)
            end

			-- Talent grid
			local classColors = SPEC_HAZE_COLORS[englishClass]
			local haze_color = (classColors and classColors[t]) or DEFAULT_HAZE_COLOR
			local grid = CTalentGrid(panel, t, CELL_SIZE,
				PANEL_INNER_PAD + col_offset, HEADER_HEIGHT + GRID_VERT_PAD,
				haze_color, GRID_ROWS)

			-- Click panel to expand
			local specIndex = t
			panel:EnableMouse(true)
			panel:SetScript("OnMouseUp", function()
				if (arg1 == "LeftButton") then
					TalentTree:ExpandSpec(specIndex)
				end
			end)

			table.insert(self.specs, {
				panel = panel,
				header = header,
				points_text = ptsText,
				grid = grid,
				tab_index = t,
				tab_name = tabName,
				tab_icon = tabIcon,
			})
		end
	end;

	-- ==================== REBUILD GRIDS ===========================

	RebuildAllGrids = function(self)
		local _, englishClass = UnitClass("player")
		local col_offset = (GRID_COLS_MAX - GRID_COLS_DEFAULT) * CELL_SIZE / 2
		local classColors = SPEC_HAZE_COLORS[englishClass]
		for _, spec in ipairs(self.specs) do
			spec.grid:Hide()
			local haze_color = (classColors and classColors[spec.tab_index]) or DEFAULT_HAZE_COLOR
			spec.grid = CTalentGrid(spec.panel, spec.tab_index, CELL_SIZE,
				PANEL_INNER_PAD + col_offset, HEADER_HEIGHT + GRID_VERT_PAD,
				haze_color, GRID_ROWS)
		end
		-- Rebuild expanded view if open
		if (self.expanded_spec) then
			local spec = self.specs[self.expanded_spec]
			self.expanded_view:Show(spec, self.expanded_spec, classColors)
		end
		self:Refresh()
	end;

	-- ==================== EXPAND / COLLAPSE =======================

	ExpandSpec = function(self, specIndex)
		self.expanded_spec = specIndex
		local spec = self.specs[specIndex]
		local _, englishClass = UnitClass("player")

		-- Hide overview
		for _, s in ipairs(self.specs) do
			s.panel:Hide()
		end
		self.title:Hide()
		if (self.title_icon_frame) then
			self.title_icon_frame:Hide()
		end

		-- Show expanded view
		local classColors = SPEC_HAZE_COLORS[englishClass]
		self.expanded_view:Show(spec, specIndex, classColors)
		self.back_btn:Show()
		self:Refresh()
	end;

	CollapseSpec = function(self)
		self.expanded_spec = nil
		self.expanded_view:Hide()
		self.back_btn:Hide()

		for _, spec in ipairs(self.specs) do
			spec.panel:Show()
		end

		self.title:Show()
		if (self.title_icon_frame) then
			self.title_icon_frame:Show()
		end
		self:Refresh()
	end;

	-- ====================== REFRESH ==============================

	Refresh = function(self)
		local totalSpent = 0
		local totalAvailable = UnitLevel("player") - 9
		if (totalAvailable < 0) then totalAvailable = 0 end

		for _, spec in ipairs(self.specs) do
			local _, _, pointsSpent = GetTalentTabInfo(spec.tab_index)
			spec.points_text:SetText(pointsSpent .. " points")
			totalSpent = totalSpent + pointsSpent
		end

		local remaining = totalAvailable - totalSpent

		for _, spec in ipairs(self.specs) do
			local _, _, pointsSpent = GetTalentTabInfo(spec.tab_index)
			spec.grid:Refresh(pointsSpent, remaining)
		end

		-- Refresh expanded view's grid if visible
		if (self.expanded_spec and self.expanded_view and self.expanded_view.grid) then
			local _, _, pointsSpent = GetTalentTabInfo(self.specs[self.expanded_spec].tab_index)
			self.expanded_view.grid:Refresh(pointsSpent, remaining)
		end

		if (remaining > 0) then
			self.points_text:SetText("|cff00ff00" .. remaining .. "|r TALENT POINT AVAILABLE")
		else
			self.points_text:SetText("NO TALENT POINTS AVAILABLE")
		end

		-- talents the game lists but cannot name, or that arrows point to but are not there
		local missing = 0
		for _, spec in ipairs(self.specs) do
			local g = spec.grid
			missing = missing + math.max(g.nameless or 0, g.missing_prereqs or 0)
		end
		if (missing > 0) then
			self.warn_text:SetText(missing .. " talent" .. (missing == 1 and " is" or "s are")
				.. " missing from your game's data, so no window can show them. Type /msb check.")
			self.warn_text:Show()
		else
			self.warn_text:Hide()
		end
	end;
}

TalentTree = CTalentTree()

-- ============================================================
-- Hook default talent window: open our UI instead
-- ============================================================

local function MSB_HookTalentFrame()
	local orig = ToggleTalentFrame
	ToggleTalentFrame = function()
		if (TalentTree.enabled) then
			TalentTree:Toggle()
		else
			orig()
		end
	end
end

if (ToggleTalentFrame) then
	MSB_HookTalentFrame()
else
	local hookFrame = CreateFrame("Frame")
	hookFrame:RegisterEvent("ADDON_LOADED")
	hookFrame:SetScript("OnEvent", function()
		if (arg1 == "Blizzard_TalentUI" and ToggleTalentFrame) then
			MSB_HookTalentFrame()
			hookFrame:UnregisterEvent("ADDON_LOADED")
		end
	end)
end
