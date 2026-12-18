--[[
    gossip.frame.lua (1.12 uyumlu, düzeltilmiş - subtitle ortalama ve yumuşak kamera geçişi)
]]

---@diagnostic disable: undefined-global

-- ==================== 1.12 SHIM ====================
if not GetScreenWidth then
    GetScreenWidth  = function() return UIParent:GetWidth()  or 1024 end
    GetScreenHeight = function() return UIParent:GetHeight() or 768  end
end
-- ====================================================

NUMGOSSIPBUTTONS = 32;

IDUI_QuestLevelCache = IDUI_QuestLevelCache or {}

QUEST_FADING_DISABLE = "0";
local COLORS = {
    DarkBrown = {1, 1, 1},
    LightBrown = {1, 1, 1},
    Ivory = {1, 1, 1},
    TitleBrown = {0.99,0.83,0.07}
};

local totalGossipButtons = 0;
local DGossipTextChunks = {};
local DGossipCurrentChunkIndex = 1;
local DGossipTextFullyDisplayed = false;

local LayoutConfig = {
    TitleBottomOffset = 190,
    TextWidthPct = 0.80,
    RightColumnXOffset = -500,
    RightColumnYOffset = 180,
    RightColumnWidthPct = 0.25,
    AncillaryInitialYOffset = -10,
    AncillarySpacing = -10,
    FontSize = 19,
    WordMinLimit = 3,
    IfCameraMode = 1,
    IfButtonShow = 1,
    IfXBOXButton = 0,
}

local layoutApplied = {};

-- 1.12 FIX: SetFontColor - nil/0 boyut koruması
if not SetFontColor then
    function SetFontColor(fontObject, key, size)
        if not fontObject then return end
        local color = COLORS[key] or COLORS.LightBrown
        if fontObject.SetTextColor then
            fontObject:SetTextColor(color[1], color[2], color[3])
        end
        local db = ImmersiveUIDB or {}
        local fontSize = size or db.FontSize or 19
        if not fontSize or fontSize < 5 then fontSize = 19 end
        if fontObject.SetFont then
            fontObject:SetFont("Fonts\\FRIZQT__.TTF", math.floor(fontSize), "OUTLINE")
        end
    end
end

