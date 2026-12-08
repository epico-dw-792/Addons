local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    for i = 1, 7 do
        local chatFrame = getglobal("ChatFrame" .. i)
        -- Sadece çerçeve gerçekten varsa ayarı değiştir (Çökme koruması)
        if chatFrame then
            chatFrame:SetTimeVisible(15) 
        end
    end
end)