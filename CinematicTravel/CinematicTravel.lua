--[[
	Cinematic Travel - 1.12.1 (Final)
	- WorldFrame gizleme hatası giderildi (Ekranın kararması önlendi)
	- Siyah barların katmanı yükseltildi
	- Eski kodun kusursuz UI gizleme mantığı geri getirildi.
	- Kamp ateşi (Cozy Fire) üstünde /sit yapınca "huzur modu" eklendi.
	- Siyah barlar GetScreenWidth() kullanılarak tam ekran yapıldı.
	- (Kurulum düzeltmesi) Gizlenen her çerçeve kaydedilir ve SADECE gizlenenler geri açılır:
	  mod sürerken sahibi tarafından kapatılan çerçeve kapalı kalır, sonradan açılan kaybolmaz.
	  Uçuş + kamp ateşi üst üste gelince liste artık silinmiyor (arayüzün kaybolması önlendi).
	- (Kurulum düzeltmesi) SitOrStand/DoEmote kancaları tüm argümanları ve dönüşleri zincirler.
	- (Kurulum düzeltmesi) /ctravel: acil durumda arayüzü hemen geri getirir.
--]]

local CT = CreateFrame("Frame")
CinematicTravel = CT

local isFlying = false
local isCampfireResting = false
local uiHidden = false      -- arayüz şu an bizim tarafımızdan gizli mi
local scanning = false      -- gizleme sırasında zincirleme Hide/Show çağrıları "sahibin isteği" sayılmaz
local skipFlight = false    -- /ctravel ile bu uçuşta sinema modu kapatıldı
local boardByUs = false     -- söylenti kitabını kamp ateşi modu mu açtı
local sitGuess = false      -- oyuncu oturuyor mu (tahmin: SitOrStand bir aç/kapa düğmesidir)
local sitX, sitY = 0, 0
local HiddenFrames = {}     -- { frame, want, ... } kayıtları, gizleme sırasıyla
local HiddenSet = {}        -- frame -> kayıt
local VOFrames = {}

-- ============================================================
-- SİYAH BARLAR (iki köşeye bağlı: her çözünürlükte ve UI ölçeğinde tam ekran)
-- ============================================================

local function ShowBlackBars()
    local screenHeight = GetScreenHeight() or 768
    local barHeight = screenHeight * 0.15

    if not TravelTopBlackBar then
        TravelTopBlackBar = CreateFrame("Frame", nil, UIParent)
        -- FIX: BACKGROUND yerine HIGH kullanıldı (Görünürlüğü garanti altına alır)
        TravelTopBlackBar:SetFrameStrata("HIGH") 
        TravelTopBlackBar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        TravelTopBlackBar:SetBackdropColor(0, 0, 0, 1)
        TravelTopBlackBar:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -5, 5)
        TravelTopBlackBar:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 5, 5)
    end
    TravelTopBlackBar:SetHeight(barHeight + 10)
    TravelTopBlackBar:Show()

    if not TravelBottomBlackBar then
        TravelBottomBlackBar = CreateFrame("Frame", nil, UIParent)
        TravelBottomBlackBar:SetFrameStrata("HIGH") -- FIX: HIGH katmanı
        TravelBottomBlackBar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        TravelBottomBlackBar:SetBackdropColor(0, 0, 0, 1)
        TravelBottomBlackBar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", -5, -5)
        TravelBottomBlackBar:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 5, -5)
    end
    TravelBottomBlackBar:SetHeight(barHeight + 10)
    TravelBottomBlackBar:Show()
end

local function HideBlackBars()
    if TravelTopBlackBar then TravelTopBlackBar:Hide() end
    if TravelBottomBlackBar then TravelBottomBlackBar:Hide() end
end

-- ============================================================
-- GİZLEME (Eski kodun kusursuz taraması)
-- ============================================================

-- Asla gizlenmeyenler
local KeepNames = {
    -- FIX: Oyun motorunun 3D dünyası ve hata mesajları ASLA gizlenmemeli
    WorldFrame = true, UIErrorsFrame = true, GameTooltip = true,
    -- ImmersiveDialogUI klavye dinleyicisi
    DGossipKeyFrame = true,
    -- Bizim kitabımız ve bildirimlerimiz açık kalmalı
    InnkeeperRumorBoard = true, InnkeeperRumorNotice = true,
    -- Bölge yazıları uçuşun parçası (ElegantSubZones, ZoneIntro, oyunun kendi yazısı)
    ZoneTextFrame = true, SubZoneTextFrame = true, ElegantSubZoneFrame = true, ZoneIntroFrame = true,
    -- Onay pencereleri (grup daveti, diriltme, çağırma...) gizlenirse cevapsız kalır
    StaticPopup1 = true, StaticPopup2 = true, StaticPopup3 = true, StaticPopup4 = true,
    -- Oyunun kendi ara sahneleri
    CinematicFrame = true, MovieFrame = true,
}
    