-- FIX: ImmersiveUIDB nil olsa bile çalış
function ApplyDynamicLayout()
    local db = ImmersiveUIDB or {}

    LayoutConfig = {
        TitleBottomOffset = 190,
        RightColumnYOffset = 180,
        TextWidthPct = db.TextWidthPct or LayoutConfig.TextWidthPct,
        RightColumnXOffset = db.RightColumnXOffset or LayoutConfig.RightColumnXOffset,
        FontSize = db.FontSize or LayoutConfig.FontSize,
        RightColumnWidthPct = (db.RightColumnWidthPct or 0.15) + 0.10,
        AncillaryInitialYOffset = (db.AncillaryInitialYOffset or -30) + 20,
        AncillarySpacing = (db.AncillarySpacing or -20) + 10,
        WordMinLimit = db.WordMinLimit or LayoutConfig.WordMinLimit,
        IfCameraMode = db.IfCameraMode or LayoutConfig.IfCameraMode,
        IfButtonShow = db.IfButtonShow or LayoutConfig.IfButtonShow,
        IfXBOXButton = db.IfXBOXButton or LayoutConfig.IfXBOXButton,
    };

    local FontConfig = {
        ButtonFont = "Fonts\\FRIZQT__.TTF",
        ButtonFontSize = math.floor(LayoutConfig.FontSize - 3),
        ButtonFontFlags = "OUTLINE",
    };

    local function IDUISetTexture(button, path)
        local ButtonIcon = getglobal(button)
        if ButtonIcon then ButtonIcon:SetTexture(path) end
    end
    local function SetButtonTexture()
        if LayoutConfig.IfButtonShow == 0 then
            IDUISetTexture("DGossipFrameGreetingGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\empty\\esc.tga")
        elseif LayoutConfig.IfXBOXButton == 1 then
            IDUISetTexture("DGossipFrameGreetingGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\xbox\\esc.tga")
        elseif LayoutConfig.IfXBOXButton == 0 then
            IDUISetTexture("DGossipFrameGreetingGoodbyeButtonIcon", "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\keys\\keyboard\\esc.tga")
        end
    end

    SetButtonTexture();

    -- FIX: Strata zorla
    if DGossipFrame.SetFrameStrata then
        DGossipFrame:SetFrameStrata("DIALOG")
    end

    local sw, sh = GetScreenWidth(), GetScreenHeight();
    local barHeight = sh * 0.18
    local textWidth = sw * LayoutConfig.TextWidthPct

    DGossipFrame:ClearAllPoints();
    DGossipFrame:SetAllPoints(UIParent);

    -- FIX: NPC name (subtitle) - garantili görünürlük ve ortalama
    if DGossipNpcNameFrame then
        DGossipNpcNameFrame:Show()
        DGossipNpcNameFrame:SetFrameLevel(DGossipFrame:GetFrameLevel() + 5)
    end

    DGossipFrameNpcNameText:ClearAllPoints()
    DGossipFrameNpcNameText:SetPoint("TOP", UIParent, "BOTTOM", 0, barHeight - 5)
    DGossipFrameNpcNameText:SetJustifyH("CENTER");
    DGossipFrameNpcNameText:SetAlpha(1)
    SetFontColor(DGossipFrameNpcNameText, "TitleBrown");

    DGossipGreetingScrollFrame:ClearAllPoints()
    DGossipGreetingScrollFrame:SetPoint("TOP", DGossipFrameNpcNameText, "BOTTOM", 0, -10)
    DGossipGreetingScrollFrame:SetWidth(textWidth)
    DGossipGreetingScrollFrame:SetHeight(barHeight - 35)

    DGossipGreetingScrollChildFrame:SetWidth(textWidth)
    DGossipGreetingScrollChildFrame:SetHeight(barHeight - 35)

    -- FIX: Alt yazıyı tam ortalayan düzenleme
    DGossipGreetingText:ClearAllPoints()
    DGossipGreetingText:SetPoint("TOPLEFT", DGossipGreetingScrollChildFrame, "TOPLEFT", 0, 0)
    DGossipGreetingText:SetWidth(textWidth)
    DGossipGreetingText:SetJustifyH("CENTER");
    DGossipGreetingText:SetJustifyV("TOP");
    DGossipGreetingText:SetAlpha(1)
    SetFontColor(DGossipGreetingText, "LightBrown", LayoutConfig.FontSize);

    DGossipFrameGreetingGoodbyeButton:ClearAllPoints();
    DGossipFrameGreetingGoodbyeButton:SetPoint("CENTER", UIParent, "RIGHT", LayoutConfig.RightColumnXOffset, LayoutConfig.RightColumnYOffset);
    SetFontColor(DGossipFrameGreetingGoodbyeButtonText,"LightBrown");

    local lastAnchor = DGossipFrameGreetingGoodbyeButton;

    for i = 1, NUMGOSSIPBUTTONS do
        local button = getglobal("DGossipTitleButton" .. i);
        if button then
            button:SetWidth(sw * LayoutConfig.RightColumnWidthPct);
            local fontString = button:GetFontString();
            if fontString then
                fontString:SetFont(FontConfig.ButtonFont, FontConfig.ButtonFontSize, FontConfig.ButtonFontFlags);
            end

            button:ClearAllPoints();
            if i == 1 then
                button:SetPoint("TOPLEFT", lastAnchor, "BOTTOMLEFT", -35, LayoutConfig.AncillaryInitialYOffset);
            else
                button:SetPoint("TOPLEFT", lastAnchor, "BOTTOMLEFT", 0, LayoutConfig.AncillarySpacing);
            end

            lastAnchor = button;
        end
    end
end

local function IDUICamIn()
    if LayoutConfig.IfCameraMode==1 then SetView(2) end
end

-- FIX: Kamera yumuşak geçişi quest.frame.lua'daki yapıya birebir uyarlandı
local function IDUICamOut()
    if LayoutConfig.IfCameraMode==1 then SetView(5) end
end

function SplitGossipTextToChunks(text)
    local chunks = {}
    if type(text) ~= "string" or text == "" then return chunks end
    text = string.gsub(text, "[\r\n]", " ")
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    text = string.gsub(text, "%s+", " ")
    table.insert(chunks, text)
    return chunks
end

function DGossip_SetTextAndFadeIn(fontString, text)
    if not fontString then return end
    fontString:SetAlpha(1);
    fontString:SetText(text or "");
end

function ResetGossipPaginationState()
    DGossipTextChunks = {};
    DGossipCurrentChunkIndex = 1;
    DGossipTextFullyDisplayed = false;
end

function PlayNextGossipSentence()
    local sentence = DGossipTextChunks[DGossipCurrentChunkIndex] or "";
    DGossip_SetTextAndFadeIn(DGossipGreetingText, sentence);
    if DGossipCurrentChunkIndex >= table.getn(DGossipTextChunks) then
        DGossipTextFullyDisplayed = true;
    end
