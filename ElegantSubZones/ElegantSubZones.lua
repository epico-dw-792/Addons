--[[
	ElegantSubZones - 1.12.1 (Font Destroyer)
	- Motorun Hide/Alpha müdahalelerini ezmesini engellemek için, yazının FontString'i tamamen hacklendi.
	- 'SetText' ve 'Show' fonksiyonları kalıcı olarak boşaltıldı.
	- (Kurulum) Her karede çalışan "bekçi" kaldırıldı: SetText zaten boş, bekçi hiçbir şey yapmıyordu.
	- (Kurulum) Yeni bölgeye girince büyük yazı bölge adı, altında küçük yazıyla alt bölge ve
	  bölgenin PvP durumu (oyunun kapattığımız yazısındaki bilgi). Bina içleri (ZONE_CHANGED_INDOORS) eklendi.
	- (Kurulum) ZoneIntro ile sıra: ZoneIntro'nun ilk giriş sahnesi beklerken/sürerken bu yazı bekler,
	  sahne bitince yalnızca alt bölge adı gösterilir (bölge adı iki kez çıkmaz).
	- (Kurulum 1.1) Uçuş/diyalog bantları ekrandayken yazı bandın üstünde (DIALOG katmanı) çıkar.
--]]

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ZONE_CHANGED")
frame:RegisterEvent("ZONE_CHANGED_INDOORS")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")

local lastSub = ""        -- son duyurulan alt bölge (aynı yazı iki kez çıkmasın)

-- Bizim Şık Arayüzümüz
local SubZoneFrame = CreateFrame("Frame", "ElegantSubZoneFrame", UIParent)
SubZoneFrame:SetWidth(800)
SubZoneFrame:SetHeight(50)
SubZoneFrame:SetPoint("TOP", UIParent, "TOP", 0, -150)
SubZoneFrame:SetAlpha(0)
SubZoneFrame:Hide()

SubZoneFrame.text = SubZoneFrame:CreateFontString(nil, "OVERLAY")
SubZoneFrame.text:SetFont("Fonts\\MORPHEUS.TTF", 32)
SubZoneFrame.text:SetPoint("CENTER", SubZoneFrame, "CENTER", 0, 0)
SubZoneFrame.text:SetTextColor(1, 0.82, 0, 1) -- Altın sarısı
SubZoneFrame.text:SetJustifyH("CENTER")
SubZoneFrame.text:SetShadowColor(0, 0, 0, 1)
SubZoneFrame.text:SetShadowOffset(2, -2)

-- Yeni bölgede: alt bölge adı (küçük)
SubZoneFrame.sub = SubZoneFrame:CreateFontString(nil, "OVERLAY")
SubZoneFrame.sub:SetFont("Fonts\\MORPHEUS.TTF", 20)
SubZoneFrame.sub:SetPoint("TOP", SubZoneFrame.text, "BOTTOM", 0, -4)
SubZoneFrame.sub:SetTextColor(1, 0.92, 0.75, 1)
SubZoneFrame.sub:SetJustifyH("CENTER")
SubZoneFrame.sub:SetShadowColor(0, 0, 0, 1)
SubZoneFrame.sub:SetShadowOffset(1, -1)

-- Yeni bölgede: PvP durumu ("(Contested Territory)" vb.)
SubZoneFrame.pvp = SubZoneFrame:CreateFontString(nil, "OVERLAY")
SubZoneFrame.pvp:SetFont("Fonts\\FRIZQT__.TTF", 13)
SubZoneFrame.pvp:SetPoint("TOP", SubZoneFrame.sub, "BOTTOM", 0, -4)
SubZoneFrame.pvp:SetJustifyH("CENTER")
SubZoneFrame.pvp:SetShadowColor(0, 0, 0, 1)
SubZoneFrame.pvp:SetShadowOffset(1, -1)

-- Animasyon Değişkenleri
local state = "hidden"
local alpha = 0
local holdTimer = 0

local function SubZone_OnUpdate()
    local elapsed = arg1 or 0

    if state == "fadein" then
        alpha = alpha + (elapsed * 1.5)
        if alpha >= 1 then
            alpha = 1
            state = "hold"
            holdTimer = 0
        end
    elseif state == "hold" then
        holdTimer = holdTimer + elapsed
        if holdTimer >= 3 then
            state = "fadeout"
        end
    elseif state == "fadeout" then
        alpha = alpha - (elapsed * 1)
        if alpha <= 0 then
            alpha = 0
            state = "hidden"
            this:Hide()
            this:SetScript("OnUpdate", nil)
        end
    end

    this:SetAlpha(alpha)
end