-- Hiçbir şey çizmeyen zamanlayıcı çerçeveleri (ör. WIIIUI_lowHPEvent): gizlenirse OnUpdate'leri durur.
local function IsHelperFrame(frame)
    if not frame.GetScript or not frame:GetScript("OnUpdate") then return false end
    if frame.GetRegions and frame:GetRegions() then return false end
    if frame.GetChildren and frame:GetChildren() then return false end
    local w, h = frame:GetWidth(), frame:GetHeight()
    return (not w or w == 0) or (not h or h == 0)
end

local function ShouldKeepFrame(frame)
    if frame == CT or frame == TravelTopBlackBar or frame == TravelBottomBlackBar then return true end
    local name = frame.GetName and frame:GetName()
    if name then
        if string.find(name, "^Travel") then return true end
        if KeepNames[name] then return true end
    end
    return IsHelperFrame(frame)
end
    
-- Kaydı bırak: Show/Hide eski haline döner (başka bir eklenti üstüne yazdıysa onunkine dokunulmaz)
local function Untrack(rec)
    rec.active = false
    local f = rec.frame
    if rawget(f, "Show") == rec.showWrap then f.Show = rec.rawShow end
    if rawget(f, "Hide") == rec.hideWrap then f.Hide = rec.rawHide end
end
    
local function Forget(rec)
    Untrack(rec)
    HiddenSet[rec.frame] = nil
    for i = table.getn(HiddenFrames), 1, -1 do
        if HiddenFrames[i] == rec then
            table.remove(HiddenFrames, i)
            break
        end
    end
end
    
-- Çerçeveyi gizle ve kaydet. Mod sürerken:
--   sahibi Hide() derse -> kapalı kalmak istiyor, geri açılmaz
--   sahibi Show() derse -> hemen görünür ve kayıttan çıkar (kullanıcının açtığı çanta vb. kaybolmaz)
local function TrackAndHide(frame)
    if HiddenSet[frame] then return end
    local rec = { frame = frame, want = true, active = true }
    rec.rawShow = rawget(frame, "Show")
    rec.rawHide = rawget(frame, "Hide")
    rec.show = frame.Show
    rec.hide = frame.Hide
    rec.showWrap = function(self)
        if rec.active then
            if scanning then return end -- bizim gizlememizin yan etkisi: yok say
            Forget(rec)
        end
        return rec.show(self)
    end
    rec.hideWrap = function(self)
        if rec.active and not scanning then rec.want = false end
        return rec.hide(self)
    end
    frame.Show = rec.showWrap
    frame.Hide = rec.hideWrap
    HiddenSet[frame] = rec
    table.insert(HiddenFrames, rec)

    pcall(rec.hide, frame)
    if frame.IsShown and frame:IsShown() then
        -- Başka bir eklenti gizlenmesine izin vermiyor: dokunma
        Forget(rec)
    end
end