end

function StartGossipPagination(fullText)
    ResetGossipPaginationState();
    DGossipTextChunks = SplitGossipTextToChunks(fullText or "");
    if table.getn(DGossipTextChunks) == 0 then
        if fullText and fullText ~= "" then
            DGossipTextChunks = { fullText };
        else
            DGossipGreetingText:SetText("");
            DGossipTextFullyDisplayed = true;
            return;
        end
    end
    PlayNextGossipSentence();
end

function AdvanceGossip()
    if DGossipCurrentChunkIndex < table.getn(DGossipTextChunks) then
        DGossipCurrentChunkIndex = DGossipCurrentChunkIndex + 1;
        PlayNextGossipSentence();
    else
        DGossipTextFullyDisplayed = true;
        DGossipSelectOption(1);
    end
end

GossipHiddenFrames = {}
GossipVOFrames = {}

local function GossipShouldKeepFrame(name)
    return name and (
        string.find(name, "^DQuest") or string.find(name, "^DGossip") or string.find(name, "^Gossip") or string.find(name, "^DMoneyFrame") or string.find(name, "^DUI") or string.find(name, "pfChat") or name == "QuestFrame"
        -- FIX: onay pencereleri (grup daveti, diriltme, "bu hanı evin yap" ...) cevap bekler. Gizlenince
        -- zaman aşımları da duruyordu; konuşmadan sonra eskimiş bir davet geri geliyordu (Cinematic
        -- Travel de bunları açık bırakır).
        or string.find(name, "^StaticPopup%d")
    )
end

-- FIX: VoiceOver çerçevesinin asıl alfa değeri çerçevenin kendisinde saklanır. Gossip ve görev
-- pencereleri üst üste açılınca ikinci gizleme alfa=0'ı "asıl değer" diye kaydediyor ve
-- VoiceOverFrame /reload'a kadar görünmez kalıyordu.
local function GossipDimVoiceOverFrame(frame)
    if frame.iduiSavedAlpha == nil then
        frame.iduiSavedAlpha = frame:GetAlpha()
    end
    table.insert(GossipVOFrames, {frame = frame, alpha = frame.iduiSavedAlpha})
    frame:SetAlpha(0)
end

-- FIX: VoiceOver çerçevesi yalnızca diyalog açılırken saydamlaştırılıyordu. Diyalog sürerken ilk kez
-- görünürse (ör. "Continue" sonrası teslim sesi başlayınca; ilerleme sayfasının sesi yok, çerçeve o ana
-- kadar gizliydi) kara bandın üstünde tam görünür kalıyordu. Diyalog olaylarından bir kare sonra (VoiceOver
-- da aynı olayı işlemiş olur) görünür ve saydamlaştırılmamışsa saydamlaştırılır; geri getirme listesine
-- girdiği için diyalog bitince eski alfasına döner.
local gossipVODimmer = CreateFrame("Frame")
gossipVODimmer:Hide()
gossipVODimmer:SetScript("OnUpdate", function()
    this:Hide()
    local f = VoiceOverFrame
    if not f or f.iduiSavedAlpha ~= nil or not f.IsVisible or not f:IsVisible() then return end
    if (DGossipFrame and DGossipFrame:IsVisible()) or (DQuestFrame and DQuestFrame:IsVisible()) then
        GossipDimVoiceOverFrame(f)
    end
end)

function IDUI_DimVoiceOverLater()
    gossipVODimmer:Show()
end

-- FIX: Durumu oyun tarafından yönetilen çerçeveleri körlemesine geri gösterme
-- (diyalog sonrası eski NPC ipucu ekranda asılı kalıyordu; hedef kalmadıysa boş hedef çerçevesi).
local function GossipCanRestoreFrame(frame)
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

function HideAllFramesExceptDGossip()
    -- FIX: Listeler sıfırlanmıyor, ekleniyor: görev penceresi açıkken gossip kapanıp yeniden açılırsa
    -- önceki gizlenmiş çerçeveler kaybolmasın (geri getirme her zaman listeyi boşaltır).
    GossipHiddenFrames = GossipHiddenFrames or {}
    GossipVOFrames = GossipVOFrames or {}
    if QuestFrameCloseButton then QuestFrameCloseButton:Hide() end
    local children = { UIParent:GetChildren() }
    for _, frame in ipairs(children) do
        local name = frame:GetName()
        if frame:IsVisible() and not GossipShouldKeepFrame(name) then
            if name and string.find(name, "VoiceOver") then
                GossipDimVoiceOverFrame(frame)
            else
                frame:Hide()
                table.insert(GossipHiddenFrames, frame)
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
            table.insert(GossipHiddenFrames, tex)
        end
    end
