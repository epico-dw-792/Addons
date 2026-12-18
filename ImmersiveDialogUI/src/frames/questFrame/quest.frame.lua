--[[
	quest.frame.lua (1.12 uyumlu, KESİN Çözüm)
	- FIX: DeclineQuest() ve CloseQuest() sunucu sinyalleri eklendi. Böylece ESC'ye basmadan NPC ile tekrar konuşulabilir.
	- FIX: DQuestFrame tam ekran yerine 900x512 yapıldı.
	- FIX: QUEST_FINISHED ve buton tıklamaları artık gecikmeli gizleme (DQuest_ScheduleHide) kullanıyor.
	       Böylece NPC ile zincirleme konuşmalarda (accept -> detail, complete -> reward -> detail vs.)
	       ekranın kapanıp yeniden açılması (flicker) engelleniyor.
--]]

---@diagnostic disable: undefined-global

if not GetScreenWidth then
    GetScreenWidth  = function() return UIParent:GetWidth()  or 1024 end
    GetScreenHeight = function() return UIParent:GetHeight() or 768  end
end

MAX_NUM_QUESTS = 32;
MAX_NUM_ITEMS = 10;
MAX_REQUIRED_ITEMS = 6;
QUEST_DESCRIPTION_GRADIENT_LENGTH = 30;
QUEST_DESCRIPTION_GRADIENT_CPS = 40;
QUESTINFO_FADE_IN = 0;
local QUEST_TEXT_FADE_DURATION = 0;
local Text_Language = false

local KEY_YES = "E"
local KEY_NO = "R"
local KEY_VOICE = "V"

IDUI_QuestLevelCache = IDUI_QuestLevelCache or {}

local LayoutConfig = {
    TitleBottomOffset = 100,
    TextBottomOffset = 15,
    TextWidthPct = 0.80,
    RightColumnXOffset = -500,
    RightColumnYOffset = 180,
    RightColumnWidthPct = 0.15,
    AcceptButtonYOffset = 45,
    AncillaryInitialYOffset = -40,
    AncillarySpacing = -35,
    ItemGridColumnSpacing = 50,
    ItemGridRowSpacing = -5,
    FontSize = 19,
    WordMinLimit = 3,
    IfCameraMode = 1,
    IfButtonShow = 1,
    IfXBOXButton = 0,
};

local function UpdateSettings()
    if not ImmersiveUIDB then return end

    LayoutConfig.TitleBottomOffset = 100
    LayoutConfig.TextBottomOffset = 15
    LayoutConfig.RightColumnYOffset = 180

    LayoutConfig.TextWidthPct = ImmersiveUIDB.TextWidthPct or LayoutConfig.TextWidthPct
    LayoutConfig.RightColumnXOffset = ImmersiveUIDB.RightColumnXOffset or LayoutConfig.RightColumnXOffset
    LayoutConfig.RightColumnWidthPct = ImmersiveUIDB.RightColumnWidthPct or LayoutConfig.RightColumnWidthPct
    LayoutConfig.AncillaryInitialYOffset = ImmersiveUIDB.AncillaryInitialYOffset or LayoutConfig.AncillaryInitialYOffset
    LayoutConfig.AncillarySpacing = ImmersiveUIDB.AncillarySpacing or LayoutConfig.AncillarySpacing
    LayoutConfig.ItemGridColumnSpacing = ImmersiveUIDB.ItemGridColumnSpacing or LayoutConfig.ItemGridColumnSpacing
    LayoutConfig.ItemGridRowSpacing = ImmersiveUIDB.ItemGridRowSpacing or LayoutConfig.ItemGridRowSpacing
    LayoutConfig.FontSize = ImmersiveUIDB.FontSize or LayoutConfig.FontSize
    LayoutConfig.WordMinLimit = ImmersiveUIDB.xOffsetOffset or LayoutConfig.WordMinLimit
    LayoutConfig.IfCameraMode = ImmersiveUIDB.IfCameraMode or LayoutConfig.IfCameraMode
    LayoutConfig.IfButtonShow = ImmersiveUIDB.IfButtonShow or LayoutConfig.IfButtonShow
    LayoutConfig.IfXBOXButton = ImmersiveUIDB.IfXBOXButton or LayoutConfig.IfXBOXButton

    if ImmersiveUIDB.TextLanguage ~= nil then
        Text_Language = ImmersiveUIDB.TextLanguage
    end
    KEY_YES = ImmersiveUIDB.KEY_YES or KEY_YES
    KEY_NO = ImmersiveUIDB.KEY_NO or KEY_NO
    KEY_VOICE = ImmersiveUIDB.KEY_VOICE or KEY_VOICE
end

local layoutApplied = {};

DQuestTextChunks, DRewardTextChunks, DGreetingTextChunks, DProgressTextChunks = {}, {}, {}, {};
DQuestCurrentChunkIndex, DRewardCurrentChunkIndex, DGreetingCurrentChunkIndex, DProgressCurrentChunkIndex = 1, 1, 1, 1;
DQuestTextFullyDisplayed, DRewardTextFullyDisplayed, DGreetingTextFullyDisplayed, DProgressTextFullyDisplayed = false, false, false, false;

-- YENİ: Geçişlerde frame'in kapanmasını önlemek için gecikmeli gizleme
DQuestPendingHide = false
DQuestHideTimer = 0
local DQUEST_HIDE_DELAY = 0.15  -- oyuncu bitirdi (Goodbye, Decline, Escape): hemen kapan
-- FIX: Sunucunun cevap vereceği adımlarda (ödül alındı, "Continue", görev kabul edildi) devam görevi, ödül
-- sayfası ya da NPC menüsü 150 ms'den geç gelebiliyordu (ping + sunucu). O arada pencere kapanıyor, kara
-- bantlar kalkıyor, kamera çıkıp hemen geri giriyordu. Bu adımlarda 1 sn bekleniyor: cevap gelirse diyalog
-- kesintisiz sürüyor, gelmezse sahne kapanıyor.
DQUEST_WAIT_SERVER = 1.0

-- delay: kaç saniye sonra kapanacağı (verilmezse DQUEST_HIDE_DELAY). Daha uzun bir bekleme sürüyorsa
-- kısaltılmaz: QUEST_FINISHED ödülden hemen sonra gelir ve 1 sn'lik beklemeyi 150 ms'ye indirmemeli.
function DQuest_ScheduleHide(delay)
    delay = delay or DQUEST_HIDE_DELAY
    if DQuestPendingHide and DQuestHideTimer > delay then return end
    DQuestPendingHide = true
    DQuestHideTimer = delay
    -- sayfa bitti: yazılar hemen kaybolur, kara bantlar ve kamera beklerken yerinde kalır
    if DQuestFrame then DQuestFrame:SetAlpha(0) end
end

function DQuest_CancelHide()
    DQuestPendingHide = false
    DQuestHideTimer = 0
    if DQuestFrame then DQuestFrame:SetAlpha(1) end
end

function DQuestFrame_OnUpdate(elapsed)
    if DQuestPendingHide then
        DQuestHideTimer = DQuestHideTimer - (elapsed or 0)
        if DQuestHideTimer <= 0 then
            DQuestPendingHide = false
            DQuestHideTimer = 0
            HideUIPanel(DQuestFrame)
        end
    end
end

local QUESTCOLORS = {
    DarkBrown = {1, 1, 1},
    LightBrown = {1, 1, 1},
    Ivory = {1, 1, 1},
    TitleBrown = {0.99,0.83,0.07}
};

local function IDUICamIn()
    if LayoutConfig.IfCameraMode == 1 and SetView then SetView(2) end
end

local function IDUICamOut()
    if LayoutConfig.IfCameraMode == 1 and SetView then SetView(5) end
end

local function IDUISetTexture(button, path)
    local ButtonIcon = getglobal(button)
    if ButtonIcon then
        ButtonIcon:SetTexture(path)
    end
end

