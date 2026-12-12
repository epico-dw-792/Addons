--[[
	SimpleLoot - 1.12.1 (Animations + Money Fix)
	- Para artık sadece CHAT_MSG_MONEY'den gösteriliyor (çift gösterim yok)
	- Sağdan sola belirme, soldan sağa fade-out animasyonu
	- Kuyruk sistemi: mesajlar sıra ile belirir (hepsi aynı anda değil)
	- Yukarıdan aşağıya sıralama
	- Stack sayısı (x2, x3) doğru gösteriliyor
	- ESC Menü bug'ı giderildi, flaş yok
--]]

local frames = {}
local MAX_MESSAGES = 10
local MSG_DURATION = 4

local pendingFrames  = {}
local expectedLoot   = {}
local messageQueue   = {}
local queueTimer     = 0

-- Animasyon ayarları (orta hız)
local ANIM_OFFSET       = 60      -- sağdan sola kayma miktarı (px)
local ANIM_IN_DURATION  = 0.35    -- belirme süresi (sn)
local ANIM_OUT_DURATION = 0.45    -- yok olma süresi (sn)
local QUEUE_INTERVAL    = 0.2     -- mesajlar arası bekleme (sn)

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("CHAT_MSG_LOOT")
eventFrame:RegisterEvent("CHAT_MSG_MONEY")
eventFrame:RegisterEvent("CHAT_MSG_COMBAT_XP_GAIN")
eventFrame:RegisterEvent("LOOT_OPENED")
eventFrame:RegisterEvent("BAG_UPDATE")

-- ============================================================
-- YARDIMCI FONKSİYONLAR
-- ============================================================