end

function RestoreGossipHiddenFrames()
    for _, frame in ipairs(GossipHiddenFrames or {}) do
        if GossipCanRestoreFrame(frame) then frame:Show() end
    end
    for _, data in ipairs(GossipVOFrames or {}) do
        local frame = data.frame
        if frame and frame.SetAlpha then
            local alpha = frame.iduiSavedAlpha or data.alpha or 1
            frame.iduiSavedAlpha = nil
            frame:SetAlpha(alpha)
        end
    end
    GossipHiddenFrames = {}
    GossipVOFrames = {}
end

local function KillPortrait()
    if GossipFramePortrait then
        GossipFramePortrait:Hide()
        GossipFramePortrait.SetTexture = function() end
    end
    if DGossipFramePortrait then
        DGossipFramePortrait:Hide()
        DGossipFramePortrait.SetTexture = function() end
    end
end

local function FixGossipParents()
    if layoutApplied["GossipParentsFixed"] then return end
    for i=1, NUMGOSSIPBUTTONS do
        local btn = getglobal("DGossipTitleButton"..i)
        if btn then btn:SetParent(DGossipFrame) end
    end
    layoutApplied["GossipParentsFixed"] = true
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

function HideDefaultFrames()
    if GossipFrameGreetingPanel then GossipFrameGreetingPanel:Hide() end
    if GossipNpcNameFrame then GossipNpcNameFrame:Hide() end
    if GossipFrameCloseButton then GossipFrameCloseButton:Hide() end
    if GossipFramePortrait then GossipFramePortrait:SetTexture() end
    if GossipFrame then
        GossipFrame:SetAlpha(0)
        GossipFrame:EnableMouse(false)
    end
end

-- YENİ: Gossip'ten görev seçilince sunucu gossip'i kapatıp görev penceresini ayrı bir paketle açıyor. Kapanma
-- önce gelirse arada (ping + sunucu) sahne bitiyor: arayüz geri geliyor, bantlar kalkıyor, kamera çıkıp
-- hemen geri giriyordu. Görev seçildiyse GOSSIP_CLOSED en fazla DGOSSIP_WAIT_SERVER bekletilir; yazılar hemen
-- kaybolur, bantlar ve kamera yerinde kalır. Görev penceresi ya da yeni bir gossip gelirse diyalog sürer.
-- Oyuncu kapatırsa (R, Escape, Goodbye) ya da satıcı/eğitmen gibi bir seçenek seçerse beklenmez.
local DGOSSIP_WAIT_SERVER = 1.0
local gossipExpectQuest = nil   -- listeden görev seçildiği an (GetTime)
local gossipHideTimer = 0
DGossipPendingHide = false

local gossipCloser = CreateFrame("Frame")
gossipCloser:Hide()
gossipCloser:SetScript("OnUpdate", function()
    gossipHideTimer = gossipHideTimer - (arg1 or 0)
    if gossipHideTimer > 0 then return end
    this:Hide()
    DGossipPendingHide = false
    if DGossipFrame and DGossipFrame:IsVisible() then HideUIPanel(DGossipFrame) end
end)

function DGossip_ScheduleHide(delay)
    gossipHideTimer = delay or DGOSSIP_WAIT_SERVER
    DGossipPendingHide = true
    DGossipFrame:SetAlpha(0)
    gossipCloser:Show()
end

function DGossip_CancelHide()
    DGossipPendingHide = false
    gossipCloser:Hide()
end

function DGossipFrame_OnLoad()
    HideDefaultFrames()
    this:RegisterEvent("GOSSIP_SHOW");
    this:RegisterEvent("GOSSIP_CLOSED");
    KillPortrait();

    if this.SetFrameStrata then
        this:SetFrameStrata("DIALOG")
    end

    if not DGossipKeyFrame then
        CreateFrame("Frame", "DGossipKeyFrame", UIParent)
        DGossipKeyFrame:SetScript("OnKeyDown", DGossipFrame_OnKeyDown)
        DGossipKeyFrame:EnableKeyboard(false)
        if DGossipKeyFrame.SetToplevel then
            DGossipKeyFrame:SetToplevel(true)
        end
        DGossipKeyFrame:SetAllPoints(UIParent)
        DGossipKeyFrame:SetFrameStrata("TOOLTIP")
    end