local function HideAllUI()
    uiHidden = true

    -- 1) Önce görünenlerin listesi: gizlerken çalışan OnHide'lar (ör. WIIIUI) listeyi bozmasın
    local candidates = {}
    local children = { UIParent:GetChildren() }
    for _, frame in ipairs(children) do
        if frame:IsVisible() and not HiddenSet[frame] and not ShouldKeepFrame(frame) then
            table.insert(candidates, frame)
        end
    end

    -- WIIIUI özel ikonları (Texture oldukları için GetChildren ile yakalanamaz)
    local w3Icons = {
        PlayerRestIcon, PlayerRestGlow, PlayerStatusGlow, 
        PlayerAttackIcon, PlayerAttackGlow, PlayerPVPIcon, 
        PlayerLeaderIcon, PlayerMasterIcon
    }
    -- UIParent'e taşınmış diğer dokular (WIIIUI bunları UIParent'e bağlar)
    if UIParent.GetRegions then
        local regions = { UIParent:GetRegions() }
        for _, region in ipairs(regions) do
            table.insert(w3Icons, region)
        end
    end
    for _, icon in ipairs(w3Icons) do
        if icon and icon.IsVisible and icon:IsVisible() and not HiddenSet[icon] then
            table.insert(candidates, icon)
        end
    end

    -- 2) Gizle
    scanning = true
    for _, frame in ipairs(candidates) do
        local lowerName = string.lower(frame:GetName() or "")

        -- Ses eklentilerini Alpha ile gizle (yoksa oyun çökebilir)
        if string.find(lowerName, "voiceover") or string.find(lowerName, "aivoice") then
            local known = false
            for _, data in ipairs(VOFrames) do
                if data.frame == frame then known = true end
            end
            if not known then
                table.insert(VOFrames, {frame = frame, alpha = frame:GetAlpha()})
                frame:SetAlpha(0)
            end
        else
            -- Geri kalan HER ŞEYİ gizle (WIIIUI, ActionBar, Minimap vs.)
            pcall(TrackAndHide, frame)
        end
    end
    scanning = false
end

-- NPC ile etkileşim pencereleri: gizlenince oyun etkileşimi kapatır, geri açılırsa boş kalırlar
local NoRestoreNames = {
    GossipFrame = true, QuestFrame = true, MerchantFrame = true, TaxiFrame = true,
    BankFrame = true, MailFrame = true, OpenMailFrame = true, LootFrame = true, TradeFrame = true,
    TabardFrame = true, GuildRegistrarFrame = true, PetitionFrame = true, ItemTextFrame = true,
    PetStableFrame = true, TradeSkillFrame = true, CraftFrame = true, ClassTrainerFrame = true,
    AuctionFrame = true, BattlefieldFrame = true,
}

-- Uçuş bittiğinde asılı kalmaması gerekenleri filtrele
local function ShouldRestoreFrame(name)
    if not name then return true end
    if NoRestoreNames[name] then return false end
    local lowerName = string.lower(name)
    
    if string.find(lowerName, "gossip") then return false end
    if string.find(lowerName, "questframe") then return false end
    if string.find(lowerName, "dquest") then return false end
    if string.find(lowerName, "taxiframe") then return false end
    if string.find(lowerName, "merchant") then return false end

    if string.find(lowerName, "targetframe") then
        if not UnitExists("target") then return false end
    end
    
    return true
end

local function RestoreAllUI()
    if not uiHidden then return end
    uiHidden = false

    for _, data in ipairs(VOFrames) do
        local f = data.frame
        -- AI_VoiceOver bu arada kendi alfasını değiştirdiyse ona karışma
        if f and f.SetAlpha and f:GetAlpha() < 0.01 then
            f:SetAlpha(data.alpha or 1)
        end
    end
    
    local list = HiddenFrames
    HiddenFrames = {}
    HiddenSet = {}
    VOFrames = {}

    -- Önce bütün Show/Hide'lar eski haline, sonra açılış (OnShow'lar gerçek fonksiyonları görsün)
    for _, rec in ipairs(list) do
        Untrack(rec)
    end
    for _, rec in ipairs(list) do
        local frame = rec.frame
        if rec.want and frame and frame.Show then
            local name = nil
            if frame.GetName then name = frame:GetName() end
            if ShouldRestoreFrame(name) then
                -- Bir çerçevenin hatası geri kalanların açılmasını engellemesin
                pcall(frame.Show, frame)
            end
        end
    end
end

-- ============================================================
-- MOD BAŞLAT / BİTİR
-- ============================================================

-- Tek karar noktası: bir mod açıksa arayüz gizli, hiçbiri açık değilse geri gelir
local function UpdateMode()
    if (isFlying and not skipFlight) or isCampfireResting then
        HideAllUI() -- zaten gizliyse sadece yeni görünenleri ekler
        ShowBlackBars()
    else
        RestoreAllUI()
        HideBlackBars()
    end
end

local function StartCinematicMode()
    if isFlying then return end
    isFlying = true
    if skipFlight then return end
    ClearTarget()
    UpdateMode()
end

local function StopCinematicMode()
    if not isFlying then return end
    isFlying = false
    skipFlight = false
    UpdateMode()
end

-- ============================================================
-- KAMP ATEŞİ DİNLENME MODU (Yeni)
-- ============================================================