-- Sadece her eşyayı alan çantalar sayılır (sırt çantası ve "Bag" alt türü). Ok kılıfı / mermi
-- kesesi / ruh-bitki-büyü çantasındaki boş yerler eskiden "boş yer" sayılıyordu: avcının normal
-- çantaları doluyken bile otomatik loot deneniyor, alınamayan eşyalar için bildirim çıkıyor ve
-- "Inventory is Full!" hiç görünmüyordu. (1.12'de çanta türü yalnızca eşya bilgisinden okunur.)
local function IsGeneralBag(bag)
    if bag == 0 then return true end
    local link = GetInventoryItemLink("player", ContainerIDToInventoryID(bag))
    if not link then return false end
    local _, _, idString = string.find(link, "item:(%d+)")
    if not idString then return true end
    local _, _, _, _, bagType, bagSubType = GetItemInfo(tonumber(idString))
    if not bagType then return true end   -- bilgi yoksa eskisi gibi say
    return bagSubType == "Bag"
end

local function GetEmptyInventorySlots()
    local emptySlots = 0
    for bag = 0, 4 do
        local numSlots = GetContainerNumSlots(bag)
        if numSlots and numSlots > 0 and IsGeneralBag(bag) then
            for slot = 1, numSlots do
                if not GetContainerItemInfo(bag, slot) then
                    emptySlots = emptySlots + 1
                end
            end
        end
    end
    return emptySlots
end

local function RemovePendingForFrame(f)
    for i = table.getn(pendingFrames), 1, -1 do
        if pendingFrames[i].frame == f then
            table.remove(pendingFrames, i)
        end
    end
end

-- ============================================================
-- FIX: ESC MENÜ (Hayalet Pencere)
-- ============================================================
local OriginalLootFrame_Show = LootFrame.Show

LootFrame.Show = function(self)
    if GetNumPartyMembers() == 0 and GetNumRaidMembers() == 0 and GetEmptyInventorySlots() > 0 then
        self:SetAlpha(0)
        self:EnableMouse(false)
        OriginalLootFrame_Show(self)
    else
        self:SetAlpha(1)
        self:EnableMouse(true)
        OriginalLootFrame_Show(self)
    end
end

-- Otomatik loot'tan sonra alınamayan bir şey kalırsa (envanter doldu, BoP onayı, eşsiz eşya...)
-- loot penceresini görünür yap; eskiden görünmez (alpha 0) ama açık kalıyordu.
local function LootSlotHasSomething(i)
    if LootSlotIsItem then
        return LootSlotIsItem(i) or (LootSlotIsCoin and LootSlotIsCoin(i))
    end
    local texture = GetLootSlotInfo(i)
    return texture ~= nil
end

local revealFrame = CreateFrame("Frame")
revealFrame:Hide()
revealFrame:SetScript("OnUpdate", function()
    this.timer = (this.timer or 0) - (arg1 or 0)
    if this.timer > 0 then return end
    this:Hide()
    if LootFrame:IsShown() and LootFrame:GetAlpha() < 1 then
        for i = 1, GetNumLootItems() do
            if LootSlotHasSomething(i) then
                LootFrame:SetAlpha(1)
                LootFrame:EnableMouse(true)
                return
            end
        end
    end
end)

-- ============================================================
-- HİBRİT İKON BULUCU
-- ============================================================

local function ScanBagsForPending()
    for i = table.getn(pendingFrames), 1, -1 do
        local data     = pendingFrames[i]
        local frame    = data.frame
        local itemName = data.name
        local found    = false

        for bag = 0, 4 do
            local numSlots = GetContainerNumSlots(bag)
            if numSlots and numSlots > 0 then
                for slot = 1, numSlots do
                    local link = GetContainerItemLink(bag, slot)
                    if link then
                        local _, _, linkName = string.find(link, "%[(.-)%]")
                        if linkName and string.lower(linkName) == string.lower(itemName) then
                            local tex
                            local _, _, _, _, _, _, _, _, t1 = GetItemInfo(link)
                            if t1 then tex = t1 end
                            if not tex then
                                local t2 = GetContainerItemInfo(bag, slot)
                                if t2 then tex = t2 end
                            end
                            if tex then
                                frame.icon:SetTexture(tex)
                                table.remove(pendingFrames, i)
                                found = true
                                break
                            end
                        end
                    end
                end
            end
            if found then break end
        end
    end
end

-- ============================================================
-- FRAME HAVUZU, SIRALAMA VE ANİMASYON
-- ============================================================

local function RearrangeFrames()
    local activeCount = 0
    local screenWidth  = GetScreenWidth()  or 1024
    local screenHeight = GetScreenHeight() or 768
    local baseX = (screenWidth / 16) * 11
    local baseY = (screenHeight / 9) * 3.5

    for _, frame in ipairs(frames) do
        -- Sadece görünen ve "out" animasyonunda olmayanları yeniden diz
        -- 1.0.2: IsShown. Alt+Z arayüzü gizleyince IsVisible ekrandaki her bildirimi "boşta" sayıyordu:
        -- yenisi onların üstüne yazılıyor, bildirimler kayboluyor ve sıralama karışıyordu.
        if frame:IsShown() and frame.state ~= "out" then
            frame.targetX = baseX
            frame.targetY = baseY - (activeCount * 30)
            activeCount = activeCount + 1
        end
    end
end

local function LootFrame_OnUpdate()
    local elapsed = arg1 or 0
    local f = this

    if not f:IsVisible() then return end
    if not f.state then return end

    if f.state == "in" then
        -- Belirme: sağdan sola kay + alpha 0->1
        f.animTimer = f.animTimer + elapsed
        local t = f.animTimer / ANIM_IN_DURATION
        if t >= 1 then t = 1 end
        f.animAlpha   = t
        f.animOffsetX = ANIM_OFFSET * (1 - t)
        if t >= 1 then
            f.state       = "idle"
            f.animAlpha   = 1
            f.animOffsetX = 0
        end

    elseif f.state == "out" then
        -- Yok olma: soldan sağa kay + alpha 1->0
        f.animTimer = f.animTimer + elapsed
        local t = f.animTimer / ANIM_OUT_DURATION
        if t >= 1 then t = 1 end
        f.animAlpha   = 1 - t
        f.animOffsetX = ANIM_OFFSET * t
        if t >= 1 then
            f:Hide()
            f.state       = nil
            f.animAlpha   = 1
            f.animOffsetX = 0
            f:SetAlpha(1)
            f.curAlpha, f.curX, f.curY = nil, nil, nil
            RemovePendingForFrame(f)
            RearrangeFrames()
            return
        end

    elseif f.state == "idle" then
        f.timeLeft = f.timeLeft - elapsed
        if f.timeLeft <= 0 then
            f.state     = "out"
            f.animTimer = 0
        end
    end

    -- Sadece değişince uygula (bekleme süresinde her karede SetPoint/SetAlpha yapılmasın)
    local alpha = f.animAlpha or 1
    if alpha ~= f.curAlpha then
        f.curAlpha = alpha
        f:SetAlpha(alpha)
    end
    local x = (f.targetX or 0) + (f.animOffsetX or 0)
    local y = f.targetY or 0
    if x ~= f.curX or y ~= f.curY then
        f.curX, f.curY = x, y
        f:ClearAllPoints()
        f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
    end
end

local function CreateLootFrame()
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetWidth(320)
    f:SetHeight(28)
    f:SetBackdrop({
        bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    f:SetBackdropColor(0, 0, 0, 0.7)
    f:SetBackdropBorderColor(1, 0.82, 0, 0.8)

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(18)
    icon:SetHeight(18)
    icon:SetPoint("LEFT", f, "LEFT", 6, 0)
    f.icon = icon

    local text = f:CreateFontString(nil, "OVERLAY")
    text:SetFont("Fonts\\FRIZQT__.TTF", 14)
    text:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    text:SetTextColor(1, 0.9, 0.8)
    f.text = text

    f:SetScript("OnUpdate", LootFrame_OnUpdate)
    table.insert(frames, f)
    return f
end

local function GetLootFrame()
    for _, frame in ipairs(frames) do
        if not frame:IsShown() then
            return frame
        end
    end
    if table.getn(frames) < MAX_MESSAGES then
        return CreateLootFrame()
    end
    return nil
end

local function StartLootMessage(msgText, texturePath, itemName)
    local f = GetLootFrame()
    if not f then return false end

    RemovePendingForFrame(f)
    f.text:SetText(msgText)

    if texturePath then
        f.icon:SetTexture(texturePath)
        f.icon:Show()
    else
        f.icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
        f.icon:Show()
        table.insert(pendingFrames, {frame = f, name = itemName})
    end

    f.timeLeft    = MSG_DURATION
    f.state       = "in"
    f.animTimer   = 0
    f.animAlpha   = 0
    f.animOffsetX = ANIM_OFFSET
    f:SetAlpha(0)
    f.curAlpha = 0
    f:Show()
    RearrangeFrames()
    f.curX = (f.targetX or 0) + ANIM_OFFSET
    f.curY = f.targetY or 0
    f:ClearAllPoints()
    f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", f.curX, f.curY)
    return true
end

local function ShowLootMessage(msgText, texturePath, itemName)
    table.insert(messageQueue, {text = msgText, texture = texturePath, itemName = itemName})
end

-- Kuyruk işleyicisi: mesajları sıra ile başlatır
local queueFrame = CreateFrame("Frame")
queueFrame:SetScript("OnUpdate", function()
    local elapsed = arg1 or 0
    if table.getn(messageQueue) > 0 then
        queueTimer = queueTimer - elapsed
        if queueTimer <= 0 then
            local msg = messageQueue[1]
            if msg and StartLootMessage(msg.text, msg.texture, msg.itemName) then
                table.remove(messageQueue, 1)
                queueTimer = QUEUE_INTERVAL
            else
                -- Havuz dolu, biraz bekle ve tekrar dene
                queueTimer = 0.2
            end
        end
    else
        queueTimer = 0
    end
end)

-- ============================================================
-- LOOT MESAJI PARSE
-- ============================================================

-- Lua 5.0 / WoW 1.12: string.match yok (eskiden AI_VoiceOver'ın shim'ine bağlıydı), string.find yakalamaları kullanılır.
-- Çoklu loot mesajı: "You receive loot: |c..|Hitem:..|h[Ad]|h|rx5."  ("]" ile "x5" arasında "|h|r" var)
local function ParseLootCount(msg)
    local _, _, name, count = string.find(msg, "%[(.-)%]|h|rx(%d+)")
    if not name then
        _, _, name, count = string.find(msg, "%[(.-)%]x(%d+)")
    end
    if name then
        return name, tonumber(count) or 1
    end
    _, _, name = string.find(msg, "%[(.-)%]")
    return name, 1
end

-- Sadece oyuncunun KENDİ loot mesajları (grupta başkalarının loot'u ve zar mesajları gösterilmez).
-- 1.12 GlobalStrings: LOOT_ITEM_SELF "You receive loot: %s.", LOOT_ITEM_PUSHED_SELF "You receive item: %s.",
-- LOOT_ITEM_CREATED_SELF "You create: %s." (+ _MULTIPLE sürümleri aynı önekle başlar)
local selfLootPrefixes = {}
for _, fmt in ipairs({ LOOT_ITEM_SELF or "You receive loot: %s.",
                       LOOT_ITEM_PUSHED_SELF or "You receive item: %s.",
                       LOOT_ITEM_CREATED_SELF or "You create: %s." }) do
    local pos = string.find(fmt, "%s", 1, true)
    if pos and pos > 1 then
        table.insert(selfLootPrefixes, string.sub(fmt, 1, pos - 1))
    end
end

local function IsSelfLootMessage(msg)
    for _, prefix in ipairs(selfLootPrefixes) do
        if string.find(msg, prefix, 1, true) == 1 then
            return true
        end
    end
    return false
end

local function FormatLootText(name, count)
    if count and count > 1 then
        return name .. " x" .. count
    end
    return name
end

-- ============================================================
-- EVENT DİNLEYİCİ
-- ============================================================

eventFrame:SetScript("OnEvent", function()
    if event == "BAG_UPDATE" then
        ScanBagsForPending()
        return
    end

    if event == "LOOT_OPENED" then
        local inGroup = (GetNumPartyMembers() > 0) or (GetNumRaidMembers() > 0)
        local isFull  = (GetEmptyInventorySlots() == 0)

        if isFull and not inGroup then
            ShowLootMessage("Inventory is Full!", "Interface\\Icons\\INV_Misc_Bag_10")
            return
        end

        if not inGroup and not isFull then
            expectedLoot = {}
            local numItems = GetNumLootItems()
            local lootData = {}

            -- 1) Slotları oku; PARA slotunu atla (para CHAT_MSG_MONEY'den gelecek)
            for i = 1, numItems do
                local texture, itemName, quantity = GetLootSlotInfo(i)
                local isMoney = false
                if LootSlotIsCoin then
                    isMoney = LootSlotIsCoin(i)
                else
                    isMoney = (texture == "Interface\\Icons\\INV_Misc_Coin_01")
                              or (not itemName or itemName == "")
                end

                if texture and itemName and not isMoney then
                    table.insert(lootData, {
                        texture = texture,
                        name    = itemName,
                        count   = quantity or 1
                    })
                    table.insert(expectedLoot, string.lower(itemName))
                end
            end

            -- 2) Tüm slotları lootla (para dahil — para toplansın)
            for i = numItems, 1, -1 do
                LootSlot(i)
            end

            -- 1 sn sonra hâlâ alınamayan bir şey varsa pencereyi göster
            revealFrame.timer = 1.0
            revealFrame:Show()

            -- 3) Okunan item verilerinden mesajları kuyruğa ekle
            for _, data in ipairs(lootData) do
                ShowLootMessage(
                    FormatLootText(data.name, data.count),
                    data.texture,
                    data.name
                )
            end
        end
        return
    end

    local msg = arg1
    if not msg then return end

    if event == "CHAT_MSG_LOOT" then
        if not IsSelfLootMessage(msg) then return end
        local _, _, itemName = string.find(msg, "%[(.-)%]")
        if not itemName then return end

        -- Auto-loot sırasında zaten gösterdiysek tekrar gösterme
        local lowerName = string.lower(itemName)
        for i = table.getn(expectedLoot), 1, -1 do
            if expectedLoot[i] == lowerName then
                table.remove(expectedLoot, i)
                return
            end
        end

        local name, count = ParseLootCount(msg)
        if not name then return end

        -- 1.12 GetItemInfo tam linki ya da isim kabul etmez; itemID ile sor (yoksa ikon çanta taramasından gelir)
        local itemTexture
        local _, _, itemID = string.find(msg, "|Hitem:(%d+)")
        if itemID then
            local _, _, _, _, _, _, _, _, tex = GetItemInfo(tonumber(itemID))
            itemTexture = tex
        end

        ShowLootMessage(FormatLootText(name, count), itemTexture, name)

    elseif event == "CHAT_MSG_MONEY" then
        -- Para sadece buradan gösterilir (LOOT_OPENED'da para slotu atlanıyor)
        ShowLootMessage(msg, "Interface\\Icons\\INV_Misc_Coin_01")

    elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then
        local _, _, xpAmount = string.find(msg, "(%d+)")
        if xpAmount then
            ShowLootMessage("+" .. xpAmount .. " EXP", "Interface\\Icons\\XP_Icon")
        else
            ShowLootMessage(msg, "Interface\\Icons\\XP_Icon")
        end
    end
end)