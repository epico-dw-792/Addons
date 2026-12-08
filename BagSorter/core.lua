-- -----------------------------------------------------
-- MİNİMAP BUTONU OLUŞTURMA (Sadece Görsel ve Tetikleyici)
-- -----------------------------------------------------
local sortBtn = CreateFrame("Button", "TBS_MinimapButton", Minimap)
sortBtn:SetWidth(32)
sortBtn:SetHeight(32)
sortBtn:SetFrameLevel(8)
sortBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local icon = sortBtn:CreateTexture(nil, "BACKGROUND")
icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10") 
icon:SetWidth(20)
icon:SetHeight(20)
icon:SetPoint("CENTER", sortBtn, "CENTER", -1, 1)

local border = sortBtn:CreateTexture(nil, "OVERLAY")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
border:SetWidth(54)
border:SetHeight(54)
border:SetPoint("TOPLEFT", sortBtn, "TOPLEFT", 0, 0)

sortBtn:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 52 - (80 * math.cos(math.rad(225))), (80 * math.sin(math.rad(225))) - 52)

sortBtn:SetMovable(true)
sortBtn:RegisterForDrag("RightButton")
sortBtn:SetScript("OnDragStart", function() this:StartMoving() end)
sortBtn:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)

sortBtn:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_LEFT")
    GameTooltip:AddLine("Bag Sorter")
    GameTooltip:AddLine("Left Click: Sort Bags", 1, 1, 1)
    GameTooltip:AddLine("Right Click (Hold): Move Button", 0.5, 0.5, 0.5)
    GameTooltip:Show()
end)
sortBtn:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

-- -----------------------------------------------------
-- GİZLİ TOOLTIP TARAYICISI
-- -----------------------------------------------------
local scanner = CreateFrame("GameTooltip", "TBS_TooltipScanner", nil, "GameTooltipTemplate")
scanner:SetOwner(WorldFrame, "ANCHOR_NONE")

-- "Quest Item" (1.12 GlobalStrings: ITEM_BIND_QUEST)
local QUEST_ITEM_TEXT = ITEM_BIND_QUEST or "Quest Item"

-- -----------------------------------------------------
-- ASIL SIRALAMA ALGORİTMASI VE KURALLAR
-- -----------------------------------------------------
local isSorting = false
local lastMoveTime = 0
local moveDelay = 0.25 

-- Sonsuz döngü korumaları
local MAX_STEPS = 200        -- bir sıralamada en fazla bu kadar adım (~50 sn)
local MAX_WAIT_TICKS = 20    -- kilitli (sunucu onayı bekleyen) eşya için en fazla ~5 sn bekle
local stepCount = 0
local waitTicks = 0
local failCount = {}         -- [bag*100+slot] = reddedilen taşıma sayısı
local targetCache = {}       -- [itemID] = hedef çanta (false = kural yok); her sıralamada sıfırlanır
local normalBags = {}        -- [bag] = true ise sıralamaya katılır

-- Sadece sırt çantası ve sıradan çantalar ("Container" / "Bag") sıralanır.
-- Ok kılıfı, mermi kesesi, ruh/bitki/büyü çantası gibi özel çantalara her eşya girmez:
-- eskiden "That item doesn't go in that container" hatasıyla sonsuz döngüye giriyordu.
local function IsNormalBag(bag)
    if bag == 0 then return true end
    if GetContainerNumSlots(bag) == 0 then return false end
    local link = GetInventoryItemLink("player", ContainerIDToInventoryID(bag))
    if not link then return false end
    local _, _, idString = string.find(link, "item:(%d+)")
    if not idString then return false end
    local _, _, _, _, bagType, bagSubType = GetItemInfo(tonumber(idString))
    return bagType == "Container" and bagSubType == "Bag"
end

local function GetItemTargetBag(bag, slot)
    local link = GetContainerItemLink(bag, slot)
    if not link then return nil end
    
    local _, _, idString = string.find(link, "item:(%d+)")
    if not idString then return nil end
    
    local itemID = tonumber(idString)
    local cached = targetCache[itemID]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end

    local itemName, _, rarity, _, itemType = GetItemInfo(itemID)
    
    if not itemName then return nil end

    -- 1.12: gizli tooltip'in sahibi her Hide()'da sıfırlanır; her taramada yeniden ata
    scanner:SetOwner(WorldFrame, "ANCHOR_NONE")
    scanner:ClearLines()
    scanner:SetBagItem(bag, slot)
    local isQuest = false
    for i = 1, scanner:NumLines() do
        local line = getglobal("TBS_TooltipScannerTextLeft" .. i)
        if line then
            local lineText = line:GetText()
            if lineText == QUEST_ITEM_TEXT then
                isQuest = true
                break
            end
        end
    end
    scanner:Hide()
    
    local target = nil
    if isQuest then target = 2
    elseif rarity == 0 then target = 0
    elseif itemType == "Armor" or itemType == "Weapon" then target = 1
    elseif itemType == "Trade Goods" then target = 3
    end

    targetCache[itemID] = target or false
    return target