end

function DGossipFrame_OnEvent()
    if (event == "GOSSIP_SHOW") then
        DGossip_CancelHide()
        gossipExpectQuest = nil
        HideDefaultFrames()

        if (not DGossipFrame:IsVisible()) then
            HideAllFramesExceptDGossip();
            ShowUIPanel(DGossipFrame);
            ShowBlackBars();
            if (not DGossipFrame:IsVisible()) then
                -- FIX: arayüz gizliyken (Alt+Z) pencere görünmez kalıyor ve OnHide hiç çalışmıyordu; kara
                -- bantlar açık kalıyor, arayüz geri gelince ekranda takılı kalıyordu.
                RestoreGossipHiddenFrames()
                HideBlackBars()
                DGossipFrame_CloseUI();
                return;
            end
        end

        DGossipFrame:SetAlpha(1)

        DGossipGreetingScrollFrame:Show()
        DGossipGreetingScrollChildFrame:Show()
        DGossipGreetingScrollChildFrame:SetAlpha(1)

        FixGossipParents()
        ApplyDynamicLayout();

        if DGossipNpcNameFrame then
            DGossipNpcNameFrame:Show()
            DGossipNpcNameFrame:SetFrameLevel(DGossipFrame:GetFrameLevel() + 5)
        end
        DGossipFrameNpcNameText:SetAlpha(1)

        DGossipFrameUpdate();

        IDUICamIn();
        StartGossipPagination(GetGossipText());
        DGossipKeyFrame:EnableKeyboard(true)
        IDUI_DimVoiceOverLater()
    elseif (event == "GOSSIP_CLOSED") then
        DGossipKeyFrame:EnableKeyboard(false)
        local waitQuest = gossipExpectQuest and (GetTime() - gossipExpectQuest) < 5
        gossipExpectQuest = nil
        if waitQuest and DGossipFrame:IsVisible() and not (DQuestFrame and DQuestFrame:IsVisible()) then
            DGossip_ScheduleHide(DGOSSIP_WAIT_SERVER)
        else
            DGossip_CancelHide()
            HideUIPanel(DGossipFrame);
        end
    end
end

function DGossipFrame_OnKeyDown()
    local KEY_YES = (ImmersiveUIDB and ImmersiveUIDB.KEY_YES) or "E"
    local KEY_NO = (ImmersiveUIDB and ImmersiveUIDB.KEY_NO) or "R"

    local key = arg1;
    if (key == KEY_NO or key == "ESCAPE") then
        DGossipFrame_CloseUI()
        return
    end

    if (key == KEY_YES or key == "SPACE") then
        AdvanceGossip();
        return
    end

    if key >= "1" and key <= "9" then
        local buttonIndex = tonumber(key)
        DGossipSelectOption(buttonIndex)
        return
    end

    -- YENİ: AI_VoiceOver seslendirmesini diyalogdan çıkmadan atla (varsayılan tuş V)
    if key == ((ImmersiveUIDB and ImmersiveUIDB.KEY_VOICE) or "V") and IDUI_VoiceOverSkip() then
        return
    end

    DGossipKeyFrame:EnableKeyboard(false)
    local reEnableTime = GetTime() + 0.05
    DGossipKeyFrame:SetScript("OnUpdate", function()
        if GetTime() >= reEnableTime then
            if DGossipFrame:IsVisible() then
                DGossipKeyFrame:EnableKeyboard(true)
            end
            DGossipKeyFrame:SetScript("OnUpdate", nil)
        end
    end)
end

function DGossipSelectOption(buttonIndex)
    if not DGossipFrame:IsVisible() then return end
    for i = 1, NUMGOSSIPBUTTONS do
        local titleButton = getglobal("DGossipTitleButton" .. i)
        if titleButton and titleButton:IsVisible() and titleButton:GetText() and titleButton:GetText() ~= "" then
            local _, _, numStr = string.find(titleButton:GetText(), "^(%d+)%.")
            if numStr then
                local displayNum = tonumber(numStr)
                if displayNum == buttonIndex then
                    DGossipTitleButton_OnClick_Direct(titleButton)
                    return
                end
            end
        end
    end
end

function DGossipTitleButton_OnClick()
    local b = this
    if not b then return end
    DGossipTitleButton_OnClick_Direct(b)
end