-- Cinematic Travel'ın (ve ImmersiveDialogUI'nin) siyah bantları HIGH katmanında ve ekranın %18'i;
-- UI ölçeği küçükken (0.64'te bant 216 birim) bu yazı (üstten 150-232) bandın altında kalıp görünmüyordu.
-- Bantlar ekrandayken yazı bandın üstüne çıkar; bant yokken eskisi gibi MEDIUM katmanındadır.
local function BandsShown()
    if TravelTopBlackBar and TravelTopBlackBar:IsVisible() then return true end
    if DQuestTopBlackBar and DQuestTopBlackBar:IsVisible() then return true end
    return false
end

local function ShowSubZone(zoneName, subText, pvpText, r, g, b)
    if BandsShown() then
        SubZoneFrame:SetFrameStrata("DIALOG")
    else
        SubZoneFrame:SetFrameStrata("MEDIUM")
    end
    SubZoneFrame.text:SetText(zoneName)
    SubZoneFrame.sub:SetText(subText or "")
    SubZoneFrame.pvp:SetText(pvpText or "")
    SubZoneFrame.pvp:SetTextColor(r or 1, g or 1, b or 1, 1)
    SubZoneFrame:Show()
    
    state = "fadein"
    alpha = 0
    SubZoneFrame:SetAlpha(alpha)
    
    SubZoneFrame:SetScript("OnUpdate", SubZone_OnUpdate)
end

-- ============================================================
-- YEŞİL YAZIYI KÖKÜNDEN YOK ETME FONKSİYONU (FONT HACK)
-- ============================================================
local destroyed = false
local function DestroyGreenText()
    if destroyed then return end
    destroyed = true

    -- 1. Çerçeveyi engelle
    if ZoneTextFrame then
        ZoneTextFrame:Hide()
        ZoneTextFrame:SetAlpha(0)
        ZoneTextFrame.Show = function() end
        ZoneTextFrame.SetAlpha = function(self) self:Hide() end
    end

    -- 2. Yazıyı yazdıran FontString'leri hackle
    if ZoneTextString then
        ZoneTextString:SetText("")
        -- Oyun yazı yazmaya çalıştığında fonksiyonu tamamen boşalt
        ZoneTextString.SetText = function() end 
    end

    if SubZoneTextString then
        SubZoneTextString:SetText("")
        -- Oyun yazı yazmaya çalıştığında fonksiyonu tamamen boşalt
        SubZoneTextString.SetText = function() end
    end
    -- Not: SubZoneTextFrame açık kalır; "Free-For-All PvP Zone" uyarısı (PVPArenaTextString) oradan gelir.
end

-- Oyunun kendi PvP bilgisi (FrameXML ZoneText.xml SetZoneText ile aynı renkler)
local function PvPLine()
    if not GetZonePVPInfo then return nil end
    local pvpType, factionName = GetZonePVPInfo()
    if (pvpType == "friendly" or pvpType == "hostile") and factionName and FACTION_CONTROLLED_TERRITORY then
        if pvpType == "friendly" then
            return string.format(FACTION_CONTROLLED_TERRITORY, factionName), 0.1, 1.0, 0.1
        end
        return string.format(FACTION_CONTROLLED_TERRITORY, factionName), 1.0, 0.1, 0.1
    elseif pvpType == "contested" and CONTESTED_TERRITORY then
        return CONTESTED_TERRITORY, 1.0, 0.7, 0
    end
    return nil
end

-- kind: "area" yeni bölge, "sub" alt bölge, "intro" ZoneIntro sahnesinden sonra
local function Announce(kind)
    local zone = GetZoneText() or ""
    local subzone = GetSubZoneText() or ""
    if subzone == zone then subzone = "" end

    if kind == "area" then
        if zone == "" then return end
        lastSub = subzone
        local pvpText, r, g, b = PvPLine()
        ShowSubZone(zone, subzone, pvpText, r, g, b)
    elseif kind == "intro" then
        -- Bölge adını ZoneIntro zaten gösterdi: sadece nerede olduğumuz
        lastSub = subzone
        if subzone ~= "" then
            ShowSubZone(subzone)
        end
    else
        if subzone == lastSub then return end
        lastSub = subzone
        local displayName = zone
        if subzone ~= "" then
            displayName = subzone
        end
        if displayName ~= "" then
            ShowSubZone(displayName)
        end
    end
end

-- Olaydan bir kare sonra karar ver: ZoneIntro aynı olayda "busy" bayrağını kurmuş olsun
local pendingKind = nil
local waited = 0
local waitedForIntro = false

local function Wait_OnUpdate()
    waited = waited + (arg1 or 0)
    local intro = ZoneIntroFrame and ZoneIntroFrame.busy
    if intro and waited < 30 then
        waitedForIntro = true
        return
    end
    frame:SetScript("OnUpdate", nil)
    local kind = pendingKind
    pendingKind = nil
    if waitedForIntro then
        kind = "intro"
    end
    waitedForIntro = false
    Announce(kind)
end

frame:SetScript("OnEvent", function()
    if event == "PLAYER_LOGIN" then
        DestroyGreenText()
        return
    end
        
    DestroyGreenText() -- Bölge değiştiğinde tekrar yok et (zaten yapıldıysa bir şey yapmaz)
        
    if event == "ZONE_CHANGED_NEW_AREA" or pendingKind == "area" then
        pendingKind = "area"
    else
        pendingKind = "sub"
    end
    waited = 0
    frame:SetScript("OnUpdate", Wait_OnUpdate)
end)
        
-- Arayüz yüklenirken oyunun yazısı hiç görünmesin
DestroyGreenText()
        