local CampTooltip = CreateFrame("GameTooltip", "CampfireScanTooltip", nil, "GameTooltipTemplate")
CampTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

local function HasCozyFireBuff()
    for i = 0, 31 do
        local buffIndex = GetPlayerBuff(i, "HELPFUL")
        if buffIndex and buffIndex > -1 then
            local tex = GetPlayerBuffTexture(buffIndex)
            if tex and string.find(string.lower(tex), "spell_fire_fire") then
                -- Gizli tooltip sahibini kaybeder: her taramada yeniden bağla
                CampTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
                CampTooltip:ClearLines()
                CampTooltip:SetPlayerBuff(buffIndex)
                local buffName = CampfireScanTooltipTextLeft1 and CampfireScanTooltipTextLeft1:GetText()
                if buffName then
                    local lower = string.lower(buffName)
                    if string.find(lower, "cozy fire") or string.find(lower, "campfire") then
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- InnkeeperRumors 2.2 sözleşmesi: InnkeeperRumors:ShowBoard(zone, silent, fromNpc),
-- InnkeeperRumorBoard.tab (2 = Taken), InnkeeperRumors_DB.heard[zone]
local function CanOpenBoard()
    return InnkeeperRumors and InnkeeperRumors.ShowBoard and InnkeeperRumorBoard
end

local function OpenRumorsBookSafely()
    if not CanOpenBoard() then return end
    local z = GetRealZoneText()
    if not z or z == "" then return end
    if InnkeeperRumors_DB and InnkeeperRumors_DB.heard and InnkeeperRumors_DB.heard[z] then
        InnkeeperRumors:ShowBoard(z)
    else
        InnkeeperRumorBoard.tab = 2
        InnkeeperRumors:ShowBoard(z, true)
    end
end

local function StopCampfireMode()
    if not isCampfireResting then return end
    isCampfireResting = false
    -- Sadece bizim açtığımız kitabı kapat (önceden açıksa açık kalsın)
    if boardByUs and InnkeeperRumorBoard and InnkeeperRumorBoard:IsShown() then
        InnkeeperRumorBoard:Hide()
    end
    boardByUs = false
    UpdateMode()
end

local function StartCampfireMode()
    if isCampfireResting or isFlying or UnitAffectingCombat("player") then return end
    -- Mod kitap kapanınca biter: kitap açılamıyorsa arayüzü hiç gizleme
    if not CanOpenBoard() then return end
    local z = GetRealZoneText()
    if not z or z == "" then return end
    isCampfireResting = true
    boardByUs = not InnkeeperRumorBoard:IsShown()
    UpdateMode()
    OpenRumorsBookSafely()
    if not InnkeeperRumorBoard:IsShown() then
        StopCampfireMode()
    end
end

-- ============================================================
-- /sit YAKALAMA
-- ============================================================

local function PlayerPos()
    local x, y = GetPlayerMapPosition("player")
    return x or 0, y or 0
end

local function SatDown()
    sitGuess = true
    sitX, sitY = 0, 0
    if not (WorldMapFrame and WorldMapFrame:IsVisible()) then
        sitX, sitY = PlayerPos()
    end
end

if not CT.emoteHooked then
    CT.emoteHooked = true

    local origDoEmote = DoEmote
    if origDoEmote then
        DoEmote = function(...)
            local ret = { origDoEmote(unpack(arg)) }
            local emote = arg[1]
            if type(emote) == "string" then
                local e = string.upper(emote)
                if e == "SIT" then
                    SatDown()
                    if HasCozyFireBuff() then
                        StartCampfireMode()
                    end
                elseif e == "STAND" then
                    sitGuess = false
                    if isCampfireResting then
                        StopCampfireMode()
                    end
                end
            end
            return unpack(ret)
        end
    end

    -- Zincirli kanca: ShaguTweaks (auto-dismount) da SitOrStand() çağırır.
    -- SitOrStand bir aç/kapa düğmesidir: oturan oyuncu için bu basış "kalk" demektir;
    -- kitap kapandıktan sonra kalkarken mod yeniden başlamasın.
    local origSitOrStand = SitOrStand
    if origSitOrStand then
        SitOrStand = function(...)
            -- ShaguTweaks (auto-dismount) bunu "ayakta olmalısınız" hatasının olay işleyicisinden
            -- çağırır: o anki olay bu hataysa çağrı her zaman "kalk"tır (olay sırası fark etmez).
            local wasSitting = sitGuess
                or (event == "UI_ERROR_MESSAGE" and SPELL_FAILED_NOT_STANDING and arg1 == SPELL_FAILED_NOT_STANDING)
            local ret = { origSitOrStand(unpack(arg)) }
            if wasSitting then
                sitGuess = false
                if isCampfireResting then
                    StopCampfireMode()
                end
            else
                SatDown()
                if not isCampfireResting and HasCozyFireBuff() then
                    StartCampfireMode()
                end
            end
            return unpack(ret)
        end
    end