function DGossipTitleButton_OnClick_Direct(button)
    if not button then return end
    if button.type == "Available" then
        gossipExpectQuest = GetTime()
        SelectGossipAvailableQuest(button:GetID())
        return
    elseif button.type == "Active" then
        gossipExpectQuest = GetTime()
        SelectGossipActiveQuest(button:GetID())
        return
    elseif button.type == "Option" then
        SelectGossipOption(button:GetID())
        local closeTypes = {
            trainer = true, taxi = true, banker = true, vendor = true,
            binder = true, unlearn = true, tabard = true, flight = true,
            stablemaster = true, professionTrainer = true, classTrainer = true,
            pettrainer = true, guildMaster = true, auctionHouse = true,
            mailbox = true, deeprunTram = true
        }
        local ot = button.optionType
        if ot and closeTypes[ot] then
            RestoreGossipHiddenFrames()
            HideBlackBars()
        end
        return
    else
        SelectGossipOption(button:GetID())
        RestoreGossipHiddenFrames()
        HideBlackBars()
        return
    end
end

function DGossipFrame_CloseUI()
    gossipExpectQuest = nil   -- oyuncu kapattı: GOSSIP_CLOSED beklemeden bitirsin
    if GossipFrame then
        GossipFrame:SetAlpha(1)
        GossipFrame:EnableMouse(true)
    end
    CloseGossip();
end

-- YENİ: AI_VoiceOver entegrasyonu. Diyalog açıkken VoiceOver çerçevesi saydamdır ve klavye diyalogda
-- olduğu için /vo komutları da yazılamaz; bu yüzden diyalog tuşlarından biri o an çalan satırı atlar.
-- VoiceOver yoksa ya da çalan bir şey yoksa false döner (tuş eskisi gibi davranır).
function IDUI_VoiceOverSkip()
    local vo = VoiceOver
    if type(vo) ~= "table" then return false end
    local queue = vo.SoundQueue
    if type(queue) ~= "table" or type(queue.GetCurrentSound) ~= "function" or type(queue.RemoveSoundFromQueue) ~= "function" then
        return false
    end
    local current = queue:GetCurrentSound()
    if not current then return false end
    local ok = pcall(queue.RemoveSoundFromQueue, queue, current)
    return ok and true or false
end

-- FIX: OnHide içine taşınan temizlik ve kamera dönüşü (quest.frame.lua ile aynı)
function DGossipFrame_OnHide()
    DGossip_CancelHide()
    DGossipFrame:SetAlpha(1)
    PlaySound("igQuestListClose")
    ResetGossipPaginationState()
    -- FIX: Pencere GOSSIP_CLOSED gelmeden gizlenirse klavye yakalayıcı açık kalıp tuşları yutmasın
    if DGossipKeyFrame then DGossipKeyFrame:EnableKeyboard(false) end
    -- FIX: Gossip -> görev geçişinde görev penceresi hâlâ açıksa arayüzü, kara bantları ve kamerayı ona
    -- bırak. DQuestFrame kapanınca RestoreHiddenFrames gossip listelerini de geri getirir. Eskiden burada
    -- tüm arayüz görev diyaloğunun ortasında geri açılıyor, bantlar kayboluyor, kamera dışarı çıkıyordu.
    if DQuestFrame and DQuestFrame:IsVisible() then
        return
    end
    IDUICamOut()
    RestoreGossipHiddenFrames()
    HideBlackBars()
    if WIIIUI_FlushPendingShows then
        WIIIUI_FlushPendingShows()
    end
end

function DGossipFrameUpdate()
    ClearAllGossipIcons();
    DGossipFrame.buttonIndex = 1;
    totalGossipButtons = 0;
    DGossipGreetingText:SetText("");
    DGossipFrameAvailableQuestsUpdate(GetGossipAvailableQuests());
    DGossipFrameActiveQuestsUpdate(GetGossipActiveQuests());
    DGossipFrameOptionsUpdate(GetGossipOptions());
    for i = DGossipFrame.buttonIndex, NUMGOSSIPBUTTONS do
        getglobal("DGossipTitleButton" .. i):Hide();
    end

    local npcName = UnitName("npc")
    DGossipFrameNpcNameText:SetText(npcName or "")
    DGossipFrameNpcNameText:SetAlpha(1)

    if (UnitExists("npc")) then
        SetPortraitTexture(DGossipFramePortrait, "npc");
    else
        DGossipFramePortrait:SetTexture("Interface\\QuestFrame\\UI-QuestLog-BookIcon");
    end
    if DGossipSpacerFrame then DGossipSpacerFrame:Hide() end;

    local actualCount = 0
    for i = 1, NUMGOSSIPBUTTONS do
        local titleButton = getglobal("DGossipTitleButton" .. i)
        if titleButton and titleButton:IsVisible() and titleButton:GetText() and titleButton:GetText() ~= "" then
            local _, _, numStr = string.find(titleButton:GetText(), "^(%d+)%.")
            if numStr then
                actualCount = actualCount + 1
            end
        end
    end
    totalGossipButtons = actualCount