local function SetButtonTexture()
    if LayoutConfig.IfButtonShow == 0 then
        IDUISetTexture("DQuestFrameCancelButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\esc.tga")
        IDUISetTexture("DQuestFrameDeclineButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\esc.tga")
        IDUISetTexture("DQuestFrameGreetingGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\esc.tga")
        IDUISetTexture("DQuestFrameGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\esc.tga")
        IDUISetTexture("DQuestFrameCompleteQuestButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\space.tga")
        IDUISetTexture("DQuestFrameAcceptButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\space.tga")
        IDUISetTexture("DQuestFrameCompleteButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\space.tga")
    elseif LayoutConfig.IfXBOXButton == 1 then
        IDUISetTexture("DQuestFrameCancelButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\esc.tga")
        IDUISetTexture("DQuestFrameDeclineButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\esc.tga")
        IDUISetTexture("DQuestFrameGreetingGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\esc.tga")
        IDUISetTexture("DQuestFrameGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\esc.tga")
        IDUISetTexture("DQuestFrameCompleteQuestButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\space.tga")
        IDUISetTexture("DQuestFrameAcceptButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\space.tga")
        IDUISetTexture("DQuestFrameCompleteButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\space.tga")
    elseif LayoutConfig.IfXBOXButton == 0 then
        IDUISetTexture("DQuestFrameCancelButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\esc.tga")
        IDUISetTexture("DQuestFrameDeclineButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\esc.tga")
        IDUISetTexture("DQuestFrameGreetingGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\esc.tga")
        IDUISetTexture("DQuestFrameGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\esc.tga")
        IDUISetTexture("DQuestFrameCompleteQuestButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\space.tga")
        IDUISetTexture("DQuestFrameAcceptButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\space.tga")
        IDUISetTexture("DQuestFrameCompleteButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\space.tga")
    end
end

local HiddenFrames = {}
local VOFrames = {}

local function ShouldKeepFrame(name)
    if name == "WorldFrame" or name == "UIErrorsFrame" or name == "GameTooltip" then return true end
    return name and (
        string.find(name, "^DQuest") or
        string.find(name, "^DGossip") or
        string.find(name, "^DMoneyFrame") or
        string.find(name, "^DUI") or
        string.find(name, "pfChat") or
        name == "QuestFrame" or
        -- FIX: onay pencereleri (grup daveti, diriltme ...) cevap bekler; gizlenmez (gossip.frame.lua ile aynı)
        string.find(name, "^StaticPopup%d")
    )
end

-- FIX: Durumu oyun tarafından yönetilen çerçeveleri körlemesine geri gösterme
-- (diyalog sonrası boş hedef çerçevesi / açık kalmış açılır menü).
local function CanRestoreFrame(frame)
    if not frame or not frame.Show then return false end
    if frame == GameTooltip then return false end
    if frame == TargetFrame and not UnitExists("target") then return false end
    -- FIX: evcil hayvan konuşma sırasında gittiyse (kafese kondu, öldü, gönderildi) boş çerçeve geri gelmesin
    if frame == PetFrame and not UnitExists("pet") then return false end
    -- FIX (18 Dec): süreli görev konuşmada teslim edildiyse "Quest Timers" çerçevesi boş geri gelmesin
    -- (oyun onu kapatmıştı; süre kalmayınca kendini bir daha güncellemiyor)
    if frame == QuestTimerFrame and not (GetQuestTimers and GetQuestTimers()) then return false end
    local name = frame.GetName and frame:GetName()
    if name and string.find(name, "^DropDownList") then return false end
    return true
end

-- FIX: VoiceOver çerçevesinin asıl alfa değeri çerçevenin kendisinde saklanır (gossip.frame.lua ile
-- aynı alan). Eskiden gossip -> görev geçişinde alfa=0 "asıl değer" diye kaydedilip geri yükleniyor ve
-- VoiceOverFrame /reload'a kadar görünmez kalıyordu.
local function RestoreVoiceOverFrame(data)
    local frame = data and data.frame
    if frame and frame.SetAlpha then
        local alpha = frame.iduiSavedAlpha or data.alpha or 1
        frame.iduiSavedAlpha = nil
        frame:SetAlpha(alpha)
    end
end

function HideAllFramesExceptDQuest()
    HiddenFrames = {}
    VOFrames = {}
    if QuestFrameCloseButton then QuestFrameCloseButton:Hide() end
    local children = { UIParent:GetChildren() }
    for _, frame in ipairs(children) do
        local name = frame:GetName()
        if frame:IsVisible() and not ShouldKeepFrame(name) then
            if name and string.find(name, "VoiceOver") then
                if frame.iduiSavedAlpha == nil then
                    frame.iduiSavedAlpha = frame:GetAlpha()
                end
                table.insert(VOFrames, {frame = frame, alpha = frame.iduiSavedAlpha})
                frame:SetAlpha(0)
            else
                frame:Hide()
                table.insert(HiddenFrames, frame)
            end
        end
    end

    local extraTextures = {
        PlayerRestIcon, PlayerRestGlow, PlayerAttackIcon, PlayerAttackGlow,
        PlayerStatusGlow, PlayerLeaderIcon, PlayerMasterIcon, PlayerPVPIcon
    }
    for _, tex in ipairs(extraTextures) do
        if tex and tex:IsVisible() then
            tex:Hide()
            table.insert(HiddenFrames, tex)
        end
    end
end

function RestoreHiddenFrames()
    for _, frame in ipairs(HiddenFrames) do
        if CanRestoreFrame(frame) then
            frame:Show()
        end
    end
    for _, frame in ipairs(GossipHiddenFrames or {}) do
        if CanRestoreFrame(frame) then
            frame:Show()
        end
    end
    for _, data in ipairs(VOFrames) do
        RestoreVoiceOverFrame(data)
    end
    for _, data in ipairs(GossipVOFrames or {}) do
        RestoreVoiceOverFrame(data)
    end
    GossipHiddenFrames = {}
    HiddenFrames = {}
    VOFrames = {}
    if GossipVOFrames then GossipVOFrames = {} end
end

-- Genel fonksiyon (InnkeeperRumors da SetFontColor(button, "TitleBrown") ile çağırıyor).
-- FIX: nil nesne / bilinmeyen renk anahtarında hata vermez. Boyut verilmezse oyuncunun /idui yazı
-- boyutu kullanılır (eskiden ilk görev penceresi açılana kadar gossip düğmeleri hep 19 punto kalıyordu).
function SetFontColor(fontObject, key, size)
    if not fontObject then return end
    local color = QUESTCOLORS[key] or QUESTCOLORS.LightBrown;
    if fontObject.SetTextColor then
        fontObject:SetTextColor(color[1], color[2], color[3]);
    end
    local fontSize = size or (ImmersiveUIDB and ImmersiveUIDB.FontSize) or LayoutConfig.FontSize or 19
    if fontObject.SetFont then
        fontObject:SetFont("Fonts\\FRIZQT__.TTF", math.floor(fontSize), "OUTLINE");
    end
end

function DQuest_SetTextAndFadeIn(fontString, text)
    if not fontString then return end
    fontString:SetAlpha(1);
    fontString:SetText(text or "");
end

function DQuest_SetFormattedTitle(frameText, rawTitle)
    if not frameText or not rawTitle then return end
    local cleanTitle = string.gsub(rawTitle, "^%[[^%]]*%]%s*", "")
    local cachedLevel = IDUI_QuestLevelCache and IDUI_QuestLevelCache[cleanTitle]
    local logLvl = 0

    if not cachedLevel or cachedLevel <= 0 then
        for j = 1, GetNumQuestLogEntries() do
            local logTitle, logLevel, _, isHeader = GetQuestLogTitle(j)
            if logTitle and not isHeader then
                local cleanLogTitle = string.gsub(logTitle, "^%[[^%]]*%]%s*", "")
                if cleanLogTitle == cleanTitle and logLevel and logLevel > 0 then
                    logLvl = logLevel
                    break
                end
            end
        end
    end

    if cachedLevel and cachedLevel > 0 then
        frameText:SetText("[" .. cachedLevel .. "] " .. cleanTitle)
    elseif logLvl > 0 then
        frameText:SetText("[" .. logLvl .. "] " .. cleanTitle)
    else
        frameText:SetText(cleanTitle)
    end
end

local function utf8_charbytes(s, i)
    local c = string.byte(s, i)
    if not c then return 0 end
    if c > 240 then return 4
    elseif c > 225 then return 3
    elseif c > 192 then return 2
    else return 1 end
end

local function utf8_len(s)
    if not s then return 0 end
    local i = 1
    local cnt = 0
    local slen = string.len(s)
    while i <= slen do
        local b = utf8_charbytes(s, i)
        if b == 0 then break end
        i = i + b
        cnt = cnt + 1
    end
    return cnt
end

local function utf8_sub(s, n)
    if not s or n <= 0 then return "" end
    local i = 1
    local cnt = 0
    local last = 0
    local slen = string.len(s)
    while i <= slen and cnt < n do
        local b = utf8_charbytes(s, i)
        if b == 0 then break end
        i = i + b
        cnt = cnt + 1
        last = i - 1
    end
    return string.sub(s, 1, last)
end