end

-- ============================================================
-- ONAY / TAKİP (Eski kodun OnUpdate mantığı, 1.12 uyumlu)
-- ============================================================

local updateTimer = 0
CT:SetScript("OnUpdate", function()
    updateTimer = updateTimer + arg1
    if updateTimer < 0.5 then return end
    updateTimer = 0

    -- Uçuş kontrolü (1.12 için UnitOnTaxi güvenli çağrı)
    local onTaxi = UnitOnTaxi and UnitOnTaxi("player")
    if onTaxi and not isFlying then
        StartCinematicMode()
    elseif not onTaxi and isFlying then
        StopCinematicMode()
    end

    -- Kamp ateşi kontrolü
    if isCampfireResting then
        if not HasCozyFireBuff() or UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") then
            StopCampfireMode()
        elseif not InnkeeperRumorBoard or not InnkeeperRumorBoard:IsShown() then
            StopCampfireMode()
        end
    end

    -- Yürüyen oyuncu artık oturmuyor. Dünya haritası açıkken ya da harita başka bölgedeyken
    -- (0,0 gelir) konum güvenilmez: sayma.
    if sitGuess and not (WorldMapFrame and WorldMapFrame:IsVisible()) then
        local x, y = PlayerPos()
        if x ~= 0 or y ~= 0 then
            if sitX == 0 and sitY == 0 then
                sitX, sitY = x, y
            elseif math.abs(x - sitX) > 0.0005 or math.abs(y - sitY) > 0.0005 then
                sitGuess = false
            end
        end
    end

    -- Emniyet: hiçbir mod açık değilken arayüz gizli kalmasın
    if uiHidden and not isCampfireResting and not (isFlying and not skipFlight) then
        UpdateMode()
    end
end)

-- Çıkış / /reload / bağlantı kopması: kayıtlı ayarlar (ör. pfQuest takipçisi "gizli") yanlış kaydedilmesin
CT:RegisterEvent("PLAYER_LOGOUT")
CT:RegisterEvent("PLAYER_DEAD")
CT:RegisterEvent("PLAYER_REGEN_DISABLED")
CT:RegisterEvent("UI_ERROR_MESSAGE")
CT:SetScript("OnEvent", function()
    if event == "UI_ERROR_MESSAGE" then
        -- "You must be standing to do that": oyuncu oturuyor (sandalye vb.). ShaguTweaks bunun üzerine
        -- SitOrStand() çağırıp kaldırır; o çağrı "otur" sanılıp mod başlamasın.
        if SPELL_FAILED_NOT_STANDING and arg1 == SPELL_FAILED_NOT_STANDING then
            sitGuess = true
            sitX, sitY = 0, 0
        end
        return
    end
    if event == "PLAYER_LOGOUT" then
        isFlying = false
        isCampfireResting = false
        RestoreAllUI()
        HideBlackBars()
    elseif isCampfireResting then
        -- Ölüm ya da savaş: huzur modu hemen biter
        StopCampfireMode()
    end
end)

-- ============================================================
-- /ctravel : acil durum ve bu uçuş için aç/kapa
-- ============================================================

SLASH_CINEMATICTRAVEL1 = "/ctravel"
SLASH_CINEMATICTRAVEL2 = "/cinematictravel"
SlashCmdList["CINEMATICTRAVEL"] = function(msg)
    if isCampfireResting then
        StopCampfireMode()
    elseif isFlying then
        skipFlight = not skipFlight
        UpdateMode()
    else
        UpdateMode()
    end
    if isFlying and skipFlight then
        DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[Cinematic Travel]|r UI restored for this flight. Type /ctravel again to hide it.")
    elseif isFlying then
        DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[Cinematic Travel]|r Cinematic mode on.")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[Cinematic Travel]|r UI is visible. /ctravel during a flight turns the cinematic view off or on.")
    end
end
