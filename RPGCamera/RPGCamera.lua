--[[
    RPG Camera 1.2

    The camera of a single-player RPG, on top of the UnitXP SP3 client mod:
    - with nothing selected it sits over your shoulder, low, and the world opens up beside you;
    - when you select something (a target, an NPC you talk to) or a fight starts, it glides
      behind you to the middle and rises a little, so you see what you chose;
    - when the target is gone and the fight is over it drifts back over the shoulder, after a
      moment's wait, so tabbing from one enemy to the next does not swing it about;
    - riding (moving at mount speed) it comes nearer the middle and a little higher;
    - on a flight path it stays in the middle (with Cinematic Travel's bars).

    And it moves with you, as in The Witcher or Skyrim:
    - walking and running it sways with your steps: up and down once a step, side to side once
      a stride, faster and wider the faster you go; riding, the slower beat of a gallop;
    - standing still it breathes, very slowly;
    - a hard hit shakes it for a moment; landing from a fall (or a jump) it dips and settles.

    The camera's place is moved with UnitXP SP3's own commands (side, height, pitch); without
    that mod this addon does nothing. How fast you move comes from SuperWoW's UnitPosition;
    without SuperWoW the movement keys are watched instead (and falls are not felt).
    Tune the camera with UnitXP's buttons (/unitxp): with nothing selected you set the shoulder
    camera, with something selected the one that looks at it, on a mount the riding one.

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local KEYS = { "h", "v", "p" }
-- the mod's commands, and the names UnitXP's own addon keeps the values under
local CMD = { h = "cameraHorizontalDisplacement", v = "cameraVerticalDisplacement", p = "cameraPitch" }
local UXKEY = { h = "cameraHorizontalDisplacement", v = "cameraHeight", p = "cameraPitch" }
-- the buttons and keys of UnitXP's addon that move the camera
local UX_FUNCS = { "UnitXP_SP3_leftPlayer", "UnitXP_SP3_rightPlayer", "UnitXP_SP3_raiseCameraHeight",
    "UnitXP_SP3_lowerCameraHeight", "UnitXP_SP3_cameraPitchUp", "UnitXP_SP3_cameraPitchDown",
    "UnitXP_SP3_resetCamera" }

local SHOULDER = 0.66   -- a first guess: six presses of UnitXP's "Left Player"
local RISE = 0.33       -- how much higher the camera looks at what you chose
local POLL = 0.2        -- seconds between looks at what is going on

-- how it moves with you (yards, and UnitXP's pitch units); one table, so few upvalues
local K = {
    -- 1.2: less than half of 1.1's; a close camera made 1.1's steps look like a boat
    BOB_V = 0.02,       -- up and down, once a step, at running speed
    SWAY_H = 0.016,     -- side to side, once a stride
    NOD_P = 0.0012,     -- the camera nods a little with the step
    RUN = 7,            -- running speed, yards a second
    RIDE_FAST = 9.4,    -- faster than this for a while: riding
    BREATH_V = 0.005, BREATH_H = 0.0035,
    SHAKE_H = 0.05, SHAKE_V = 0.035,   -- a hard hit
    LAND = 0.9,         -- yards a second into the spring after ten yards' fall
    DIP_W = 12, DIP_Z = 0.55,   -- landing: a damped spring
}
K.DIP_WD = K.DIP_W * math.sqrt(1 - K.DIP_Z * K.DIP_Z)

local mmin, mmax, mabs, msin, mcos, msqrt, mexp = math.min, math.max, math.abs, math.sin, math.cos, math.sqrt, math.exp
local PI = math.pi
local tgetn = table.getn

local DB
local base = { h = 0, v = 0, p = 0 }   -- where the camera stands (the pose, or on its way to one)
local fx = { h = 0, v = 0, p = 0 }     -- how it moves with you, on top of that
local sent = { h = 0, v = 0, p = 0 }   -- what the mod was last told
local mode                             -- "idle", "focus", "ride", "travel"
local anim                             -- { from, to, t, d }
local idleSince                        -- since when nothing has been selected
local ready, noMod

-- movement
local speed, vz = 0, 0
local lastX, lastY, lastZ, sampleT = nil, nil, nil, 0
local fastT, slowT, riding = 0, 0, false
local zPeak, zPeakT, fallT, falling = nil, 0, 0, false
local keys = { fwd = false, back = false, left = false, right = false, auto = false, walk = false }
-- the motion itself
local phase, stride, still, clock = 0, 0, 0, 0
local shakeK, shakeT, shakeLeft = 0, 0, 0
-- landing: the spring is worked out from the moment of landing (the same at any frame rate)
local dipA, dipT = 0, nil

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffd8b070RPG Camera:|r " .. msg)
end

local function HasMod()
    return pcall(UnitXP, "nop", "nop") == true
end

local function Copy(t)
    return { h = t.h or 0, v = t.v or 0, p = t.p or 0 }
end

local function Clamp(x, lo, hi) return mmax(lo, mmin(hi, x)) end

-- ------------------------------------------------------------
-- telling the mod
-- ------------------------------------------------------------

local function Send(k, value)
    local ok, res = pcall(UnitXP, CMD[k], "set", value)
    if ok then sent[k] = tonumber(res) or value end
end

-- the pose plus the motion; UnitXP's addon remembers the pose (its buttons start from there)
local function Apply(force)
    local u = type(UnitXP_SP3_Addon) == "table" and UnitXP_SP3_Addon
    for i = 1, 3 do
        local k = KEYS[i]
        local want = base[k] + fx[k]
        if force or mabs(want - sent[k]) > 0.0004 then Send(k, want) end
        if u then u[UXKEY[k]] = base[k] end
    end
end

local function Pose(m)
    if m == "focus" then return DB.focus end
    if m == "ride" then return DB.ride end
    if m == "travel" then return { h = 0, v = DB.idle.v, p = DB.idle.p } end
    return DB.idle
end

local function Go(m, seconds)
    mode = m
    anim = { from = Copy(base), to = Copy(Pose(m)), t = 0, d = mmax(0.01, seconds or 0.01) }
end

local function Glide(elapsed)
    if not anim then return end
    anim.t = anim.t + elapsed
    local x = mmin(1, anim.t / anim.d)
    local e = x * x * (3 - 2 * x)   -- slow at both ends
    for i = 1, 3 do
        local k = KEYS[i]
        base[k] = anim.from[k] + (anim.to[k] - anim.from[k]) * e
    end
    if x >= 1 then anim = nil end
end

-- ------------------------------------------------------------
-- how fast you go, and falling
-- ------------------------------------------------------------

local function KeySpeed()
    local moving = keys.fwd or keys.back or keys.left or keys.right or keys.auto
    if not moving then return 0 end
    return keys.walk and 2.5 or K.RUN
end

local function Measure(dt)
    sampleT = sampleT + dt
    if sampleT < 0.05 then return end
    local s
    local x, y, z
    if UnitPosition then x, y, z = UnitPosition("player") end
    if x and y and z then
        if lastX then
            local dx, dy = x - lastX, y - lastY
            s = msqrt(dx * dx + dy * dy) / sampleT
            vz = (z - lastZ) / sampleT
            if s > 60 or mabs(vz) > 80 then s, vz = 0, 0 end   -- a loading screen, a teleport
        end
        lastX, lastY, lastZ = x, y, z
        -- falling: the highest point of the last moments, and the landing
        local now = GetTime()
        if not zPeak or z > zPeak or (not falling and now - zPeakT > 1.5) then zPeak, zPeakT = z, now end
        if vz < -5.5 then
            fallT = fallT + sampleT
            falling = true
        elseif falling and vz > -1 then
            local height = zPeak - z
            if fallT >= 0.1 and height > 0.8 and DB.shake then
                local amp = K.LAND * Clamp(height / 10, 0.15, 1) / K.DIP_WD
                local left = dipT and dipA * mexp(-K.DIP_Z * K.DIP_W * dipT) or 0
                if amp > left then dipA, dipT = amp, 0 end
            end
            falling, fallT = false, 0
            zPeak, zPeakT = z, now
        end
    else
        s = KeySpeed()
    end
    if s then speed = speed + (s - speed) * mmin(1, sampleT * 8) end
    -- riding: mount speed for a while; it ends after a while slower
    if speed > K.RIDE_FAST then fastT = fastT + sampleT else fastT = 0 end
    if speed < 6 then slowT = slowT + sampleT else slowT = 0 end
    if fastT > 0.8 then riding = true elseif slowT > 1.5 then riding = false end
    sampleT = 0
end

-- without SuperWoW: the movement keys
local function HookMovement()
    local function hook(name, fn)
        local orig = getglobal(name)
        if type(orig) ~= "function" then return end
        setglobal(name, function(a1, a2, a3)
            fn()
            return orig(a1, a2, a3)
        end)
    end
    hook("MoveForwardStart", function() keys.fwd = true keys.auto = false end)
    hook("MoveForwardStop", function() keys.fwd = false end)
    hook("MoveBackwardStart", function() keys.back = true keys.auto = false end)
    hook("MoveBackwardStop", function() keys.back = false end)
    hook("StrafeLeftStart", function() keys.left = true end)
    hook("StrafeLeftStop", function() keys.left = false end)
    hook("StrafeRightStart", function() keys.right = true end)
    hook("StrafeRightStop", function() keys.right = false end)
    hook("ToggleAutoRun", function() keys.auto = not keys.auto end)
    hook("ToggleRun", function() keys.walk = not keys.walk end)
end

-- ------------------------------------------------------------
-- the motion
-- ------------------------------------------------------------

local function Motion(dt)
    dt = mmin(dt, 0.05)
    clock = clock + dt
    fx.h, fx.v, fx.p = 0, 0, 0
    if not DB.on or mode == "travel" then
        stride, still, dipT, shakeLeft = 0, 0, nil, 0
        return
    end
    local dead = UnitIsDeadOrGhost("player") and not UnitIsGhost("player")

    -- steps: up and down once a step, side to side once a stride
    local amount = 0
    local steps = Clamp(0.85 + speed * 0.27, 1.3, 2.9)
    if speed > 0.6 and not dead then
        amount = Clamp(speed / K.RUN, 0, 1.15) * DB.sway
        if riding then
            amount = 0.7 * DB.sway
            steps = 2.1   -- a gallop
        end
    end
    stride = stride + (amount - stride) * mmin(1, dt * 5)
    phase = phase + dt * steps * PI
    if phase > 2 * PI then phase = phase - 2 * PI end
    fx.v = fx.v + K.BOB_V * stride * mcos(2 * phase)
    fx.h = fx.h + K.SWAY_H * stride * msin(phase)
    fx.p = fx.p + K.NOD_P * stride * mcos(2 * phase + 0.8)

    -- standing still, nothing going on: breathing
    local calm = DB.breathe and speed < 0.3 and mode == "idle" and not dead
    still = still + ((calm and 1 or 0) - still) * mmin(1, dt * (calm and 0.6 or 4))
    fx.v = fx.v + K.BREATH_V * still * msin(clock * 2 * PI * 0.21)
    fx.h = fx.h + K.BREATH_H * still * msin(clock * 2 * PI * 0.13 + 1.3)

    -- a hard hit
    if shakeLeft > 0 then
        shakeLeft = mmax(0, shakeLeft - dt)
        local k = shakeK * (shakeLeft / shakeT)
        fx.h = fx.h + K.SHAKE_H * k * msin(clock * 53)
        fx.v = fx.v + K.SHAKE_V * k * msin(clock * 41 + 1)
    end

    -- landing: it dips and settles
    if dipT then
        dipT = dipT + dt
        fx.v = fx.v - dipA * mexp(-K.DIP_Z * K.DIP_W * dipT) * msin(K.DIP_WD * dipT)
        if dipT > 1.2 then dipT = nil end
    end
end

local function Hit(flags, amount)
    if not DB.shake or not amount or amount <= 0 then return end
    local most = UnitHealthMax("player") or 0
    if most <= 0 then return end
    local share = amount / most
    if share < 0.06 then return end
    local k = Clamp(share * 4, 0.3, 1)
    if flags == "CRITICAL" or flags == "CRUSHING" then k = mmin(1, k * 1.4) end
    shakeK = mmax(k, shakeLeft > 0 and shakeK * (shakeLeft / shakeT) or 0)
    shakeT, shakeLeft = 0.35, 0.35
end

-- ------------------------------------------------------------
-- what is going on
-- ------------------------------------------------------------

local function Selected()
    if UnitExists("npc") then return true end   -- talking to someone, or reading a quest board
    if not UnitExists("target") or UnitIsUnit("target", "player") then return false end
    -- a fallen enemy you still have selected (to loot it) does not hold the camera
    if UnitIsDead and UnitIsDead("target") then return false end
    if DB.who == "enemy" then return UnitCanAttack("player", "target") and true or false end
    return true
end

local function Wanted()
    if UnitOnTaxi and UnitOnTaxi("player") then return "travel" end
    if UnitIsDeadOrGhost("player") then return "idle" end
    if UnitAffectingCombat("player") or Selected() then return "focus" end
    if riding then return "ride" end
    return "idle"
end

local function Look()
    if not DB.on then return end
    local want = Wanted()
    if want ~= "focus" and mode == "focus" then
        -- wait a moment: the next enemy may be selected right away
        idleSince = idleSince or GetTime()
        if GetTime() - idleSince < DB.delay then return end
    else
        idleSince = nil
    end
    if want ~= mode then
        Go(want, want == "focus" and DB.inT or DB.outT)
    end
end

-- ------------------------------------------------------------
-- tuning with UnitXP's buttons
-- ------------------------------------------------------------

-- the player moved the camera with UnitXP's buttons or keys: that is the camera of this moment
local function Adopt()
    if not ready or not DB.on then return end
    local u = UnitXP_SP3_Addon
    if type(u) ~= "table" then return end
    anim = nil
    local pose = Pose(mode)
    if mode == "travel" then pose = DB.idle end
    for i = 1, 3 do
        local k = KEYS[i]
        local x = tonumber(u[UXKEY[k]])
        if x then
            base[k] = x
            sent[k] = x
            -- on a flight the middle is kept; only height and pitch are the shoulder camera's
            if mode ~= "travel" or k ~= "h" then pose[k] = x end
        end
    end
end

local FirstPose   -- defined with the settings

-- UnitXP's "Reset Camera" puts everything at 0, which is the middle: here it means
-- "back to the first camera" of the moment (over the shoulder, or looking at a target)
local function ResetPose()
    if not ready or not DB.on then return end
    anim = nil
    -- the mod is at 0 now: glide from there
    local u = type(UnitXP_SP3_Addon) == "table" and UnitXP_SP3_Addon or {}
    for i = 1, 3 do
        local k = KEYS[i]
        local x = tonumber(u[UXKEY[k]]) or 0
        base[k], sent[k] = x, x
    end
    local m = mode == "travel" and "idle" or (mode or "idle")
    DB[m] = FirstPose(m)
    Go(mode or "idle", 0.5)
    Print(m == "focus" and "the target camera is back to its first setting."
        or m == "ride" and "the riding camera is back to its first setting."
        or "the shoulder camera is back to its first setting.")
end

local function HookUnitXP()
    for i = 1, tgetn(UX_FUNCS) do
        local name = UX_FUNCS[i]
        local orig = getglobal(name)
        if type(orig) == "function" then
            local after = name == "UnitXP_SP3_resetCamera" and ResetPose or Adopt
            setglobal(name, function(a1, a2, a3)
                local r = orig(a1, a2, a3)
                after()
                return r
            end)
        end
    end
end

-- ------------------------------------------------------------
-- settings
-- ------------------------------------------------------------

local function RideOf(idle) return { h = idle.h * 0.35, v = idle.v + 0.2, p = idle.p } end

-- the first camera of each moment, on the shoulder the player chose
FirstPose = function(m)
    local side = (DB and DB.idle and DB.idle.h < 0) and -1 or 1
    local idle = { h = SHOULDER * side, v = 0, p = 0 }
    if m == "focus" then return { h = 0, v = RISE, p = 0 } end
    if m == "ride" then return RideOf(idle) end
    return idle
end

local function Defaults()
    local u = type(UnitXP_SP3_Addon) == "table" and UnitXP_SP3_Addon or {}
    local h = tonumber(u.cameraHorizontalDisplacement) or 0
    local v = tonumber(u.cameraHeight) or 0
    local p = tonumber(u.cameraPitch) or 0
    if mabs(h) < 0.05 then h = SHOULDER end   -- a camera in the middle: start over the right shoulder
    local idle = { h = h, v = v, p = p }
    return {
        on = true,
        who = "all",       -- "all": anything you select; "enemy": only what you can attack
        inT = 0.6,         -- seconds to the middle
        outT = 1.0,        -- seconds back over the shoulder
        delay = 1.0,       -- seconds with nothing selected before it goes back
        sway = 1,          -- how much it sways with your steps (0: not at all, 2: twice as much)
        breathe = true,    -- standing still, it breathes
        shake = true,      -- hard hits and landings are felt
        idle = idle,
        focus = { h = 0, v = v + RISE, p = p },
        ride = RideOf(idle),
    }
end

local function InitDB()
    if type(RPGCameraDB) ~= "table" or type(RPGCameraDB.idle) ~= "table" or type(RPGCameraDB.focus) ~= "table" then
        RPGCameraDB = Defaults()
    end
    DB = RPGCameraDB
    if type(DB.ride) ~= "table" then DB.ride = RideOf(DB.idle) end   -- 1.0 had no riding camera
    -- 1.2: UnitXP's Reset Camera used to leave a camera at 0 (in the middle); put those back once
    if not DB.fix12 then
        DB.fix12 = true
        local function zero(t) return t.h == 0 and t.v == 0 and t.p == 0 end
        if zero(DB.idle) then DB.idle = { h = SHOULDER, v = 0, p = 0 } end
        if zero(DB.focus) then DB.focus = { h = 0, v = RISE, p = 0 } end
        if zero(DB.ride) then DB.ride = RideOf(DB.idle) end
    end
    local d = Defaults()
    for k, v in pairs(d) do if DB[k] == nil then DB[k] = v end end
end

local function Show(t) return string.format("side %.2f, height %.2f, pitch %.3f", t.h, t.v, t.p) end

local function Status()
    Print((DB.on and "on" or "off") .. ", now " .. (mode or "-") .. ". Selecting: "
        .. (DB.who == "enemy" and "only enemies" or "anything") .. ".")
    DEFAULT_CHAT_FRAME:AddMessage("  over the shoulder: " .. Show(DB.idle))
    DEFAULT_CHAT_FRAME:AddMessage("  looking at a target: " .. Show(DB.focus))
    DEFAULT_CHAT_FRAME:AddMessage("  riding: " .. Show(DB.ride))
    DEFAULT_CHAT_FRAME:AddMessage(string.format("  sway %.1f, breathing %s, hits and landings %s%s", DB.sway,
        DB.breathe and "on" or "off", DB.shake and "on" or "off",
        UnitPosition and "" or " (falls need SuperWoW)"))
end

function RPGCamera_Swap()
    if not DB then return end
    DB.idle.h = -DB.idle.h
    DB.focus.h = -DB.focus.h
    DB.ride.h = -DB.ride.h
    if ready then Go(mode or "idle", DB.inT) end
    Print(DB.idle.h >= 0 and "over the right shoulder." or "over the left shoulder.")
end

function RPGCamera_Toggle()
    if not DB then return end
    DB.on = not DB.on
    if ready then Go("idle", DB.outT) end
    if not DB.on then mode = nil end
    Print(DB.on and "on." or "off: the camera stays over the shoulder, and still.")
end

BINDING_HEADER_RPGCAMERA = "RPG Camera"
BINDING_NAME_RPGCAMERA_SWAP = "Swap shoulder"
BINDING_NAME_RPGCAMERA_TOGGLE = "RPG Camera on/off"

local function OnOff(rest, now)
    if rest == "on" then return true elseif rest == "off" then return false end
    return not now
end

SLASH_RPGCAMERA1 = "/rpgcam"
SLASH_RPGCAMERA2 = "/rpgcamera"
SlashCmdList["RPGCAMERA"] = function(msg)
    if not DB then return end
    if noMod then
        Print("needs the UnitXP SP3 client mod; without it the camera cannot be moved.")
        return
    end
    local _, _, cmd, rest = string.find(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd == "on" or cmd == "off" then
        if DB.on ~= (cmd == "on") then RPGCamera_Toggle() end
    elseif cmd == "swap" then
        RPGCamera_Swap()
    elseif cmd == "enemy" or cmd == "all" then
        DB.who = cmd
        Print(cmd == "enemy" and "only enemies you select bring the camera to the middle."
            or "anything you select brings the camera to the middle.")
    elseif cmd == "speed" and tonumber(rest) then
        local s = Clamp(tonumber(rest), 0.2, 3)
        DB.inT, DB.outT = s, s * 1.6
        Print(string.format("%.1f seconds to the middle, %.1f back.", DB.inT, DB.outT))
    elseif cmd == "wait" and tonumber(rest) then
        DB.delay = Clamp(tonumber(rest), 0, 5)
        Print(string.format("waits %.1f seconds before going back over the shoulder.", DB.delay))
    elseif cmd == "sway" then
        if tonumber(rest) then DB.sway = Clamp(tonumber(rest), 0, 2)
        elseif rest == "off" then DB.sway = 0
        elseif rest == "on" then DB.sway = 1 end
        Print(DB.sway > 0 and string.format("sways with your steps (%.1f).", DB.sway) or "no swaying.")
    elseif cmd == "breathe" then
        DB.breathe = OnOff(rest, DB.breathe)
        Print(DB.breathe and "breathes when you stand still." or "stands still when you do.")
    elseif cmd == "shake" then
        DB.shake = OnOff(rest, DB.shake)
        Print(DB.shake and "hard hits and landings are felt." or "no shaking.")
    elseif cmd == "calm" then
        DB.sway, DB.breathe, DB.shake = 0, false, false
        Print("no motion at all: only the shoulder and the middle.")
    elseif cmd == "reset" then
        local keepOn = DB.on
        RPGCameraDB = nil
        InitDB()
        DB.idle = { h = SHOULDER, v = 0, p = 0 }
        DB.focus = { h = 0, v = RISE, p = 0 }
        DB.ride = RideOf(DB.idle)
        DB.on = keepOn
        DB.fix12 = true
        Go(mode or "idle", DB.inT)
        Print("back to the first settings.")
    else
        Status()
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam on | off | swap | enemy | all | speed <0.2-3> | wait <0-5> | reset")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam sway <0-2> | breathe on|off | shake on|off | calm (no motion)")
        DEFAULT_CHAT_FRAME:AddMessage("  Tune it with /unitxp: with nothing selected you set the shoulder camera,"
            .. " with something selected the one that looks at it, on a mount the riding one.")
    end
end

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

local f = CreateFrame("Frame", "RPGCameraFrame")
local startAt, pollT = nil, 0
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("UNIT_COMBAT")
f:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
        InitDB()
        if not HasMod() then
            noMod = true
            f:Hide()
            return
        end
        -- UnitXP's addon puts back its saved camera on login (and a loading screen may reset the
        -- mod): take over, or put the camera back where it belongs, a moment later
        startAt = GetTime() + 0.5
        lastX, speed, vz, falling, riding = nil, 0, 0, false, false
    elseif not ready or not DB.on then
        return
    elseif event == "UNIT_COMBAT" then
        if arg1 == "player" and arg2 == "WOUND" then Hit(arg3, tonumber(arg4)) end
    else
        -- selecting something, or a fight: no waiting for the next look
        Look()
    end
end)
f:SetScript("OnUpdate", function()
    local elapsed = arg1 or 0
    if startAt then
        if GetTime() < startAt then return end
        startAt = nil
        if not ready then
            local u = type(UnitXP_SP3_Addon) == "table" and UnitXP_SP3_Addon or {}
            base = { h = tonumber(u[UXKEY.h]) or 0, v = tonumber(u[UXKEY.v]) or 0, p = tonumber(u[UXKEY.p]) or 0 }
            sent = Copy(base)
            HookUnitXP()
            if not UnitPosition then HookMovement() end
            ready = true
        end
        Go(DB.on and Wanted() or "idle", 0.8)
        Glide(0)
        Apply(true)   -- also puts the camera back after a loading screen
    end
    if not ready then return end
    Measure(elapsed)
    pollT = pollT + elapsed
    if pollT >= POLL then
        pollT = 0
        Look()
    end
    Glide(elapsed)
    Motion(elapsed)
    Apply(false)
end)