-- Letterbox bands. They slide in and out (0.25 s) and are 18% of the screen, the same as
-- Cinematic Travel's flight bands and ZoneIntro's. gossip.frame.lua and quest.frame.lua both
-- define these two functions with the same body; the state lives in IDUI_BlackBarSlide.
local function IDUIBarSlider()
    local S = IDUI_BlackBarSlide
    if type(S) ~= "table" then
        S = { cur = 0, goal = 0 }
        IDUI_BlackBarSlide = S
    end
    if not S.frame then
        S.frame = CreateFrame("Frame")
        S.frame:Hide()
        S.frame:SetScript("OnUpdate", function()
            local full = (GetScreenHeight() or 768) * 0.18
            local target = S.goal * full
            local step = full / 0.25 * (arg1 or 0)
            if S.cur < target then
                S.cur = math.min(target, S.cur + step)
            else
                S.cur = math.max(target, S.cur - step)
            end
            if DQuestTopBlackBar then DQuestTopBlackBar:SetHeight(S.cur + 10) end
            if DQuestBottomBlackBar then DQuestBottomBlackBar:SetHeight(S.cur + 10) end
            if S.cur == target then
                this:Hide()
                if S.cur <= 0 then
                    if DQuestTopBlackBar then DQuestTopBlackBar:Hide() end
                    if DQuestBottomBlackBar then DQuestBottomBlackBar:Hide() end
                end
            end
        end)
    end
    return S
end

function ShowBlackBars()
    local screenWidth = GetScreenWidth() or 1024;

    if not DQuestTopBlackBar then
        DQuestTopBlackBar = CreateFrame("Frame", nil, UIParent);
        DQuestTopBlackBar:SetFrameStrata("HIGH");
        DQuestTopBlackBar:SetBackdrop({ bgFile = "Interface\\Addons\\ImmersiveDialogUI\\src\\assets\\art\\parchment\\BlackBar" });
        DQuestTopBlackBar:SetBackdropColor(0, 0, 0, 1);
        DQuestTopBlackBar:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -5, 5);
    end
    if not DQuestBottomBlackBar then
        DQuestBottomBlackBar = CreateFrame("Frame", nil, UIParent);
        DQuestBottomBlackBar:SetFrameStrata("HIGH");
        DQuestBottomBlackBar:SetBackdrop({ bgFile = "Interface\\Addons\\ImmersiveDialogUI\\src\\assets\\art\\parchment\\BlackBar" });
        DQuestBottomBlackBar:SetBackdropColor(0, 0, 0, 1);
        DQuestBottomBlackBar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", -5, -5);
    end
    DQuestTopBlackBar:SetWidth(screenWidth+10);
    DQuestBottomBlackBar:SetWidth(screenWidth+10);
    local S = IDUIBarSlider()
    if S.cur <= 0 then
        DQuestTopBlackBar:SetHeight(10);
        DQuestBottomBlackBar:SetHeight(10);
    end
    DQuestTopBlackBar:Show();
    DQuestBottomBlackBar:Show();
    if S.goal ~= 1 then
        S.goal = 1
        S.frame:Show()
    end
end

function HideBlackBars()
    local S = IDUIBarSlider()
    if S.goal ~= 0 then
        S.goal = 0
        S.frame:Show()
    end
end

local function KillPortrait()
    if QuestFramePortrait then
        QuestFramePortrait:Hide()
        QuestFramePortrait.SetTexture = function() end
    end
    if DQuestFramePortrait then
        DQuestFramePortrait:Hide()
        DQuestFramePortrait.SetTexture = function() end
    end
end

local function PositionBelow(frameToPosition, anchorFrame, xOffset, yOffset, width)
    if not frameToPosition or not anchorFrame then return anchorFrame end
    frameToPosition:ClearAllPoints()
    frameToPosition:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", xOffset, yOffset)
    if width and frameToPosition.SetWidth then
        frameToPosition:SetWidth(width)
    end
    frameToPosition:Show()
    return frameToPosition
end

local function FixParents()
    if layoutApplied["ParentsFixed"] then return end

    local detail = DQuestFrameDetailPanel
    local df = {"DQuestDetailObjectiveTitleText", "DQuestObjectiveText", "DQuestDetailRewardTitleText", "DQuestDetailItemChooseText", "DQuestDetailItemReceiveText", "DQuestDetailSpellLearnText", "DQuestDetailMoneyFrame"}
    for _, n in ipairs(df) do local f = getglobal(n) if f then f:SetParent(detail) end end
    for i=1, 10 do local f = getglobal("DQuestDetailItem"..i) if f then f:SetParent(detail) end end

    local reward = DQuestFrameRewardPanel
    local rf = {"DQuestRewardRewardTitleText", "DQuestRewardItemChooseText", "DQuestRewardItemReceiveText", "DQuestRewardSpellLearnText", "DQuestRewardMoneyFrame", "DQuestRewardItemHighlight"}
    for _, n in ipairs(rf) do local f = getglobal(n) if f then f:SetParent(reward) end end
    for i=1, 10 do local f = getglobal("DQuestRewardItem"..i) if f then f:SetParent(reward) end end

    local progress = DQuestFrameProgressPanel
    local pf = {"DQuestProgressRequiredItemsText", "DQuestProgressRequiredMoneyText", "DQuestProgressRequiredMoneyFrame"}
    for _, n in ipairs(pf) do local f = getglobal(n) if f then f:SetParent(progress) end end
    for i=1, 6 do local f = getglobal("DQuestProgressItem"..i) if f then f:SetParent(progress) end end

    local greeting = DQuestFrameGreetingPanel
    local gf = {"DCurrentQuestsText", "DAvailableQuestsText"}
    for _, n in ipairs(gf) do local f = getglobal(n) if f then f:SetParent(greeting) end end
    for i=1, 32 do local f = getglobal("DQuestTitleButton"..i) if f then f:SetParent(greeting) end end

    layoutApplied["ParentsFixed"] = true
end

function ClearAllQuestItems()
    local states = {"DQuestDetail", "DQuestReward"}
    for _, state in ipairs(states) do
        for i = 1, MAX_NUM_ITEMS do
            local item = getglobal(state .. "Item" .. i)
            if item then item:Hide() end
        end
        local moneyFrame = getglobal(state .. "MoneyFrame")
        if moneyFrame then moneyFrame:Hide() end
    end
    for i = 1, MAX_REQUIRED_ITEMS do
        local pItem = getglobal("DQuestProgressItem" .. i)
        if pItem then pItem:Hide() end
    end
    if DQuestProgressRequiredMoneyFrame then DQuestProgressRequiredMoneyFrame:Hide() end
    if DQuestRewardItemHighlight then DQuestRewardItemHighlight:Hide() end
end

function DQuestFrame_OnLoad()
    this:RegisterEvent("QUEST_GREETING");
    this:RegisterEvent("QUEST_DETAIL");
    this:RegisterEvent("QUEST_PROGRESS");
    this:RegisterEvent("QUEST_COMPLETE");
    this:RegisterEvent("QUEST_FINISHED");
    this:RegisterEvent("QUEST_ITEM_UPDATE");
    SetFontColor(DQuestFrameDeclineButtonText,"LightBrown");
    SetFontColor(DQuestFrameGreetingGoodbyeButtonText,"LightBrown");
    SetFontColor(DQuestFrameAcceptButton,"LightBrown");
    SetFontColor(DQuestFrameCancelButtonText,"LightBrown");
    SetFontColor(DQuestFrameCompleteQuestButtonText,"LightBrown");
    SetFontColor(DQuestFrameNpcNameText, "TitleBrown");
    SetFontColor(DQuestFrameGoodbyeButtonText, "LightBrown");
    SetFontColor(DQuestFrameCompleteButtonText, "LightBrown");
    SetFontColor(DQuestRewardRewardTitleText, "TitleBrown");
    KillPortrait();
end

function HideDefaultFrames()
    if QuestFrameGreetingPanel then QuestFrameGreetingPanel:Hide() end
    if QuestFrameDetailPanel then QuestFrameDetailPanel:Hide() end
    if QuestFrameProgressPanel then QuestFrameProgressPanel:Hide() end
    if QuestFrameRewardPanel then QuestFrameRewardPanel:Hide() end
    if QuestNpcNameFrame then QuestNpcNameFrame:Hide() end
    if QuestFrame then
        QuestFrame:SetAlpha(0)
        QuestFrame:EnableMouse(false)
    end
    if GossipFrame then
        GossipFrame:SetAlpha(0)
        GossipFrame:EnableMouse(false)
    end
end

