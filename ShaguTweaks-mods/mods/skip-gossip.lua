local L, T = ShaguTweaks.L, ShaguTweaks.T

local module = ShaguTweaks:register({
    title = T["Skip Gossip Text"],
    description = T["Skip gossip text when interacting with NPCs unless holding shift."],
    expansions = { ["vanilla"] = true, ["tbc"] = nil },
    category = nil,
    enabled = nil,
})

module.enable = function(self)
    local actions = CreateFrame("Frame", nil, UIParent)

    local professions = {
        "battlemaster",
        "taxi",
        "trainer",
        "vendor",
        "banker",
    }

    local phrases = {
        -- Bank
        "I would like to check my deposit box",

        -- Vanilla
        "Teleport me to the Molten Core",

        -- Turtle WoW
        -- Alliance
        "Please open a portal to Alah'Thalas",
        "Please open a portal to Stormwind",
        -- Horde
        "Open a portal to Amani'Alor",

        -- ruRU
        "Я хотел бы проверить свою ячейку.", -- Bank
        "*Прикоснуться к нестабильному кристаллу Провала.*", -- MC entrance
        "*Положить руку на сферу.*", -- BWL entrance
        --"Thank you, Stable Master. Please take the animal.", -- AV quest locales_broadcast_text id6681
        "Благодарю тебя. Пожалуйста, возьми питомца.", -- AV quest locales_broadcast_text id6681
        "С удовольствием. Уж очень они воняют!", -- AV quest
        "Конфета или Жизнь!",
    }

    local ignore = {
        -- npcs named here will be ignored
        "Goblin Brainwashing Device",
    }

    -- remove spaces and ascii punctuation only: "%W" also removed every
    -- non-latin letter, so ruRU phrases became "" and matched any title
    local function simplify(text)
        if not text then return "" end
        local result = string.gsub(text, "[%s%p%c]", "")
        return result
    end

    -- innkeepers and flight masters known to pfQuest
    -- (the same data InnkeeperRumors uses to add its rumors choice)
    local servicenpcs
    local function IsServiceNPC(name)
        if not name then return nil end
        if not servicenpcs then
            servicenpcs = {}
            local units = pfDB and pfDB["units"]
            local meta = pfDB and pfDB["meta"]
            if type(units) == "table" and type(meta) == "table" then
                local loc, vp = units["loc"], units["enUS-vanillaplus"]
                for _, cat in pairs({ "innkeeper", "flight" }) do
                    if type(meta[cat]) == "table" then
                        for id in pairs(meta[cat]) do
                            local n = type(vp) == "table" and vp[id]
                            if type(n) ~= "string" or n == "_" then n = type(loc) == "table" and loc[id] end
                            if type(n) == "string" then servicenpcs[n] = true end
                        end
                    end
                end
            end
        end
        return servicenpcs[name]
    end

    -- InnkeeperRumors (loaded before this file runs its enable) adds a
    -- "rumors" choice to innkeeper and flight master gossip, in GossipFrame
    -- and in ImmersiveDialogUI's DGossipFrame: never skip those NPCs then.
    local rumors = IsAddOnLoaded("InnkeeperRumors")

    local function KeepGossip(name, opts)
        -- quests to accept or to turn in would be skipped unseen
        if GetGossipAvailableQuests() or GetGossipActiveQuests() then return true end

        if rumors then
            for i = 2, table.getn(opts), 2 do
                local typ = string.lower(opts[i] or "")
                if typ == "binder" or typ == "taxi" then return true end
            end
            if IsServiceNPC(name) then return true end
        end

        return nil
    end

    function actions:Gossip()
        if actions.gossip then
            -- GossipFrame is not updated when ImmersiveDialogUI shows the gossip
            local name = UnitName("npc") or GossipFrameNpcNameText:GetText()
            local opts = { GetGossipOptions() } -- title1, type1, title2, type2, ...

            if name then
                for _, npc in pairs(ignore) do
                    if name == npc then
                        return true
                    end
                end
            end

            if KeepGossip(name, opts) then return true end

            -- select at most one option, then stop
            local index = 0
            for i = 1, table.getn(opts), 2 do
                index = index + 1
                local title, typ = opts[i], opts[i + 1]
                if typ == "gossip" then
                    title = simplify(title)
                    if title ~= "" then
                        for _, phrase in pairs(phrases) do
                            if simplify(phrase) == title then
                                SelectGossipOption(index)
                                return
                            end
                        end
                    end
                else
                    for _, profession in pairs(professions) do
                        if profession == typ then
                            SelectGossipOption(index)
                            return
                        end
                    end
                end
            end

        end
    end

    actions:RegisterEvent("GOSSIP_SHOW")
    actions:RegisterEvent("GOSSIP_CLOSED")

    actions:SetScript("OnEvent", function()
        if (event == "GOSSIP_SHOW") then
            actions.gossip = true
            if not IsShiftKeyDown() then
                actions:Gossip()
            end
        elseif (event == "GOSSIP_CLOSED") then
            actions.gossip = nil
        end
    end)
end