end

function DGossipFrameAvailableQuestsUpdate(...)
    local titleButton
    local titleIndex = 1
    for i = 1, arg.n, 2 do
        if (DGossipFrame.buttonIndex > NUMGOSSIPBUTTONS) then break end
        titleButton = getglobal("DGossipTitleButton" .. DGossipFrame.buttonIndex)

        local titleText = arg[i]
        local cleanTitle = string.gsub(titleText, "^%[[^%]]*%]%s*", "")
        local questLevel = arg[i+1]

        local displayTitle = cleanTitle
        if questLevel and tonumber(questLevel) and tonumber(questLevel) > 0 then
            IDUI_QuestLevelCache[cleanTitle] = tonumber(questLevel)
            displayTitle = "[" .. questLevel .. "] " .. cleanTitle
        end

        local numberedText = DGossipFrame.buttonIndex .. ". " .. displayTitle
        titleButton:SetText(numberedText)
        titleButton:SetHeight(titleButton:GetTextHeight() + 5)

        totalGossipButtons = totalGossipButtons + 1
        titleButton:SetID(titleIndex)
        titleButton.type = "Available"
        local gossipIcon = getglobal(titleButton:GetName() .. "GossipIcon")
        if gossipIcon then gossipIcon:Hide() end
        if not gossipIcon then
            gossipIcon = titleButton:CreateTexture(titleButton:GetName() .. "GossipIcon", "OVERLAY")
            gossipIcon:SetPoint("TOPLEFT", titleButton, "TOPLEFT", 3, -5)
        end
        gossipIcon:SetTexture("Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\availableQuestIcon")
        gossipIcon:Show()
        titleButton:SetNormalTexture("Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\parchment\\OptionBackground-common")
        SetFontColor(titleButton, "Ivory")
        gossipIcon:SetWidth(20)
        gossipIcon:SetHeight(20)
        DGossipFrame.buttonIndex = DGossipFrame.buttonIndex + 1
        titleIndex = titleIndex + 1
        titleButton:Show()
    end
end

function DGossipFrameActiveQuestsUpdate(...)
    local titleButton;
    local titleIndex = 1;
    for i = 1, arg.n, 2 do
        if (DGossipFrame.buttonIndex > NUMGOSSIPBUTTONS) then break end
        titleButton = getglobal("DGossipTitleButton" .. DGossipFrame.buttonIndex);

        local titleText = arg[i]
        local cleanTitle = string.gsub(titleText, "^%[[^%]]*%]%s*", "")
        local questLevel = arg[i+1]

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

        local numberedText = DGossipFrame.buttonIndex .. ". " .. displayTitle
        titleButton:SetText(numberedText);
        titleButton:SetHeight(titleButton:GetTextHeight() + 5)

        totalGossipButtons = totalGossipButtons + 1
        titleButton:SetID(titleIndex);
        titleButton.type = "Active";
        local gossipIconName = titleButton:GetName() .. "GossipIcon"
        local gossipIcon = getglobal(gossipIconName)
        if gossipIcon then gossipIcon:Hide() end
        if not gossipIcon then
            gossipIcon = titleButton:CreateTexture(gossipIconName, "OVERLAY")
            gossipIcon:SetPoint("TOPLEFT", titleButton, "TOPLEFT", 3, -5)
        end
        gossipIcon:SetTexture("Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\activeQuestIcon");
        gossipIcon:Show()
        DGossipFrame.buttonIndex = DGossipFrame.buttonIndex + 1;
        titleIndex = titleIndex + 1;
        titleButton:SetNormalTexture("Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\parchment\\OptionBackground-common")
        gossipIcon:SetHeight(20)
        gossipIcon:SetWidth(20)
        SetFontColor(titleButton, "Ivory")
        titleButton:Show();
    end
end

local function HasWholeWord(s, w)
    if not s or not w then return false end
    return string.find(" " .. s .. " ", "%W" .. w .. "%W") ~= nil
end