function DQuestFrame_OnEvent(event)
    if (event == "QUEST_FINISHED") then
        -- FIX: Anında gizlemek yerine gecikmeli gizle.
        -- Geçiş eventi (QUEST_DETAIL vb.) bu süre içinde gelirse iptal edilir → flicker yok.
        DQuest_ScheduleHide()
        return;
    end
    if ((event == "QUEST_ITEM_UPDATE") and not DQuestFrame:IsVisible()) then
        return;
    end

    -- YENİ: Yeni bir panel açılıyorsa bekleyen gizlemeyi iptal et
    if (event == "QUEST_GREETING" or event == "QUEST_DETAIL" or
        event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE") then
        DQuest_CancelHide()
    end

    HideDefaultFrames();
    ShowUIPanel(DQuestFrame);
    if (not DQuestFrame:IsVisible()) then
        -- FIX: arayüz gizliyken (Alt+Z) pencere "açık ama görünmez" kalıyor, gecikmeli kapanma da işlemiyordu
        -- (OnUpdate çalışmaz). Arayüz geri gelince eski sayfa bantlarla bir an açılıp kapanıyor, kamera 2. ve
        -- 5. görünüme atlıyordu. Pencere hemen kapatılır.
        DQuest_CancelHide()
        DQuestFrame:Hide()
        CloseQuest();
        return;
    end
    if (event == "QUEST_GREETING") then
        DQuestFrameGreetingPanel:Show();
    elseif (event == "QUEST_DETAIL") then
        DQuestFrameDetailPanel:Show();
    elseif (event == "QUEST_PROGRESS") then
        DQuestFrameProgressPanel:Show();
    elseif (event == "QUEST_COMPLETE") then
        DQuestFrameRewardPanel:Show();
    elseif (event == "QUEST_ITEM_UPDATE") then
        if (DQuestFrameDetailPanel:IsVisible()) then
            DQuestFrameItems_Update("DQuestDetail", DQuestObjectiveText);
        elseif (DQuestFrameProgressPanel:IsVisible()) then
            DQuestFrameProgressItems_Update();
        elseif (DQuestFrameRewardPanel:IsVisible()) then
            DQuestFrameItems_Update("DQuestReward", DQuestRewardRewardTitleText);
        end
    end
    -- FIX: VoiceOver bu sayfanın sesini başlatıp çerçevesini şimdi gösterdiyse saydamlaştır (gossip.frame.lua)
    if IDUI_DimVoiceOverLater then IDUI_DimVoiceOverLater() end
end

function DQuestFrameRewardPanel_OnShow()
    ClearAllQuestItems()
    UpdateSettings()
    local sw, sh = GetScreenWidth(), GetScreenHeight()
    local textWidth = sw * LayoutConfig.TextWidthPct
    local barHeight = sh * 0.18

    DQuestFrameNpcNameText:ClearAllPoints()
    DQuestFrameNpcNameText:SetPoint("TOP", UIParent, "BOTTOM", 0, barHeight - 5)

    DQuestRewardScrollFrame:SetWidth(textWidth)
    DQuestRewardScrollFrame:SetHeight(barHeight - 35)
    DQuestRewardScrollFrame:ClearAllPoints()
    DQuestRewardScrollFrame:SetPoint("TOP", DQuestFrameNpcNameText, "BOTTOM", 0, -10)
    
    DQuestRewardScrollFrame:EnableMouse(false)
    DQuestRewardScrollChildFrame:EnableMouse(false)

    DQuestRewardScrollChildFrame:SetWidth(textWidth)
    DQuestRewardScrollChildFrame:SetHeight(barHeight - 35)

    DQuestRewardText:SetWidth(textWidth)
    DQuestRewardText:ClearAllPoints()
    DQuestRewardText:SetPoint("TOPLEFT", DQuestRewardScrollChildFrame, "TOPLEFT", 0, 0)
    DQuestRewardText:SetJustifyV("TOP")

    DQuestFrameCancelButton:ClearAllPoints()
    DQuestFrameCancelButton:SetPoint("CENTER", UIParent, "RIGHT", LayoutConfig.RightColumnXOffset, LayoutConfig.RightColumnYOffset)
    DQuestFrameCompleteQuestButton:ClearAllPoints()
    DQuestFrameCompleteQuestButton:SetPoint("TOPLEFT", DQuestFrameCancelButton, "TOPLEFT", 0, LayoutConfig.AcceptButtonYOffset)

    DQuestFrameDetailPanel:Hide();
    DQuestFrameGreetingPanel:Hide();
    DQuestFrameProgressPanel:Hide();

    DQuest_SetFormattedTitle(DQuestFrameNpcNameText, GetTitleText())

    local fullRewardText = GetRewardText() or "";
    DRewardTextChunks = SplitQuestTextToChunks(fullRewardText);
    if (table.getn(DRewardTextChunks) == 0) then DRewardTextChunks = { fullRewardText }; end

    DRewardCurrentChunkIndex = 1;
    DRewardTextFullyDisplayed = true
    DQuest_SetTextAndFadeIn(DQuestRewardText, DRewardTextChunks[DRewardCurrentChunkIndex] or "");

    SetFontColor(DQuestFrameNpcNameText, "TitleBrown");
    SetFontColor(DQuestRewardTitleText, "TitleBrown", LayoutConfig.FontSize * 1.15);
    SetFontColor(DQuestRewardText, "DarkBrown");

    local ancillaryWidth = sw * LayoutConfig.RightColumnWidthPct
    DQuestRewardRewardTitleText:SetWidth(ancillaryWidth)
    local lastAnchor = PositionBelow(DQuestRewardRewardTitleText, DQuestFrameCancelButton, 0, LayoutConfig.AncillaryInitialYOffset, ancillaryWidth)

    DQuestRewardItemChooseText:Hide()
    DQuestRewardItemReceiveText:Hide()
    DQuestRewardSpellLearnText:Hide()
    DQuestRewardMoneyFrame:Hide()

    DQuestFrameCancelButton:SetFrameLevel(DQuestFrameRewardPanel:GetFrameLevel() + 100)
    DQuestFrameCompleteQuestButton:SetFrameLevel(DQuestFrameRewardPanel:GetFrameLevel() + 100)

    DQuestFrameItems_Update("DQuestReward", lastAnchor)

    DQuestRewardScrollChildFrame:SetAlpha(1);
    DQuestRewardScrollChildFrame:Show();
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestRewardCancelButton_OnClick()
    DeclineQuest()
    DQuest_ScheduleHide()
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestRewardCompleteButton_OnClick()
    if (DQuestFrameRewardPanel.itemChoice == 0 and GetNumQuestChoices() > 0) then
        QuestChooseRewardError();
    else
        GetQuestReward(DQuestFrameRewardPanel.itemChoice);
        DQuest_ScheduleHide(DQUEST_WAIT_SERVER)   -- devam görevi ya da NPC menüsü gelebilir
    end
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestProgressCompleteButton_OnClick()
    CompleteQuest()
    DQuest_ScheduleHide(DQUEST_WAIT_SERVER)   -- ödül sayfası sunucudan gelecek
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestGoodbyeButton_OnClick()
    DeclineQuest()
    DQuest_ScheduleHide()
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestGreetingGoodbyeButton_OnClick()
    CloseQuest()
    DQuest_ScheduleHide()
end

function DQuestItem_OnClick()
    if (IsControlKeyDown()) then
        if (this.rewardType ~= "spell") then DressUpItemLink(GetQuestItemLink(this.type, this:GetID())); end
    elseif (IsShiftKeyDown()) then
        if (ChatFrameEditBox:IsVisible() and this.rewardType ~= "spell") then ChatFrameEditBox:Insert(GetQuestItemLink(this.type, this:GetID())); end
    end
end

function DQuestRewardItem_OnClick()
    if (IsControlKeyDown()) then
        if (this.rewardType ~= "spell") then DressUpItemLink(GetQuestItemLink(this.type, this:GetID())); end
    elseif (IsShiftKeyDown()) then
        if (ChatFrameEditBox:IsVisible()) then ChatFrameEditBox:Insert(GetQuestItemLink(this.type, this:GetID())); end
    elseif (this.type == "choice") then
        if DQuestRewardItemHighlight then
            DQuestRewardItemHighlight:SetFrameLevel(this:GetFrameLevel() - 1)
            DQuestRewardItemHighlight:SetPoint("TOPLEFT", this, "TOPLEFT", -2, 5)
            
            local nameText = getglobal(this:GetName() .. "Name")
            local targetWidth = 260
            if nameText and nameText:GetStringWidth() then
                targetWidth = nameText:GetStringWidth() + 60
            end
            
            DQuestRewardItemHighlight:SetWidth(targetWidth)
            
            -- 17 Dec: as wide as the hover highlight (the button's own, set in OnEnter with the same
            -- width); 10 narrower before, so a picked reward under the mouse showed two boxes
            local highlightTex = DQuestRewardItemHighlight:GetRegions()
            if highlightTex then
                highlightTex:SetWidth(targetWidth)
            end
            
            DQuestRewardItemHighlight:Show()
        end
        
        local choiceID = this:GetID()
        if not choiceID or choiceID == 0 then 
            choiceID = this:GetParent():GetID() or 1
        end
        DQuestFrameRewardPanel.itemChoice = choiceID;
    end
end

function DQuestFrameProgressPanel_OnShow()
    ClearAllQuestItems()
    UpdateSettings()
    local sw, sh = GetScreenWidth(), GetScreenHeight()
    local textWidth = sw * LayoutConfig.TextWidthPct
    local barHeight = sh * 0.18

    DQuestFrameNpcNameText:ClearAllPoints()
    DQuestFrameNpcNameText:SetPoint("TOP", UIParent, "BOTTOM", 0, barHeight - 5)

    DQuestProgressScrollFrame:SetWidth(textWidth)
    DQuestProgressScrollFrame:SetHeight(barHeight - 35)
    DQuestProgressScrollFrame:ClearAllPoints()
    DQuestProgressScrollFrame:SetPoint("TOP", DQuestFrameNpcNameText, "BOTTOM", 0, -10)

    DQuestProgressScrollChildFrame:SetWidth(textWidth)
    DQuestProgressScrollChildFrame:SetHeight(barHeight - 35)

    DQuestProgressText:SetWidth(textWidth)
    DQuestProgressText:ClearAllPoints()
    DQuestProgressText:SetPoint("TOPLEFT", DQuestProgressScrollChildFrame, "TOPLEFT", 0, 0)
    DQuestProgressText:SetJustifyV("TOP")

    DQuestFrameGoodbyeButton:ClearAllPoints()
    DQuestFrameGoodbyeButton:SetPoint("CENTER", UIParent, "RIGHT", LayoutConfig.RightColumnXOffset, LayoutConfig.RightColumnYOffset)
    DQuestFrameCompleteButton:ClearAllPoints()
    DQuestFrameCompleteButton:SetPoint("TOPLEFT", DQuestFrameGoodbyeButton, "TOPLEFT", 0, LayoutConfig.AcceptButtonYOffset)

    DQuestFrameGoodbyeButton:SetFrameLevel(DQuestFrameProgressPanel:GetFrameLevel() + 100)
    DQuestFrameCompleteButton:SetFrameLevel(DQuestFrameProgressPanel:GetFrameLevel() + 100)

    DQuestFrameRewardPanel:Hide();
    DQuestFrameDetailPanel:Hide();
    DQuestFrameGreetingPanel:Hide();

    DQuest_SetFormattedTitle(DQuestFrameNpcNameText, GetTitleText())

    local fullProgressText = GetProgressText() or "";
    DProgressTextChunks = SplitQuestTextToChunks(fullProgressText);
    if (table.getn(DProgressTextChunks) == 0) then DProgressTextChunks = { fullProgressText }; end

    DProgressCurrentChunkIndex = 1;
    DProgressTextFullyDisplayed = true
    DQuest_SetTextAndFadeIn(DQuestProgressText, DProgressTextChunks[DProgressCurrentChunkIndex] or "");

    SetFontColor(DQuestFrameNpcNameText, "TitleBrown");
    SetFontColor(DQuestProgressText, "DarkBrown");
    SetFontColor(DQuestProgressRequiredItemsText, "TitleBrown", LayoutConfig.FontSize * 1.15);

    if (IsQuestCompletable()) then DQuestFrameCompleteButton:Enable(); else DQuestFrameCompleteButton:Disable(); end
    DQuestFrameProgressItems_Update();

    DQuestProgressScrollChildFrame:SetAlpha(1);
    DQuestProgressScrollChildFrame:Show();
end

function DQuestFrameProgressItems_Update()
    local numRequiredItems = GetNumQuestItems();
    local lastAnchor = DQuestFrameGoodbyeButton
    local sw = GetScreenWidth()
    local ancillaryWidth = sw * LayoutConfig.RightColumnWidthPct

    DQuestProgressRequiredItemsText:SetWidth(ancillaryWidth)
    DQuestProgressRequiredMoneyText:SetWidth(ancillaryWidth)

    if (numRequiredItems > 0 or GetQuestMoneyToGet() > 0) then
        lastAnchor = PositionBelow(DQuestProgressRequiredItemsText, lastAnchor, 0, LayoutConfig.AncillaryInitialYOffset)

        if (GetQuestMoneyToGet() > 0) then
            MoneyFrame_Update("DQuestProgressRequiredMoneyFrame", GetQuestMoneyToGet());
            if (GetQuestMoneyToGet() > GetMoney()) then
                SetFontColor(DQuestProgressRequiredMoneyText, "DarkBrown", LayoutConfig.FontSize * 1.05);
                SetMoneyFrameColor("DQuestProgressRequiredMoneyFrame", 1, 1, 1);
            else
                SetFontColor(DQuestProgressRequiredMoneyText, "DarkBrown", LayoutConfig.FontSize * 1.05);
                SetMoneyFrameColor("DQuestProgressRequiredMoneyFrame", 1.0, 1.0, 1.0);
            end
            lastAnchor = PositionBelow(DQuestProgressRequiredMoneyText, lastAnchor, 0, LayoutConfig.AncillarySpacing)
            DQuestProgressRequiredMoneyFrame:ClearAllPoints()
            DQuestProgressRequiredMoneyFrame:SetPoint("LEFT", DQuestProgressRequiredMoneyText, "RIGHT", 10, 0)
            DQuestProgressRequiredMoneyFrame:Show()
        else
            DQuestProgressRequiredMoneyText:Hide();
            DQuestProgressRequiredMoneyFrame:Hide();
        end

        local questItemName = "DQuestProgressItem";
        local itemAnchor = lastAnchor

        for i = 1, numRequiredItems, 1 do
            local item = getglobal(questItemName .. i);
            item.type = "required";
            local name, texture, numItems = GetQuestItemInfo(item.type, i);
            SetItemButtonCount(item, numItems);
            SetItemButtonTexture(item, texture);

            item:ClearAllPoints()

            if i == 1 then
                item:SetPoint("TOPLEFT", itemAnchor, "BOTTOMLEFT", 0, LayoutConfig.AncillarySpacing);
            else
                item:SetPoint("TOPLEFT", itemAnchor, "BOTTOMLEFT", 0, LayoutConfig.ItemGridRowSpacing - 5);
            end

            itemAnchor = item
            item:Show();

            local nameText = getglobal(questItemName .. i .. "Name");
            if nameText then
                nameText:SetWidth(250);
                nameText:SetText(name);
                SetFontColor(nameText, "LightBrown", LayoutConfig.FontSize - 1);
            end

            local nameFrame = getglobal(questItemName .. i .. "NameFrame");
            if nameFrame then nameFrame:Hide(); end
        end
        for i = numRequiredItems + 1, MAX_REQUIRED_ITEMS, 1 do getglobal(questItemName .. i):Hide() end

    else
        DQuestProgressRequiredItemsText:Hide();
        DQuestProgressRequiredMoneyText:Hide();
        DQuestProgressRequiredMoneyFrame:Hide();
        for i = 1, MAX_REQUIRED_ITEMS, 1 do getglobal("DQuestProgressItem"..i):Hide() end
    end
end

function DQuestFrameGreetingPanel_OnShow()
    ClearAllQuestItems()
    UpdateSettings()
    local sw, sh = GetScreenWidth(), GetScreenHeight()
    local textWidth = sw * LayoutConfig.TextWidthPct
    local barHeight = sh * 0.18

    DQuestFrameNpcNameText:ClearAllPoints()
    DQuestFrameNpcNameText:SetPoint("TOP", UIParent, "BOTTOM", 0, barHeight - 5)

    DQuestGreetingScrollFrame:SetWidth(textWidth)
    DQuestGreetingScrollFrame:SetHeight(barHeight - 35)
    DQuestGreetingScrollFrame:ClearAllPoints()
    DQuestGreetingScrollFrame:SetPoint("TOP", DQuestFrameNpcNameText, "BOTTOM", 0, -10)

    DQuestGreetingScrollChildFrame:SetWidth(textWidth)
    DQuestGreetingScrollChildFrame:SetHeight(barHeight - 35)

    DGreetingText:SetWidth(textWidth)
    DGreetingText:ClearAllPoints()
    DGreetingText:SetPoint("TOPLEFT", DQuestGreetingScrollChildFrame, "TOPLEFT", 0, 0)
    DGreetingText:SetJustifyV("TOP")

    DQuestFrameGreetingGoodbyeButton:ClearAllPoints()
    DQuestFrameGreetingGoodbyeButton:SetPoint("CENTER", UIParent, "RIGHT", LayoutConfig.RightColumnXOffset, LayoutConfig.RightColumnYOffset)

    DQuestFrameGreetingGoodbyeButton:SetFrameLevel(DQuestFrameGreetingPanel:GetFrameLevel() + 100)

    DQuestFrameRewardPanel:Hide();
    DQuestFrameProgressPanel:Hide();
    DQuestFrameDetailPanel:Hide();

    local fullGreetingText = GetGreetingText() or "";
    DGreetingTextChunks = SplitQuestTextToChunks(fullGreetingText);
    if (table.getn(DGreetingTextChunks) == 0) then DGreetingTextChunks = { fullGreetingText }; end

    DGreetingCurrentChunkIndex = 1;
    DGreetingTextFullyDisplayed = true
    DQuest_SetTextAndFadeIn(DGreetingText, DGreetingTextChunks[DGreetingCurrentChunkIndex] or "");

    SetFontColor(DGreetingText, "DarkBrown");
    SetFontColor(DCurrentQuestsText, "TitleBrown", LayoutConfig.FontSize * 1.15);
    SetFontColor(DAvailableQuestsText, "TitleBrown", LayoutConfig.FontSize * 1.15);
    DGreetingText:SetFont("Fonts\\FRIZQT__.TTF", LayoutConfig.FontSize, "OUTLINE")

    local numActiveQuests = GetNumActiveQuests();
    local numAvailableQuests = GetNumAvailableQuests();
    local buttonIndex = 1;
    local ancillaryWidth = sw * LayoutConfig.RightColumnWidthPct
    local lastAnchor = DQuestFrameGreetingGoodbyeButton

    local highlightColor = QUESTCOLORS["TitleBrown"]
    local normalColor = QUESTCOLORS["LightBrown"]

    DCurrentQuestsText:SetWidth(ancillaryWidth)
    DAvailableQuestsText:SetWidth(ancillaryWidth)

    if (numActiveQuests == 0) then
        DCurrentQuestsText:Hide();
    else
        lastAnchor = PositionBelow(DCurrentQuestsText, lastAnchor, 0, LayoutConfig.AncillaryInitialYOffset, ancillaryWidth)
        for i = 1, numActiveQuests, 1 do
            local questTitleButton = getglobal("DQuestTitleButton" .. buttonIndex);
            local rawTitle = GetActiveTitle(i);
            local cleanTitle = string.gsub(rawTitle, "^%[[^%]]*%]%s*", "")
            local questLevel = GetActiveLevel and GetActiveLevel(i) or 0;

            if not questLevel or tonumber(questLevel) == 0 then
                for j = 1, GetNumQuestLogEntries() do
                    local logTitle, logLevel, _, isHeader = GetQuestLogTitle(j)
                    if logTitle and not isHeader then
                        local cleanLogTitle = string.gsub(logTitle, "^%[[^%]]*%]%s*", "")
                        if cleanLogTitle == cleanTitle and logLevel and logLevel > 0 then
                            questLevel = logLevel
                            break
                        end
                    end
                end
            end

            local displayTitle = cleanTitle
            if questLevel and tonumber(questLevel) and tonumber(questLevel) > 0 then
                IDUI_QuestLevelCache[cleanTitle] = tonumber(questLevel)
                displayTitle = "[" .. questLevel .. "] " .. cleanTitle
            end

            questTitleButton:SetWidth(ancillaryWidth)
            if (buttonIndex <= 9) then questTitleButton:SetText(buttonIndex .. ". " .. displayTitle);
            else questTitleButton:SetText(displayTitle); end
            questTitleButton:SetHeight(questTitleButton:GetTextHeight() + 5)
            questTitleButton:SetID(i);
            questTitleButton.isActive = 1;

            local buttonText = getglobal(questTitleButton:GetName())
            if buttonText then
                SetFontColor(buttonText, "LightBrown", LayoutConfig.FontSize - 1)
                questTitleButton:SetScript("OnEnter", function()
                    buttonText:SetTextColor(highlightColor[1], highlightColor[2], highlightColor[3])
                end)
                questTitleButton:SetScript("OnLeave", function()
                    buttonText:SetTextColor(normalColor[1], normalColor[2], normalColor[3])
                end)
            end

            questTitleButton:Show()
            lastAnchor = PositionBelow(questTitleButton, lastAnchor, 0, LayoutConfig.AncillarySpacing)
            buttonIndex = buttonIndex + 1;
        end
    end

    if (numAvailableQuests == 0) then
        DAvailableQuestsText:Hide();
    else
        local initialOffset = (numActiveQuests > 0) and LayoutConfig.AncillaryInitialYOffset or LayoutConfig.AncillaryInitialYOffset
        lastAnchor = PositionBelow(DAvailableQuestsText, lastAnchor, 0, initialOffset, ancillaryWidth)

        for i = 1, numAvailableQuests, 1 do
            local questTitleButton = getglobal("DQuestTitleButton" .. buttonIndex);
            local rawTitle = GetAvailableTitle(i);
            local cleanTitle = string.gsub(rawTitle, "^%[[^%]]*%]%s*", "")
            local questLevel = GetAvailableLevel and GetAvailableLevel(i) or 0;

            local displayTitle = cleanTitle
            if questLevel and tonumber(questLevel) and tonumber(questLevel) > 0 then
                IDUI_QuestLevelCache[cleanTitle] = tonumber(questLevel)
                displayTitle = "[" .. questLevel .. "] " .. cleanTitle
            end

            questTitleButton:SetWidth(ancillaryWidth)
            if (buttonIndex <= 9) then questTitleButton:SetText(buttonIndex .. ". " .. displayTitle);
            else questTitleButton:SetText(displayTitle); end
            questTitleButton:SetHeight(questTitleButton:GetTextHeight() + 5)
            questTitleButton:SetID(i);
            questTitleButton.isActive = 0;

            local buttonText = getglobal(questTitleButton:GetName())
            if buttonText then
                SetFontColor(buttonText, "LightBrown", LayoutConfig.FontSize - 1)
                questTitleButton:SetScript("OnEnter", function()
                    buttonText:SetTextColor(highlightColor[1], highlightColor[2], highlightColor[3])
                end)
                questTitleButton:SetScript("OnLeave", function()
                    buttonText:SetTextColor(normalColor[1], normalColor[2], normalColor[3])
                end)
            end

            questTitleButton:Show()
            lastAnchor = PositionBelow(questTitleButton, lastAnchor, 0, LayoutConfig.AncillarySpacing)
            buttonIndex = buttonIndex + 1;
        end
    end

    for i = buttonIndex, MAX_NUM_QUESTS, 1 do
        getglobal("DQuestTitleButton" .. i):Hide();
    end

    DQuestGreetingScrollChildFrame:SetAlpha(1);
    DQuestGreetingScrollChildFrame:Show();
end

function DQuestFrameItems_Update(questState, initialAnchor)
    if (DQuestFrameRewardPanel) then DQuestFrameRewardPanel.itemChoice = 0; end
    if (DQuestRewardItemHighlight) then DQuestRewardItemHighlight:Hide(); end

    local numQuestRewards = GetNumQuestRewards();
    local numQuestChoices = GetNumQuestChoices();
    local money = GetRewardMoney();
    local totalRewards = numQuestRewards + numQuestChoices;

    local questItemName = questState .. "Item";
    local lastAnchor = initialAnchor or DQuestFrame;

    if (totalRewards == 0 and money == 0) then
        getglobal(questState .. "RewardTitleText"):Hide();
        return lastAnchor;
    else
        local rewardTitleFrame = getglobal(questState .. "RewardTitleText");
        if (rewardTitleFrame ~= lastAnchor) then
            lastAnchor = PositionBelow(rewardTitleFrame, lastAnchor, 0, LayoutConfig.AncillarySpacing);
        else
            rewardTitleFrame:Show();
        end
        SetFontColor(rewardTitleFrame, "TitleBrown", LayoutConfig.FontSize * 1.15);
        rewardTitleFrame:Show();
    end

    local rewardsCount = 0;

    if (numQuestChoices > 0) then
        local itemChooseText = getglobal(questState .. "ItemChooseText");
        lastAnchor = PositionBelow(itemChooseText, lastAnchor, 0, LayoutConfig.AncillarySpacing)
        SetFontColor(itemChooseText, "DarkBrown", LayoutConfig.FontSize * 1.05);

        local itemAnchor = lastAnchor

        for i = 1, numQuestChoices, 1 do
            local item = getglobal(questItemName .. (rewardsCount + i));
            local name, texture, numItems, quality, isUsable = GetQuestItemInfo("choice", i);
            item:SetID(i); item.type = "choice"; item.rewardType = "item"
            
            item:SetFrameLevel(DQuestFrame:GetFrameLevel() + 100)
            item:EnableMouse(true)

            SetItemButtonCount(item, numItems or 1); SetItemButtonTexture(item, texture);
            if (isUsable) then SetItemButtonTextureVertexColor(item, 1.0, 1.0, 1.0); else SetItemButtonTextureVertexColor(item, 0.9, 0, 0); end

            item:ClearAllPoints()

            if i == 1 then
                item:SetPoint("TOPLEFT", itemAnchor, "BOTTOMLEFT", 0, LayoutConfig.AncillarySpacing);
            else
                item:SetPoint("TOPLEFT", itemAnchor, "BOTTOMLEFT", 0, LayoutConfig.ItemGridRowSpacing - 5);
            end

            itemAnchor = item
            item:Show();

            local nameText = getglobal(item:GetName() .. "Name");
            if nameText then
                nameText:SetWidth(250);
                nameText:SetText(name);
                SetFontColor(nameText, "LightBrown", LayoutConfig.FontSize - 1);
            end
            local nameFrame = getglobal(item:GetName() .. "NameFrame");
            if nameFrame then nameFrame:Hide(); end
        end
        lastAnchor = itemAnchor
        rewardsCount = rewardsCount + numQuestChoices;
    else
        getglobal(questState .. "ItemChooseText"):Hide();
    end

    if (numQuestRewards > 0) then
        local itemReceiveText = getglobal(questState .. "ItemReceiveText");
        lastAnchor = PositionBelow(itemReceiveText, lastAnchor, 0, LayoutConfig.AncillarySpacing)
        SetFontColor(itemReceiveText, "DarkBrown", LayoutConfig.FontSize * 1.05);

        local itemAnchor = lastAnchor

        for i = 1, numQuestRewards, 1 do
            local item = getglobal(questItemName .. (rewardsCount + i));
            local name, texture, numItems, quality, isUsable = GetQuestItemInfo("reward", i);
            item:SetID(i); item.type = "reward"; item.rewardType = "item";
            
            item:SetFrameLevel(DQuestFrame:GetFrameLevel() + 100)
            item:EnableMouse(true)

            SetItemButtonCount(item, numItems or 1);
            SetItemButtonTexture(item, texture);

            item:ClearAllPoints()

            if i == 1 then
                item:SetPoint("TOPLEFT", itemAnchor, "BOTTOMLEFT", 0, LayoutConfig.AncillarySpacing);
            else
                item:SetPoint("TOPLEFT", itemAnchor, "BOTTOMLEFT", 0, LayoutConfig.ItemGridRowSpacing - 5);
            end

            itemAnchor = item
            item:Show();

            local nameText = getglobal(item:GetName() .. "Name");
            if nameText then
                nameText:SetWidth(250);
                nameText:SetText(name);
                SetFontColor(nameText, "LightBrown", LayoutConfig.FontSize - 1);
            end
            local nameFrame = getglobal(item:GetName() .. "NameFrame");
            if nameFrame then nameFrame:Hide(); end
        end
        lastAnchor = itemAnchor
        rewardsCount = rewardsCount + numQuestRewards
    else
        getglobal(questState .. "ItemReceiveText"):Hide();
    end

    for i = rewardsCount + 1, MAX_NUM_ITEMS, 1 do getglobal(questItemName .. i):Hide(); end

    if (money > 0) then
        local moneyFrame = getglobal(questState .. "MoneyFrame")
        lastAnchor = PositionBelow(moneyFrame, lastAnchor, 10, LayoutConfig.AncillarySpacing)
        MoneyFrame_Update(questState .. "MoneyFrame", money);
        moneyFrame:Show()
    else
        getglobal(questState .. "MoneyFrame"):Hide();
    end

    if (questState == "DQuestReward") then
        DQuestFrameCompleteQuestButton:Enable();
        DQuestRewardItemHighlight:Hide();
    end
    return lastAnchor
end

function SplitQuestTextToChunks(text)
    local chunks = {}
    if type(text) ~= "string" or text == "" then return chunks end
    text = string.gsub(text, "[\r\n]", " ")
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    text = string.gsub(text, "%s+", " ")
    table.insert(chunks, text)
    return chunks
end

function DQuestFrameDetailPanel_OnShow()
    ClearAllQuestItems()
    UpdateSettings()
    local sw, sh = GetScreenWidth(), GetScreenHeight()
    local textWidth = sw * LayoutConfig.TextWidthPct
    local barHeight = sh * 0.18

    DQuestFrameNpcNameText:ClearAllPoints()
    DQuestFrameNpcNameText:SetPoint("TOP", UIParent, "BOTTOM", 0, barHeight - 5)

    DQuestDetailScrollFrame:SetWidth(textWidth)
    DQuestDetailScrollFrame:SetHeight(barHeight - 35)
    DQuestDetailScrollFrame:ClearAllPoints()
    DQuestDetailScrollFrame:SetPoint("TOP", DQuestFrameNpcNameText, "BOTTOM", 0, -10)

    DQuestDetailScrollChildFrame:SetWidth(textWidth)
    DQuestDetailScrollChildFrame:SetHeight(barHeight - 35)

    DQuestDescription:SetWidth(textWidth)
    DQuestDescription:ClearAllPoints()
    DQuestDescription:SetPoint("TOPLEFT", DQuestDetailScrollChildFrame, "TOPLEFT", 0, 0)
    DQuestDescription:SetJustifyV("TOP")

    DQuestFrameDeclineButton:ClearAllPoints()
    DQuestFrameDeclineButton:SetPoint("CENTER", UIParent, "RIGHT", LayoutConfig.RightColumnXOffset, LayoutConfig.RightColumnYOffset)
    DQuestFrameAcceptButton:ClearAllPoints()
    DQuestFrameAcceptButton:SetPoint("TOPLEFT", DQuestFrameDeclineButton, "TOPLEFT", 0, LayoutConfig.AcceptButtonYOffset)

    DQuestFrameDeclineButton:SetFrameLevel(DQuestFrameDetailPanel:GetFrameLevel() + 100)
    DQuestFrameAcceptButton:SetFrameLevel(DQuestFrameDetailPanel:GetFrameLevel() + 100)

    DQuestFrameRewardPanel:Hide();
    DQuestFrameProgressPanel:Hide();
    DQuestFrameGreetingPanel:Hide();

    DQuest_SetFormattedTitle(DQuestFrameNpcNameText, GetTitleText())

    local fullText = GetQuestText() or "";
    DQuestTextChunks = SplitQuestTextToChunks(fullText);
    if (table.getn(DQuestTextChunks) == 0) then DQuestTextChunks = { fullText }; end

    DQuestCurrentChunkIndex = 1;
    DQuestTextFullyDisplayed = true;

    DQuest_SetTextAndFadeIn(DQuestDescription, DQuestTextChunks[DQuestCurrentChunkIndex] or "");

    local ancillaryWidth = sw * LayoutConfig.RightColumnWidthPct
    DQuestDetailObjectiveTitleText:SetWidth(ancillaryWidth)
    DQuestObjectiveText:SetWidth(ancillaryWidth)
    DQuestDetailRewardTitleText:SetWidth(ancillaryWidth)
    DQuestDetailItemChooseText:SetWidth(ancillaryWidth)
    DQuestDetailItemReceiveText:SetWidth(ancillaryWidth)
    DQuestDetailSpellLearnText:SetWidth(ancillaryWidth)

    if DQuestTextFullyDisplayed then
        DTextAlphaDependentFrame:SetAlpha(1);
        DTextAlphaDependentFrame:Show();
        DQuestFrameAcceptButton:Enable();
    end

    local lastAnchor = DQuestFrameDeclineButton
    DQuestObjectiveText:SetText(GetObjectiveText());
    SetFontColor(DQuestObjectiveText, "DarkBrown", LayoutConfig.FontSize * 1.05);

    lastAnchor = PositionBelow(DQuestDetailObjectiveTitleText, lastAnchor, 0, LayoutConfig.AncillaryInitialYOffset, ancillaryWidth)
    lastAnchor = PositionBelow(DQuestObjectiveText, lastAnchor, 0, LayoutConfig.AncillarySpacing, ancillaryWidth)

    DQuestDetailRewardTitleText:Hide()
    DQuestDetailItemChooseText:Hide()
    DQuestDetailItemReceiveText:Hide()
    DQuestDetailSpellLearnText:Hide()
    DQuestFrameItems_Update("DQuestDetail", lastAnchor);

    SetFontColor(DQuestDetailRewardTitleText, "TitleBrown", LayoutConfig.FontSize * 1.15);
    SetFontColor(DQuestDetailObjectiveTitleText, "TitleBrown", LayoutConfig.FontSize * 1.15);
    SetFontColor(DQuestFrameNpcNameText, "TitleBrown");
    SetFontColor(DQuestDescription, "DarkBrown");
    DQuestDescription:SetFont("Fonts\\FRIZQT__.TTF", LayoutConfig.FontSize, "OUTLINE")
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestDetailAcceptButton_OnClick()
    AcceptQuest()
    DQuest_ScheduleHide(DQUEST_WAIT_SERVER)   -- NPC menüsü ya da sıradaki görev gelebilir
end

-- FIX: HideUIPanel yerine gecikmeli gizleme (flicker önleme)
function DQuestDetailDeclineButton_OnClick()
    DeclineQuest()
    DQuest_ScheduleHide()
    PlaySound("igQuestCancel")
end

local function DQuest_HandleDetailKeyDown()
    if (DQuestTextFullyDisplayed) then
        DQuestDetailAcceptButton_OnClick();
        return;
    end
end
local function DQuest_HandleRewardKeyDown()
    if (DRewardTextFullyDisplayed) then
        DQuestRewardCompleteButton_OnClick();
        return;
    end
end
local function DQuest_HandleProgressKeyDown()
    if (DProgressTextFullyDisplayed) then
        if (DQuestFrameCompleteButton:IsEnabled()) then DQuestProgressCompleteButton_OnClick(); end
        return;
    end
end
local function DQuest_HandleGreetingKeyDown()
    if (DGreetingTextFullyDisplayed) then
        if (GetNumActiveQuests() > 0 or GetNumAvailableQuests() > 0) then
            local firstButton = getglobal("DQuestTitleButton1");
            if (firstButton and firstButton:IsVisible()) then firstButton:Click(); end
        end
        return;
    end
end

function DQuestFrame_OnKeyDown()
    local key = arg1;
    -- YENİ: Sunucunun cevabı beklenirken (yazılar gizli) sadece Escape / hayır tuşu çalışır: sahneyi hemen bitirir
    if DQuestPendingHide then
        if (key == KEY_NO or key == "ESCAPE") then
            DQuestPendingHide = false
            DQuestHideTimer = 0
            HideUIPanel(DQuestFrame)
        end
        return
    end
    if (key == KEY_NO or key == "ESCAPE") then
        CloseQuest() -- FIX: ESC'ye basınca sunucuya kapatma sinyali gönder
        DQuest_ScheduleHide() -- FIX: Anında gizlemek yerine gecikmeli gizle
        return
    end
    if (key == KEY_YES or key == "SPACE") then
        if (DQuestFrameDetailPanel:IsVisible()) then DQuest_HandleDetailKeyDown();
        elseif (DQuestFrameRewardPanel:IsVisible()) then DQuest_HandleRewardKeyDown();
        elseif (DQuestFrameProgressPanel:IsVisible()) then DQuest_HandleProgressKeyDown();
        elseif (DQuestFrameGreetingPanel:IsVisible()) then DQuest_HandleGreetingKeyDown();
        end
        return;
    end

    if (key >= "1" and key <= "9") then
        if (DQuestFrameGreetingPanel:IsVisible()) then
            local buttonNum = tonumber(key);
            local questButton = getglobal("DQuestTitleButton" .. buttonNum);
            if (questButton and questButton:IsVisible()) then questButton:Click(); end
        end
        return
    end

    -- YENİ: AI_VoiceOver seslendirmesini diyalogdan çıkmadan atla (varsayılan tuş V, bkz. gossip.frame.lua)
    if (key == KEY_VOICE and IDUI_VoiceOverSkip) then
        IDUI_VoiceOverSkip()
    end
end

function DQuestFrame_OnShow()
    DQuestFrame:SetAlpha(1)
    UpdateSettings()
    IDUICamIn()
    SetButtonTexture()
    
    DQuestFrame:SetWidth(900)
    DQuestFrame:SetHeight(512)
    DQuestFrame:ClearAllPoints()
    DQuestFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    DQuestFrame:SetFrameStrata("DIALOG")
    DQuestFrame:SetFrameLevel(50)

    FixParents()

    local ancillaryWidth = GetScreenWidth() * LayoutConfig.RightColumnWidthPct
    local ancillaryFrames = {
        "DQuestDetailObjectiveTitleText", "DQuestObjectiveText", "DQuestDetailRewardTitleText",
        "DQuestDetailItemChooseText", "DQuestDetailItemReceiveText", "DQuestDetailSpellLearnText",
        "DQuestRewardRewardTitleText", "DQuestRewardItemChooseText", "DQuestRewardItemReceiveText",
        "DQuestRewardSpellLearnText", "DCurrentQuestsText", "DAvailableQuestsText"
    }
    for _, name in ipairs(ancillaryFrames) do
        local frame = getglobal(name)
        if frame and frame.SetWidth then frame:SetWidth(ancillaryWidth) end
    end

    PlaySound("igQuestListOpen");
    DQuestFrameNpcNameText:SetText(UnitName("npc"));
    DQuestFrame:EnableKeyboard(true);
    DQuestFrame:SetScript("OnKeyDown", DQuestFrame_OnKeyDown);
    HideAllFramesExceptDQuest();
    ShowBlackBars();
end

function DQuestFrame_OnHide()
    ClearAllQuestItems()
    DQuestFrameGreetingPanel:Hide()
    DQuestFrameDetailPanel:Hide()
    DQuestFrameRewardPanel:Hide()
    DQuestFrameProgressPanel:Hide()

    -- YENİ: Frame gizlenince bekleyen zamanlayıcıyı sıfırla
    DQuestPendingHide = false
    DQuestHideTimer = 0
    DQuestFrame:SetAlpha(1)

    if QuestFrame then
        QuestFrame:SetAlpha(1)
        QuestFrame:EnableMouse(false)
    end
    -- FIX: Gossip diyaloğu hâlâ açıksa Blizzard GossipFrame'i görünür yapma (iki gossip penceresi birden)
    if GossipFrame and not (DGossipFrame and DGossipFrame:IsVisible()) then
        GossipFrame:SetAlpha(1)
        GossipFrame:EnableMouse(false)
    end

    DQuestTextChunks, DRewardTextChunks, DGreetingTextChunks, DProgressTextChunks = {}, {}, {}, {};
    DQuestCurrentChunkIndex, DRewardCurrentChunkIndex, DGreetingCurrentChunkIndex, DProgressCurrentChunkIndex = 1, 1, 1, 1;
    DQuestTextFullyDisplayed, DRewardTextFullyDisplayed, DGreetingTextFullyDisplayed, DProgressTextFullyDisplayed = false, false, false, false;

    PlaySound("igQuestListClose");

    -- FIX: Görev -> gossip geçişinde (ör. ödül sonrası NPC menüsü yeniden açıldı) gossip penceresi hâlâ
    -- açıksa arayüzü geri açma; gizlenen çerçeveleri gossip listelerine devret, gossip kapanınca geri gelsin.
    -- Eskiden 150 ms'lik gecikmeli gizleme gossip diyaloğunun ortasında tüm arayüzü açıp bantları
    -- kaldırıyor ve kamerayı dışarı alıyordu.
    if DGossipFrame and DGossipFrame:IsVisible() then
        GossipHiddenFrames = GossipHiddenFrames or {}
        GossipVOFrames = GossipVOFrames or {}
        for _, frame in ipairs(HiddenFrames) do table.insert(GossipHiddenFrames, frame) end
        for _, data in ipairs(VOFrames) do table.insert(GossipVOFrames, data) end
        HiddenFrames = {}
        VOFrames = {}
        return
    end

    IDUICamOut()
    RestoreHiddenFrames();
    HideBlackBars();

    if WIIIUI_FlushPendingShows then
        WIIIUI_FlushPendingShows()
    end
end

function DQuestTitleButton_OnClick()
    if (this.isActive == 1) then 
        SelectActiveQuest(this:GetID())
    else 
        SelectAvailableQuest(this:GetID())
    end
    PlaySound("igQuestListSelect")
end

function DQuestMoneyFrame_OnLoad()
    MoneyFrame_OnLoad();
    MoneyFrame_SetType("STATIC");
end