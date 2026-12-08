local fontPath = "Fonts\\FRIZQT__.TTF" -- FIX: Uzantı büyük harfe çevrildi
local fontSize = 15

-- Kitaplar ve yerden okunan notlar için
if ItemTextFontNormal then
    -- 3. parametre "" (boş) bırakıldı, böylece okuma metinleri gölgesiz/temiz görünür
    ItemTextFontNormal:SetFont(fontPath, fontSize, "")
end

-- Posta kutusundaki mektuplar için
if MailTextFontNormal then
    MailTextFontNormal:SetFont(fontPath, fontSize, "")
end