function DGossipFrameOptionsUpdate(...)
    local titleButton;
    local titleIndex = 1;
    for i = 1, arg.n, 2 do
        if (DGossipFrame.buttonIndex > NUMGOSSIPBUTTONS) then break end
        titleButton = getglobal("DGossipTitleButton" .. DGossipFrame.buttonIndex);
        local numberedText = DGossipFrame.buttonIndex .. ". " .. arg[i]
        titleButton:SetText(numberedText);
        titleButton:SetHeight(titleButton:GetTextHeight() + 5)

        totalGossipButtons = totalGossipButtons + 1
        titleButton:SetID(titleIndex);
        titleButton.type = "Option";
        local gossipIconName = titleButton:GetName() .. "GossipIcon"
        local gossipIcon = getglobal(gossipIconName)
        if gossipIcon then gossipIcon:Hide() end
        if not gossipIcon then
            gossipIcon = titleButton:CreateTexture(gossipIconName, "OVERLAY")
            gossipIcon:SetPoint("TOPLEFT", titleButton, "TOPLEFT", 5, -6)
        end
        if titleButton.type == "Option" then
            titleButton:SetNormalTexture(nil)
            SetFontColor(titleButton, "DarkBrown")
        end
        local iconType = arg[i + 1]
        local texturePath
        local iconMap = {
            ["banker"]="bankerGossipIcon",
            ["battlemaster"]="battlemasterGossipIcon",
            ["binder"]="binderGossipIcon",
            ["gossip"]=nil,
            ["healer"]=nil,
            ["tabard"]="guildMasterGossipIcon",
            ["taxi"]="flightGossipIcon",
            ["trainer"]="trainerGossipIcon",
            ["unlearn"]="unlearnGossipIcon",
            ["vendor"]="vendorGossipIcon",
        }
        if iconType == "gossip" then
            local specificType = DetermineGossipIconType(arg[i])
            texturePath = "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\" .. (specificType or "gossip") .. "GossipIcon"
        elseif iconMap[iconType] then
            texturePath = "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\" .. iconMap[iconType]
        else
            texturePath = "Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\petitionGossipIcon"
        end
        if texturePath then
            gossipIcon:SetTexture(texturePath);
            gossipIcon:Show()
            if not gossipIcon:GetTexture() then
                gossipIcon:SetTexture("Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\petitionGossipIcon");
            end
        else
            gossipIcon:Hide()
        end
        gossipIcon:SetWidth(20)
        gossipIcon:SetHeight(20)
        DGossipFrame.buttonIndex = DGossipFrame.buttonIndex + 1;
        titleIndex = titleIndex + 1;
        titleButton:Show();
    end
end

function DetermineGossipIconType(gossipText)
    local text = string.lower(gossipText)
    local professions = {"alchemy","blacksmithing","enchanting","engineering","herbalism","leatherworking","mining","skinning","tailoring","jewelcrafting","inscription","cooking","fishing","first aid"}
    for _, profession in pairs(professions) do
        if string.find(text, profession) then return profession end
    end
    local classes = {"warrior","paladin","hunter","rogue","priest","shaman","mage","warlock","druid","death knight"}
    for _, class in pairs(classes) do
        if string.find(text, class) then return class end
    end
    if string.find(text, "profession") and string.find(text, "trainer") then return "professionTrainer"
    elseif string.find(text, "class") and string.find(text, "trainer") then return "classTrainer"
    elseif string.find(text, "stable") then return "stablemaster"
    -- FIX: "inn" artık tam kelime aranıyor ("beginning", "dinner", "winning" hanci simgesi almasın)
    elseif HasWholeWord(text, "inn") or string.find(text, "innkeeper") then return "innkeeper"
    elseif string.find(text, "mailbox") then return "mailbox"
    elseif string.find(text, "guild master") then return "guildMaster"
    elseif string.find(text, "trainer") and string.find(text, "pet") then return "pettrainer"
    elseif string.find(text, "auction") then return "auctionHouse"
    elseif string.find(text, "weapon") and string.find(text, "trainer") then return "weaponsTrainer"
    elseif string.find(text, "deeprun") then return "deeprunTram"
    elseif HasWholeWord(text, "bat") or string.find(text, "wind rider master") or string.find(text, "gryphon master") or string.find(text, "hippogryph master") or string.find(text, "flight master") then return "flight"
    elseif string.find(text, "bank") then return "banker"
    else return "gossip" end
end

function ClearAllGossipIcons()
    for i = 1, NUMGOSSIPBUTTONS do
        local titleButton = getglobal("DGossipTitleButton" .. i)
        if titleButton then
            local gossipIcon = getglobal(titleButton:GetName() .. "GossipIcon")
            if gossipIcon then
                gossipIcon:Hide()
            end
        end
    end
end