--[[
    RPG Camera 1.8

    The camera of a single-player RPG, on top of the UnitXP SP3 client mod:
    - with nothing selected it sits over your shoulder, low, and the world opens up beside you;
    - when you select something (a target, an NPC you talk to) or a fight starts, it glides
      behind you to the middle, rises a little and draws back two mouse-wheel steps, so you see
      what you chose and what is around it; when it is over the camera goes back to exactly the
      camera you had before (its angle and distance);
    - after a fight it waits a few seconds before going back (looting, the next pull);
      selecting a critter (a rabbit, a squirrel) changes nothing;
    - in an inn or a city it comes nearer and a little lower (never into you);
    - ImmersiveDialogUI's two cameras are yours: in a conversation, and after it until you leave
      the one you talked to, RPG Camera does not move the camera's distance; and it only ever
      zooms in a camera view of its own (3), never in ImmersiveDialogUI's (2 and 5), so your saved
      dialog and default cameras stay as you saved them;
    - when the target is gone and the fight is over it drifts back over the shoulder, after a
      moment's wait, so tabbing from one enemy to the next does not swing it about;
    - riding (moving at mount speed) it comes nearer the middle, a little higher and farther back;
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
local ZOOM = 2         -- 1.5: mouse-wheel steps farther back while it looks at what you chose
local RIDE_ZOOM = 3    -- 1.5: farther back on a mount
local REST_ZOOM = 2.5  -- 1.6: nearer in an inn or a city (never nearer than NEAREST; 1.5's 1 hardly showed)
local NEAREST = 4      -- yards: the inn camera never comes nearer than this
local DROP = 0.12      -- 1.5: how much lower the inn camera is
local AFTER_FIGHT = 5  -- 1.5: seconds the fight camera stays after the fight
local HOME = 4         -- 1.7: the camera view that keeps your own camera while a target's camera is on
local WORK = 3         -- 1.7: the camera view RPG Camera zooms in (2 and 5 are ImmersiveDialogUI's)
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
local mode                             -- "idle", "focus", "ride", "rest", "travel"
local fightAt = 0                      -- 1.5: GetTime() when you were last in a fight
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
    if m == "rest" then return DB.rest end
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
-- 1.3: drawing back while looking at a target
-- ------------------------------------------------------------
-- 1.5: the distance changes by whole mouse-wheel steps: DB.zoom out for a target or a fight,
-- DB.rideZoom out on a mount, DB.restZoom in at an inn or in a city. DB.zoomed: how many steps it
-- is out (in, below 0) now; kept over /reload and logout.
-- A target or a fight is short, so the camera you had before it is kept in view 4 (SaveView: its
-- angle and its distance) and put back exactly when it is over. A ride or a stay in a city is
-- long and you turn the camera meanwhile, so there only the steps are undone and the angle stays
-- where you left it.
-- 1.8: a step is not one jump left to the game's own zoom: it is made frame by frame on the same
-- curve and in the same time as the glide (slow at both ends), so rising and drawing back are one
-- movement. The game's zoom speed is not touched any more.
-- 1.7: ImmersiveDialogUI's views. Its "Set Dialog Camera" is view 2 and "Set Default Camera"
-- view 5; it turns to 2 when a conversation opens and to 5 when it closes. RPG Camera:
-- - never zooms while a camera view other than its own is on: before a step the camera as it is
--   is copied into view 3 and view 3 is turned to (the same camera, nothing moves), so whatever
--   the game does with the view that is on, 2 and 5 are never touched;
-- - does nothing in a conversation, and after a camera view of someone else's (the dialog
--   camera, its default camera, the Home and End keys) leaves the camera alone until the
--   target's camera is over: no steps owed, no old camera put back.

local activeView   -- the camera view on now, as far as RPG Camera saw (nil: not known)
local ours         -- RPG Camera itself is turning to or saving a view
local held         -- someone else's camera view came: hands off until the target's camera ends
local zanim        -- 1.8: a step being made: { d = all of it, done = so far, t, dur }

local function MyView(n, save)
    ours = true
    if save then
        if SaveView then SaveView(n) end
    else
        if SetView then SetView(n) end
    end
    ours = nil
end

-- the camera as it is, now in RPG Camera's own view
local function IntoWork()
    if activeView == WORK then return end
    MyView(WORK, true)
    MyView(WORK)
end

local speedUntil
local function SpeedBack()
    speedUntil = nil
    if DB and DB.speed0 then
        pcall(SetCVar, "cameraDistanceMoveSpeed", DB.speed0)
        DB.speed0 = nil
    end
end

local function ZoomBy(x)
    if mabs(x) < 0.0005 then return end
    if x > 0 then
        if CameraZoomOut then CameraZoomOut(x) end
    else
        if CameraZoomIn then CameraZoomIn(-x) end
    end
end

-- start a step of d (out, in below 0), in the time the glide still has (or seconds)
local function Step(d, seconds)
    if mabs(d) < 0.01 then return end
    IntoWork()
    local left = 0
    if zanim then left = zanim.d - zanim.done end   -- what an earlier step had still to do
    local dur = seconds or 0.6
    if anim and anim.d - anim.t > 0.25 then dur = anim.d - anim.t end   -- end with the glide
    zanim = { d = d + left, done = 0, t = 0, dur = mmax(0.05, dur) }
end

-- every frame, with Glide: the same curve
local function ZoomGlide(elapsed)
    if not zanim then return end
    zanim.t = zanim.t + elapsed
    local x = mmin(1, zanim.t / zanim.dur)
    local want = zanim.d * x * x * (3 - 2 * x)
    ZoomBy(want - zanim.done)
    zanim.done = want
    if x >= 1 then zanim = nil end
end

-- how far in, in steps, the inn camera may come: never nearer than NEAREST yards. The game keeps
-- a saved view's distance where it can be read: the camera as it is goes into view 3 to read it.
local function ReadDistance(cvar)
    local ok, d = pcall(GetCVar, cvar)
    d = ok and tonumber(d)
    if d and d >= 1 then return d end
end

local function InnRoom()
    MyView(WORK, true)
    -- not readable: your default view (ImmersiveDialogUI's view 5), else a careful step and a half
    local d = ReadDistance("cameraDistanceB") or ReadDistance("cameraDistanceD")
    if not d then return 1.5 end
    return mmax(0, d - NEAREST)
end

local function WantZoom(m)
    if not DB.on then return 0 end
    if m == "focus" then return (DB.preZoom or 0) + (DB.zoom or 0) end
    if m == "ride" then return DB.rideZoom or 0 end
    if m == "rest" then
        if DB.restIn == nil then DB.restIn = mmin(DB.restZoom or 0, InnRoom()) end
        return -DB.restIn
    end
    return 0
end

local function Zoom()
    -- 1.7: a conversation is ImmersiveDialogUI's (or yours): nothing moves while it lasts
    if UnitExists("npc") then return end
    if held then
        if mode == "focus" then return end
        held = nil
    end
    local target = DB.on and mode == "focus" and (DB.zoom or 0) > 0
    if target and not DB.home then
        -- your camera, angle and all, kept until the target or the fight is over
        MyView(HOME, true)
        DB.home, DB.preZoom = true, DB.zoomed or 0
    elseif not target and DB.home then
        zanim = nil          -- the camera you had is put back whole
        DB.home = nil
        MyView(HOME)
        DB.zoomed, DB.preZoom = DB.preZoom or 0, nil
    end
    if mode ~= "rest" and mode ~= "focus" then DB.restIn = nil end   -- a target at the inn keeps it
    local want = WantZoom(mode)
    local have = DB.zoomed or 0
    if mabs(want - have) < 0.01 then return end
    Step(want - have, want > have and DB.inT or DB.outT)
    DB.zoomed = want
end

local function HookViews()
    local names = { "SetView", "NextView", "PrevView", "ResetView" }
    for i = 1, tgetn(names) do
        local name = names[i]
        local orig = getglobal(name)
        if type(orig) == "function" then
            setglobal(name, function(a1, a2, a3)
                local r = orig(a1, a2, a3)
                if name == "SetView" then
                    activeView = a1
                elseif name ~= "ResetView" then
                    activeView = nil
                end
                if not ours and name ~= "ResetView" and DB then
                    -- someone else's camera view: it set the camera itself, so nothing is owed,
                    -- no old camera is put back, and the target's camera keeps out of it
                    DB.home, DB.zoomed, DB.preZoom = nil, 0, nil
                    zanim = nil
                    held = true
                end
                return r
            end)
        end
    end
end

-- ------------------------------------------------------------
-- what is going on
-- ------------------------------------------------------------

local function Selected()
    if UnitExists("npc") then return true end   -- talking to someone, or reading a quest board
    if not UnitExists("target") or UnitIsUnit("target", "player") then return false end
    -- a fallen enemy you still have selected (to loot it) does not hold the camera
    if UnitIsDead and UnitIsDead("target") then return false end
    -- 1.5: a rabbit or a squirrel is not worth turning round for
    if UnitCreatureType and UnitCreatureType("target") == "Critter" and not UnitAffectingCombat("player") then return false end
    if DB.who == "enemy" then return UnitCanAttack("player", "target") and true or false end
    return true
end

local function Wanted()
    if UnitOnTaxi and UnitOnTaxi("player") then return "travel" end
    if UnitIsDeadOrGhost("player") then return "idle" end
    if UnitAffectingCombat("player") or Selected() then return "focus" end
    if riding then return "ride" end
    if DB.restCam and IsResting and IsResting() then return "rest" end
    return "idle"
end

local function Look()
    if not DB.on then return end
    local want = Wanted()
    local now = GetTime()
    if UnitAffectingCombat("player") then fightAt = now end
    if want ~= "focus" and mode == "focus" and want ~= "travel" then
        -- wait a moment: the next enemy may be selected right away; after a fight a little
        -- longer (looting, the next pull)
        idleSince = idleSince or now
        if now - idleSince < DB.delay then return end
        if now - fightAt < (DB.afterFight or 0) then return end
    else
        idleSince = nil
    end
    if want ~= mode then
        Go(want, want == "focus" and DB.inT or DB.outT)
    end
    Zoom()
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
        or m == "rest" and "the inn camera is back to its first setting."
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
local function RestOf(idle) return { h = idle.h, v = idle.v - DROP, p = idle.p } end

-- the first camera of each moment, on the shoulder the player chose
FirstPose = function(m)
    local side = (DB and DB.idle and DB.idle.h < 0) and -1 or 1
    local idle = { h = SHOULDER * side, v = 0, p = 0 }
    if m == "focus" then return { h = 0, v = RISE, p = 0 } end
    if m == "ride" then return RideOf(idle) end
    if m == "rest" then return RestOf(idle) end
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
        zoom = ZOOM,       -- mouse-wheel steps back while looking at a target (0: not at all)
        rideZoom = RIDE_ZOOM,   -- 1.5: steps back on a mount
        restZoom = REST_ZOOM,   -- 1.5: steps nearer in an inn or a city
        restCam = true,    -- 1.5: the inn camera (nearer and lower)
        afterFight = AFTER_FIGHT,   -- 1.5: seconds the fight camera stays after a fight
        zoomed = 0,        -- steps out (or in) right now
        idle = idle,
        focus = { h = 0, v = v + RISE, p = p },
        ride = RideOf(idle),
        rest = RestOf(idle),
    }
end

local function InitDB()
    if type(RPGCameraDB) ~= "table" or type(RPGCameraDB.idle) ~= "table" or type(RPGCameraDB.focus) ~= "table" then
        RPGCameraDB = Defaults()
    end
    DB = RPGCameraDB
    if type(DB.ride) ~= "table" then DB.ride = RideOf(DB.idle) end   -- 1.0 had no riding camera
    if type(DB.rest) ~= "table" then DB.rest = RestOf(DB.idle) end   -- 1.5: the inn camera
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
    -- 1.4: 1.3's 2.5 was too far; 1.5: 1.4's one step was too little, two now
    if not DB.fix14 then
        DB.fix14 = true
        if DB.zoom == 2.5 then DB.zoom = 1 end
    end
    if not DB.fix15 then
        DB.fix15 = true
        if DB.zoom == 1 then DB.zoom = ZOOM end
    end
    -- 1.7: 1.5 and 1.6 kept your camera in view 3; it is in view 4 now
    if not DB.fix17 then
        DB.fix17 = true
        if DB.home then DB.home, DB.back3 = nil, true end
    end
    -- 1.6: the inn camera's one step hardly showed
    if not DB.fix16 then
        DB.fix16 = true
        if DB.restZoom == 1 then DB.restZoom = REST_ZOOM end
    end
end

local function Show(t) return string.format("side %.2f, height %.2f, pitch %.3f", t.h, t.v, t.p) end

local function Status()
    Print((DB.on and "on" or "off") .. ", now " .. (mode or "-") .. ". Selecting: "
        .. (DB.who == "enemy" and "only enemies" or "anything") .. ".")
    DEFAULT_CHAT_FRAME:AddMessage("  over the shoulder: " .. Show(DB.idle))
    DEFAULT_CHAT_FRAME:AddMessage("  looking at a target: " .. Show(DB.focus))
    DEFAULT_CHAT_FRAME:AddMessage("  riding: " .. Show(DB.ride))
    DEFAULT_CHAT_FRAME:AddMessage("  in an inn or a city: " .. Show(DB.rest) .. (DB.restCam and "" or " (off)"))
    DEFAULT_CHAT_FRAME:AddMessage(string.format("  wheel steps: %.1f back at a target, %.1f back on a mount, %.1f nearer at an inn;"
        .. " after a fight it waits %d seconds", DB.zoom or 0, DB.rideZoom or 0, DB.restZoom or 0, DB.afterFight or 0))
    DEFAULT_CHAT_FRAME:AddMessage(string.format("  sway %.1f, breathing %s, hits and landings %s%s", DB.sway,
        DB.breathe and "on" or "off", DB.shake and "on" or "off",
        UnitPosition and "" or " (falls need SuperWoW)"))
end

function RPGCamera_Swap()
    if not DB then return end
    DB.idle.h = -DB.idle.h
    DB.focus.h = -DB.focus.h
    DB.ride.h = -DB.ride.h
    DB.rest.h = -DB.rest.h
    if ready then Go(mode or "idle", DB.inT) end
    Print(DB.idle.h >= 0 and "over the right shoulder." or "over the left shoulder.")
end

function RPGCamera_Toggle()
    if not DB then return end
    DB.on = not DB.on
    if ready then Go("idle", DB.outT) end
    if not DB.on then mode = nil end
    if ready then Zoom() end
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
    elseif cmd == "zoom" and tonumber(rest) then
        DB.zoom = Clamp(tonumber(rest), 0, 5)
        if ready then Zoom() end
        Print(DB.zoom > 0 and string.format("looking at a target it draws back %.1f mouse-wheel steps.", DB.zoom)
            or "looking at a target it stays as near as you set it.")
    elseif cmd == "ridezoom" and tonumber(rest) then
        DB.rideZoom = Clamp(tonumber(rest), 0, 8)
        if ready then Zoom() end
        Print(string.format("on a mount it draws back %.1f mouse-wheel steps.", DB.rideZoom))
    elseif cmd == "restzoom" and tonumber(rest) then
        DB.restZoom = Clamp(tonumber(rest), 0, 3)
        if ready then Zoom() end
        Print(string.format("in an inn or a city it comes %.1f mouse-wheel steps nearer (never nearer than %d yards).", DB.restZoom, NEAREST))
    elseif cmd == "inn" then
        DB.restCam = OnOff(rest, DB.restCam)
        if ready then Look() end
        Print(DB.restCam and "in an inn or a city the camera comes a little nearer and lower." or "no inn camera.")
    elseif cmd == "hold" and tonumber(rest) then
        DB.afterFight = Clamp(tonumber(rest), 0, 15)
        Print(string.format("after a fight the camera waits %d seconds.", DB.afterFight))
    elseif cmd == "calm" then
        DB.sway, DB.breathe, DB.shake = 0, false, false
        Print("no motion at all: only the shoulder and the middle.")
    elseif cmd == "reset" then
        local keepOn, keepZoomed, keepHome, keepPre = DB.on, DB.zoomed, DB.home, DB.preZoom
        RPGCameraDB = nil
        InitDB()
        -- the camera is still where it is, and view 3 still holds yours
        DB.zoomed, DB.home, DB.preZoom = keepZoomed or 0, keepHome, keepPre
        DB.idle = { h = SHOULDER, v = 0, p = 0 }
        DB.focus = { h = 0, v = RISE, p = 0 }
        DB.ride = RideOf(DB.idle)
        DB.rest = RestOf(DB.idle)
        DB.on = keepOn
        DB.fix12 = true
        Go(mode or "idle", DB.inT)
        Zoom()
        Print("back to the first settings.")
    else
        Status()
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam on | off | swap | enemy | all | speed <0.2-3> | wait <0-5> | reset")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam sway <0-2> | breathe on|off | shake on|off | calm (no motion)")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam zoom <0-5> | ridezoom <0-8> | restzoom <0-3> - mouse-wheel steps (0: off)")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam hold <0-15> - seconds after a fight | inn on|off - the inn camera")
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
            HookViews()
            if not UnitPosition then HookMovement() end
            ready = true
        end
        Go(DB.on and Wanted() or "idle", 0.8)
        Glide(0)
        Apply(true)   -- also puts the camera back after a loading screen
        SpeedBack()   -- a zoom speed left set by a /reload in the middle of a step
        if DB.back3 then
            -- a camera kept by 1.5 or 1.6 is put back from where they kept it
            DB.back3 = nil
            MyView(WORK)
            DB.zoomed, DB.preZoom = DB.preZoom or 0, nil
        end
        Zoom()        -- after a /reload or a new login: back to your own camera, if it was left out
    end
    if not ready then return end
    if speedUntil and GetTime() >= speedUntil then SpeedBack() end
    Measure(elapsed)
    pollT = pollT + elapsed
    if pollT >= POLL then
        pollT = 0
        Look()
    end
    Glide(elapsed)
    ZoomGlide(elapsed)
    Motion(elapsed)
    Apply(false)
end)