end

local function FindSwapSlot(targetBag)
    for slot = 1, GetContainerNumSlots(targetBag) do
        if not GetContainerItemLink(targetBag, slot) then
            return slot
        end
    end
    for slot = 1, GetContainerNumSlots(targetBag) do
        local itsTarget = GetItemTargetBag(targetBag, slot)
        if itsTarget and itsTarget ~= targetBag then
            return slot
        end
    end
    return nil
end

-- dönüş: taşıma yapıldı mı, kilitli eşya yüzünden beklemek gerekiyor mu
local function DoSortStep()
    local waiting = false
    for bag = 0, 3 do
        if normalBags[bag] then
        for slot = 1, GetContainerNumSlots(bag) do
            local link = GetContainerItemLink(bag, slot)
            local key = bag * 100 + slot
            if link and (failCount[key] or 0) < 3 then
                local targetBag = GetItemTargetBag(bag, slot)
                if targetBag and targetBag ~= bag and normalBags[targetBag] then
                    local swapSlot = FindSwapSlot(targetBag)
                    if swapSlot then
                        local _, _, locked = GetContainerItemInfo(bag, slot)
                        local _, _, lockedTarget = GetContainerItemInfo(targetBag, swapSlot)
                        
                        if not locked and not lockedTarget then
                            PickupContainerItem(bag, slot)
                            PickupContainerItem(targetBag, swapSlot)
                            if CursorHasItem() then
                                -- Taşıma reddedildi: eşyayı yerine bırak, aynı eşyayı sonsuza dek deneme
                                ClearCursor()
                                failCount[key] = (failCount[key] or 0) + 1
                            end
                            return true 
                        else
                            waiting = true
                        end
                    end
                end
            end
        end
        end
    end
    return false, waiting
end

-- -----------------------------------------------------
-- BAĞIMSIZ ARKA PLAN MOTORU (Menü kapansa da durmaz)
-- -----------------------------------------------------
local sortEngine = CreateFrame("Frame")
sortEngine:Hide() -- sadece sıralama sırasında çalışır (gizli çerçevede OnUpdate çalışmaz)

local function FinishSorting(text)
    isSorting = false
    sortEngine:Hide()
    DEFAULT_CHAT_FRAME:AddMessage(text)
    
    for i = 1, NUM_CONTAINER_FRAMES do
        local frame = getglobal("ContainerFrame" .. i)
        if frame and frame:IsVisible() then
            ContainerFrame_Update(frame)
        end
    end
end

sortEngine:SetScript("OnUpdate", function()
    if not isSorting then
        this:Hide()
        return
    end
    
    if GetTime() - lastMoveTime >= moveDelay then
        lastMoveTime = GetTime()
        
        -- 1.12 savaşta eşya taşımaya izin verir, ama imleç oyuncunun kalsın: savaş bitene kadar bekle
        if UnitAffectingCombat("player") then return end
        -- Oyuncu imlecinde bir eşya tutuyorsa onu geri atma, bırakmasını bekle
        if CursorHasItem() then return end
        
        stepCount = stepCount + 1
        local moved, waiting = DoSortStep()
        if moved then
            waitTicks = 0
        elseif waiting and waitTicks < MAX_WAIT_TICKS then
            waitTicks = waitTicks + 1
        else
            FinishSorting("Bag sorting complete!")
            return
        end
        if stepCount >= MAX_STEPS then
            FinishSorting("Bag sorting stopped (step limit).")
        end
    end
end)

-- Bindings.xml (BAGSORTER_SORT) bu fonksiyonu çağırır; eskiden tanımlı değildi.
function TBS_StartSorting()
    if isSorting then return end
    isSorting = true
    stepCount = 0
    waitTicks = 0
    failCount = {}
    targetCache = {}
    for bag = 0, 3 do
        normalBags[bag] = IsNormalBag(bag)
    end
    lastMoveTime = GetTime()
    if UnitAffectingCombat("player") then
        DEFAULT_CHAT_FRAME:AddMessage("Sorting bags... (waiting until combat ends)")
    else
        DEFAULT_CHAT_FRAME:AddMessage("Sorting bags...")
    end
    sortEngine:Show()
end

BINDING_HEADER_BAGSORTER = "Bag Sorter"
BINDING_NAME_BAGSORTER_SORT = "Sort Bags"

-- -----------------------------------------------------
-- BUTON TIKLAMA (Sadece motoru tetikler)
-- -----------------------------------------------------
sortBtn:RegisterForClicks("LeftButtonUp")
sortBtn:SetScript("OnClick", function()
    TBS_StartSorting()
end)
