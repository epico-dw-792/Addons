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

-- -----------------------------------------------------
-- ASIL SIRALAMA ALGORİTMASI VE KURALLAR
-- -----------------------------------------------------
local isSorting = false
local lastMoveTime = 0
local moveDelay = 0.25 

local function GetItemTargetBag(bag, slot)
    local link = GetContainerItemLink(bag, slot)
    if not link then return nil end
    
    local _, _, idString = string.find(link, "item:(%d+)")
    if not idString then return nil end
    
    local itemID = tonumber(idString)
    local itemName, _, rarity, _, itemType = GetItemInfo(itemID)
    
    if not itemName then return nil end

    scanner:ClearLines()
    scanner:SetBagItem(bag, slot)
    local isQuest = false
    for i = 1, scanner:NumLines() do
        local line = getglobal("TBS_TooltipScannerTextLeft" .. i)
        if line then
            local lineText = line:GetText()
            if lineText == "Quest Item" then
                isQuest = true
                break
            end
        end
    end
    
    if isQuest then return 2 end 
    if rarity == 0 then return 0 end 
    if itemType == "Armor" or itemType == "Weapon" then return 1 end 
    if itemType == "Trade Goods" then return 3 end 
    
    return nil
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

local function DoSortStep()
    for bag = 0, 3 do
        for slot = 1, GetContainerNumSlots(bag) do
            local link = GetContainerItemLink(bag, slot)
            if link then
                local targetBag = GetItemTargetBag(bag, slot)
                if targetBag and targetBag ~= bag then
                    local swapSlot = FindSwapSlot(targetBag)
                    if swapSlot then
                        local _, _, locked = GetContainerItemInfo(bag, slot)
                        local _, _, lockedTarget = GetContainerItemInfo(targetBag, swapSlot)
                        
                        if not locked and not lockedTarget then
                            PickupContainerItem(bag, slot)
                            PickupContainerItem(targetBag, swapSlot)
                            return true 
                        end
                    end
                end
            end
        end
    end
    return false 
end

-- -----------------------------------------------------
-- BAĞIMSIZ ARKA PLAN MOTORU (Menü kapansa da durmaz)
-- -----------------------------------------------------
local sortEngine = CreateFrame("Frame")
sortEngine:Show()

sortEngine:SetScript("OnUpdate", function()
    if not isSorting then return end
    
    if GetTime() - lastMoveTime >= moveDelay then
        lastMoveTime = GetTime()
        
        if CursorHasItem() then 
            ClearCursor() 
        end
        
        local moved = DoSortStep()
        if not moved then
            isSorting = false
            DEFAULT_CHAT_FRAME:AddMessage("Bag sorting complete!")
            
            for i = 1, NUM_CONTAINER_FRAMES do
                local frame = getglobal("ContainerFrame" .. i)
                if frame and frame:IsVisible() then
                    ContainerFrame_Update(frame)
                end
            end
        end
    end
end)

-- -----------------------------------------------------
-- BUTON TIKLAMA (Sadece motoru tetikler)
-- -----------------------------------------------------
sortBtn:RegisterForClicks("LeftButtonUp")
sortBtn:SetScript("OnClick", function()
    if not isSorting then
        isSorting = true
        lastMoveTime = GetTime()
        DEFAULT_CHAT_FRAME:AddMessage("Sorting bags...")
    end
end)