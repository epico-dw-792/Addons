BINDING_HEADER_INTERACT = 'Interact'

StaticPopupDialogs['INTERACT_WARNING'] = {
   text = 'Failed to load |cffffd200Interact|cffffffff. Follow the installation instructions to ensure proper installation.',
   button1 = 'Okay',
   timeout = 0,
   whileDead = true,
}

if not InteractNearest then
   StaticPopup_Show('INTERACT_WARNING')
end

function Interact(autoloot)
    if not InteractNearest then
        StaticPopup_Show('INTERACT_WARNING')
        return
    end

    InteractNearest(autoloot)
end

-- ------------------------------------------------------------------
-- This setup (epico-dw-792): "/interact key" binds the next key you press
-- to Interact, whatever name the game gives it. Made for keys of other
-- keyboard layouts, such as the Turkish "ç", that the Key Bindings window
-- may not take. "/interact key loot" binds it to Interact (auto-loot).
-- Esc cancels. The binding is saved like the Key Bindings window saves it.
-- ------------------------------------------------------------------

local function Say(msg)
    DEFAULT_CHAT_FRAME:AddMessage('|cffffd200Interact:|r ' .. msg)
end

local capture = CreateFrame('Frame', 'InteractKeyCapture', UIParent)
capture:SetAllPoints(UIParent)
capture:SetFrameStrata('FULLSCREEN_DIALOG')
capture:EnableKeyboard(true)
capture:Hide()

local hint = capture:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLarge')
hint:SetPoint('CENTER', UIParent, 'CENTER', 0, 120)

local MODIFIERS = { SHIFT = true, CTRL = true, ALT = true, LSHIFT = true, RSHIFT = true,
    LCTRL = true, RCTRL = true, LALT = true, RALT = true }

capture:SetScript('OnKeyDown', function()
    local key = arg1
    if not key or MODIFIERS[key] then return end
    this:Hide()
    if key == 'ESCAPE' then
        Say('cancelled, nothing was bound.')
        return
    end
    if key == 'UNKNOWN' then
        Say('the game does not know this key (it calls it UNKNOWN), so it cannot be bound in game. '
            .. 'Pick another key, or remap this key to another one outside the game.')
        return
    end
    if IsShiftKeyDown() then key = 'SHIFT-' .. key end
    if IsControlKeyDown() then key = 'CTRL-' .. key end
    if IsAltKeyDown() then key = 'ALT-' .. key end

    local action = this.action
    local old = GetBindingAction(key)
    if SetBinding(key, action) then
        SaveBindings(GetCurrentBindingSet())
        local text = 'the key "' .. key .. '" now does ' .. (action == 'Interact' and 'Interact' or 'Interact (auto-loot)') .. '.'
        if old and old ~= '' and old ~= action then
            text = text .. ' It was ' .. (getglobal('BINDING_NAME_' .. old) or old) .. ' before.'
        end
        Say(text)
    else
        Say('the game refused to bind "' .. key .. '". Try another key.')
    end
end)

local function CaptureKey(action)
    capture.action = action
    hint:SetText('Press the key for ' .. (action == 'Interact' and 'Interact' or 'Interact (auto-loot)')
        .. '\n|cffffffff(Esc cancels)|r')
    capture:Show()
end

-- /interact in a macro. "/interact loot" auto-loots, like the second binding.
-- "/interact key" and "/interact key loot" bind the next key you press.
SLASH_INTERACT1 = '/interact'
SlashCmdList['INTERACT'] = function(msg)
    msg = string.lower(msg or '')
    if msg == 'key' then
        CaptureKey('Interact')
    elseif msg == 'key loot' then
        CaptureKey('Interact (auto-loot)')
    elseif msg == 'loot' then
        Interact(1)
    else
        Interact(0)
    end
end
