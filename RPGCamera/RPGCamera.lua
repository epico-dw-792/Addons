--[[
    RPG Camera 1.27

    The camera of a single-player RPG, on top of the UnitXP SP3 client mod:
    - with nothing selected it sits over your shoulder, low, and the world opens up beside you;
    - when you select something (a target, an NPC you talk to) or a fight starts, it glides
      behind you to the middle, rises a little and draws back two mouse-wheel steps, so you see
      what you chose and what is around it; when it is over the camera goes back to the camera
      you had before (its distance and height), behind you (1.16);
    - after a fight it waits a few seconds before going back (looting, the next pull);
      selecting a critter (a rabbit, a squirrel) changes nothing;
    - in an inn or a city it comes a little lower; nearer only if you ask for it (/rpgcam
      restzoom, 1.22: off by default): then the camera you came in with is put back exactly when
      you leave, behind you (1.13), and a target there lifts the camera but does not draw it back;
    - 1.22: a camera is never put back, and a dialog camera never left, while one of its zoom
      steps is still running (the game went on zooming after the view: nearer after a landing,
      nearer or farther in a conversation);
    - the camera it puts back is always behind you (its distance and height as they were), so the
      game's camera following (smart, click-to-move) brings it behind you, not to your face (1.16);
    - ImmersiveDialogUI's two cameras are yours: in a conversation, and after it until you leave
      the one you talked to, RPG Camera does not move the camera's distance; and it only ever
      zooms in a camera view of its own (3), never in ImmersiveDialogUI's (2 and 5), so your saved
      dialog and default cameras stay as you saved them;
    - when the target is gone and the fight is over it drifts back over the shoulder, after a
      moment's wait, so tabbing from one enemy to the next does not swing it about;
    - riding (moving at mount speed) it comes nearer the middle, a little higher and farther back;
    - on a flight path it stays in the middle (with Cinematic Travel's bars) and draws back slowly
      for a wide view of the land; when you land your camera comes back, behind you (1.17);
      a route flown once is timed, and the next time the camera comes back in slowly before
      you land (1.18);
    - /rpgcam panic (or its key): the camera back to your default view at once, everything
      RPG Camera kept for later forgotten (1.18);
    - a camera is kept only while it is behind you: a camera turned to look at your face (or
      swinging round) is never put back, so it never turns to your face by itself (1.20);
    - 1.23: gathering a herb, mining a vein or skinning a beast, the camera comes down to your
      hands; when the work (and its loot) is done it goes back;
    - 1.24: eating or drinking you sit down, and the camera comes down with you, as at a camp
      fire; when you get up it goes back. Neither of them zooms: only the height changes.
    - 1.25: Looking Glass (the character screen) open, the camera turns round to your face, comes
      nearer and puts you beside the screen; closed, the camera you had comes back whole, behind you.

    And it moves with you, as in The Witcher or Skyrim:
    - walking and running it sways with your steps: up and down once a step, side to side once
      a stride, faster and wider the faster you go; riding, the slower beat of a gallop;
    - standing still it breathes, very slowly;
    - a hard hit shakes it for a moment; landing from a fall (or a jump) it dips and settles.

    The camera's place is moved with UnitXP SP3's own commands (side, height, pitch); without
    that mod this addon does nothing. How fast you move comes from SuperWoW's UnitPosition;
    without SuperWoW only whether you move is known, from your place on the map (and falls are
    not felt).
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

local SHOULDER = 0.88   -- 1.21: the shoulder tuned on Naisra (eight presses of UnitXP's "Left Player"; 1.20: 0.66)
local RISE = 0.33       -- how much higher the camera looks at what you chose
local ZOOM = 3         -- 1.5: mouse-wheel steps farther back while it looks at what you chose (1.21: 3, was 2)
local RIDE_ZOOM = 3    -- 1.5: farther back on a mount
local REST_ZOOM = 0    -- 1.22: off. In a city or an inn (anywhere resting) the camera came 2.5 steps nearer: as you
                       -- walked into a town, landed in one, or crossed its edge, it seemed to zoom in by itself
                       -- (1.6-1.21: 2.5). /rpgcam restzoom <1-3> brings it back.
local FLIGHT_ZOOM = 8  -- 1.17: steps back on a flight (the game stops at its farthest)
local FLIGHT_T = 4     -- 1.17: seconds the flight camera takes to draw back
local LAND_LEAD = 1.5  -- 1.18: seconds before a known route's landing the camera is all the way in
local MIN_ROUTE = 15   -- 1.18: shorter flights are not timed
local NEAREST = 4      -- yards: the inn camera never comes nearer than this
local DROP = 0.12      -- 1.5: how much lower the inn camera is
local GATHER_DROP = 0.44   -- 1.23: how much lower while gathering (four of UnitXP's height steps)
local MEAL_DROP = 0.55     -- 1.24: how much lower at a meal, sitting (five steps)
local MIRROR_SIDE = 0.55   -- 1.25: the mirror puts you this far right of the middle (five of UnitXP's side steps)
local MIRROR_DIST = 4      -- 1.25: yards from you to the mirror camera
local AFTER_FIGHT = 5  -- 1.5: seconds the fight camera stays after the fight
-- camera views 3 and 4 are RPG Camera's (2 and 5 are ImmersiveDialogUI's)
local QUIET = 1        -- 1.10: seconds after someone else's camera view before RPG Camera takes the camera into its own
local BEHIND = 15      -- 1.20: degrees; a camera turned farther than this from behind you is not kept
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
local modeAt = 0                       -- 1.10: GetTime() when the mode last changed
local fightAt = 0                      -- 1.5: GetTime() when you were last in a fight
local anim                             -- { from, to, t, d }
local idleSince                        -- since when nothing has been selected
local ready, noMod

-- movement
local speed, vz = 0, 0
local lastX, lastY, lastZ, sampleT = nil, nil, nil, 0
local fastT, slowT, riding = 0, 0, false
local zPeak, zPeakT, fallT, falling = nil, 0, 0, false
local mapX, mapY   -- 1.26: without SuperWoW, your place on the map at the last sample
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
    if m == "gather" then return DB.gather end   -- 1.23
    if m == "meal" then return DB.meal end       -- 1.24
    if m == "mirror" then return DB.mirror end   -- 1.25
    if m == "travel" then return { h = 0, v = DB.idle.v, p = DB.idle.p } end
    return DB.idle
end

local function Go(m, seconds)
    if m ~= mode then modeAt = GetTime() end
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

-- 1.26: without SuperWoW. 1.0-1.25 wrapped the movement keys' functions (MoveForwardStart and the
-- others) to know when you walk; those are the game's protected functions, and wrapped by an addon
-- the key ends in "blocked from an action only available to the Blizzard UI" and you do not move
-- (Looking Glass 1.0 met it on W). Now your place on the map tells whether you move (as the map was
-- last set: a map turned to another zone gives no place, and the steps rest); how fast is not
-- known there, so moving counts as running, as the keys did.
local function MapSpeed()
    if not GetPlayerMapPosition then return 0 end
    local x, y = GetPlayerMapPosition("player")
    if not x or not y or (x == 0 and y == 0) then
        mapX, mapY = nil, nil
        return 0
    end
    local moved = mapX and (x ~= mapX or y ~= mapY)
    mapX, mapY = x, y
    return moved and K.RUN or 0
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
        s = MapSpeed()
    end
    if s then speed = speed + (s - speed) * mmin(1, sampleT * 8) end
    -- riding: mount speed for a while; it ends after a while slower
    if speed > K.RIDE_FAST then fastT = fastT + sampleT else fastT = 0 end
    if speed < 6 then slowT = slowT + sampleT else slowT = 0 end
    if fastT > 0.8 then riding = true elseif slowT > 1.5 then riding = false end
    sampleT = 0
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
    local calm = DB.breathe and speed < 0.3 and (mode == "idle" or mode == "meal") and not dead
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
-- where you left it. The steps are timed with the glide (the game's zoom speed is set for them,
-- and put back after).
-- 1.7: ImmersiveDialogUI's views. Its "Set Dialog Camera" is view 2 and "Set Default Camera"
-- view 5; it turns to 2 when a conversation opens and to 5 when it closes. RPG Camera:
-- - never zooms while a camera view other than its own (3 or 4) is on, so whatever the game does
--   with the view that is on, 2 and 5 are never touched. 1.10: the game blends into a view over a
--   moment, and a zoom given right after turning to a view came late and hard, or was partly lost
--   (out of an inn the camera went farther than before). So the camera is taken into view 3 (the
--   camera as it is: nothing moves) at a quiet moment, a second after someone else's view, and a
--   target's camera keeps your camera in the other one of 3 and 4: no view is turned to when a
--   step starts. The step starts with the glide, for a friendly target too (1.6-1.9 made it
--   wait half a second);
-- - does nothing in a conversation, and after a camera view of someone else's (the dialog
--   camera, its default camera, the Home and End keys) leaves the camera alone until the
--   target's camera is over: no steps owed, no old camera put back.

local activeView   -- the camera view on now, as far as RPG Camera saw (nil: not known)
local quietAt = 0  -- 1.10: not before then is the camera taken into RPG Camera's own view
local stepAt = 0   -- 1.10: RPG Camera turned to a view itself: no step before its blend is over
local ours         -- RPG Camera itself is turning to or saving a view
local held         -- someone else's camera view came: hands off until the target's camera ends
-- 1.25: the mirror. want: Looking Glass is open; tried: the camera was taken into a view of RPG
-- Camera's once already (a camera turned away cannot be; the mirror then only turns round)
local mirror = { want = false, tried = false }
-- 1.18: the flight being flown: when it began and its route ("from > to", from the flight map)
local flightAt, flightKey, nextKey
local noFlightShot   -- 1.18: /rpgcam panic on a flight: no wide shot for the rest of it

local BLEND = 0.6   -- 1.10: seconds the game takes to turn to a view

-- 1.16: the game's camera following (smart) turns the camera, as you walk, to the angle kept in
-- the camera view that is on, not always to behind you. A view of RPG Camera's kept with the angle
-- of that moment (the camera turned to look at someone in the inn, or swinging round as you clicked
-- your way in) made the camera turn by itself, to your side or your face, every time you walked by
-- clicking, until a view kept with the camera behind you came on (a target selected after walking
-- with WASD). So every view RPG Camera turns to is behind you first; its distance and its height
-- (pitch) stay as kept. ImmersiveDialogUI's views (2, 5) are never touched.
local LETTER = { [3] = "B", [4] = "C" }   -- the game keeps view 3 as cameraDistanceB, 4 as C

-- 1.20: the camera still turned by itself to your face, walking with WASD too. 1.16 set the
-- angle CVar of a view to 0 before turning to it, but the game keeps its views in itself: the CVar
-- is only what SaveView writes down for the next session, and setting it does not change the view.
-- So a view kept while the camera was turned (looking at your face, at people in the inn, or
-- swinging round as you clicked your way) still came back turned, and the camera following (smart)
-- turned the camera to that angle as you walked. Now RPG Camera reads back the angle SaveView has
-- just written, and a camera turned more than BEHIND degrees is not kept: not now (the next look),
-- or for a target the steps are undone by steps, the camera where you left it.
local function Kept(n)
    local L = LETTER[n]
    if not L then return true end
    local ok, y = pcall(GetCVar, "cameraYaw" .. L)
    y = ok and tonumber(y)
    if not y then return true end   -- not readable: as before 1.20
    y = math.mod(y, 360)
    if y < 0 then y = y + 360 end
    if y > 180 then y = 360 - y end
    return y <= BEHIND
end

-- the camera view on now, as the game has it (after a reload, or Home and End, RPG Camera does not know)
local function GameView()
    local ok, v = pcall(GetCVar, "cameraView")
    return ok and tonumber(v)
end

-- save: true when the camera kept is behind you (1.20)
local function MyView(n, save)
    ours = true
    local behind = true
    if save then
        -- 1.20: 0 first, so an angle SaveView does not write reads as before (behind you)
        if LETTER[n] then pcall(SetCVar, "cameraYaw" .. LETTER[n], "0") end
        if SaveView then SaveView(n) end
        behind = Kept(n)
    else
        if LETTER[n] then pcall(SetCVar, "cameraYaw" .. LETTER[n], "0") end
        if SetView then SetView(n) end
        stepAt = GetTime() + BLEND
    end
    ours = nil
    return behind
end

local function Ours(v) return v == 3 or v == 4 end
local function Other(v) if v == 3 then return 4 end return 3 end
-- the camera as it is, now in RPG Camera's own view 3 (nothing moves; done at quiet moments,
-- never just before a step: see above). 1.20: false (nothing done) while the camera is turned away
-- from behind you; the next look tries again.
local function TakeCamera()
    if Ours(activeView) and activeView ~= DB.innView then return true end
    local v = DB.innView and Other(DB.innView) or 3   -- 1.11: the inn's view holds your camera
    -- 1.20: never save the view that is on (that stops the camera following, 1.14)
    if not activeView and not DB.innView and GameView() == v then v = Other(v) end
    if not MyView(v, true) then return false end
    MyView(v)
    activeView = v
    return true
end

local speedUntil
local function SpeedBack()
    speedUntil = nil
    if DB and DB.speed0 then
        pcall(SetCVar, "cameraDistanceMoveSpeed", DB.speed0)
        DB.speed0 = nil
    end
end

-- 1.20: false when no step was made (the camera turned away and not yet in a view of its own)
local function Step(d, seconds)
    if mabs(d) < 0.01 then return true end
    -- only if there was no quiet moment for it; 1.20: never into a view kept turned away
    if not Ours(activeView) and not TakeCamera() then return false end
    local ok, cur = pcall(GetCVar, "cameraDistanceMoveSpeed")
    cur = ok and tonumber(cur)
    if cur and seconds and seconds > 0 then
        if not DB.speed0 then DB.speed0 = tostring(cur) end
        pcall(SetCVar, "cameraDistanceMoveSpeed", string.format("%.2f", Clamp(mabs(d) / seconds, 0.5, 50)))
        speedUntil = GetTime() + seconds + 0.3
    end
    if d > 0 then
        if CameraZoomOut then CameraZoomOut(d) end
    else
        if CameraZoomIn then CameraZoomIn(-d) end
    end
    return true
end

-- how far in, in steps, the inn camera may come: never nearer than NEAREST yards. The game keeps
-- a saved view's distance where it can be read.
-- 1.14: it is read from the camera kept at the door (DB.innView, a view that is not on). 1.10-1.13
-- saved the camera into the view that was on to read it, and saving the view that is on stops the
-- game's camera following (smart, click-to-move) until a view is turned to again: walking into
-- the inn by clicking, the camera stayed where it was and you ended up looking at your face.
local function ReadDistance(cvar)
    local ok, d = pcall(GetCVar, cvar)
    d = ok and tonumber(d)
    if d and d >= 1 then return d end
end

local function InnRoom()
    -- not readable: your default view (ImmersiveDialogUI's view 5), else a careful step and a half
    local d = DB.innView and LETTER[DB.innView] and ReadDistance("cameraDistance" .. LETTER[DB.innView])
    d = d or ReadDistance("cameraDistanceD")
    if not d then return 1.5 end
    return mmax(0, d - NEAREST)
end

local function WantZoom(m)
    if not DB.on then return 0 end
    if m == "focus" then
        -- 1.11: in an inn or a city a target lifts the camera but does not draw it back: indoors
        -- the way back by the same steps does not end where it began, and the inn camera would
        -- wander with every innkeeper you speak to
        if DB.innView then return DB.preZoom or DB.zoomed or 0 end
        return (DB.preZoom or 0) + (DB.zoom or 0)
    end
    if m == "ride" then return DB.rideZoom or 0 end
    -- 1.17: on a flight, back from the camera kept at take-off; until it is kept, nothing moves
    -- 1.18: on a route flown before, back in again before the landing
    if m == "travel" then
        if DB.flightView then
            local known = flightKey and type(DB.routes) == "table" and DB.routes[flightKey]
            if known and flightAt and GetTime() - flightAt >= known - (DB.flightT or FLIGHT_T) - LAND_LEAD then
                return DB.flightPre or 0
            end
            return (DB.flightPre or 0) + (DB.flightZoom or 0)
        end
        return DB.zoomed or 0
    end
    if m == "rest" then
        if DB.restIn == nil then DB.restIn = mmin(DB.restZoom or 0, InnRoom()) end
        return -DB.restIn
    end
    return 0
end

local function Resting()
    return IsResting and IsResting() and true or false
end

-- 1.25: the mirror (Looking Glass). The camera you have is kept whole in the one of RPG Camera's
-- views that is not on, the way the flight camera keeps it (behind you: a camera turned away is
-- not kept, 1.20); then the camera turns round to your face (the game's own FlipCameraYaw, which
-- its key bindings use) and comes in to DB.mirrorDist yards, read from the camera just kept.
-- false: not yet (the next look).
local function MirrorStart()
    if GetTime() < stepAt then return false end   -- a view just turned to: once its blend is over
    if not Ours(activeView) and not mirror.tried then
        mirror.tried = true
        if TakeCamera() then return false end      -- into a view of its own first, the next look goes on
    end
    local kept
    if Ours(activeView) then
        local v = Other(activeView)
        if MyView(v, true) then kept = v end
    end
    DB.mirrorView, DB.mirrorPre, DB.mirrorIn, DB.mirrorOn = kept, DB.zoomed or 0, 0, true
    if FlipCameraYaw then FlipCameraYaw(180) end
    local d = kept and LETTER[kept] and ReadDistance("cameraDistance" .. LETTER[kept])
    local nearer = d and (d - (DB.mirrorDist or MIRROR_DIST)) or 0
    if nearer > 0.5 and Step(-nearer, DB.inT) then DB.mirrorIn = nearer end
    return true
end

-- the mirror is over: the camera turns round again, behind you, and the camera kept is put back
-- (its distance and height); with none kept, the steps in are undone.
-- 1.26: the turn round is undone first, always, by the game's own turn. 1.25 left it to the view
-- put back, but a view brings back its distance and height at once and its angle only as you walk
-- (the camera following turns to it, 1.16): closed standing still (with Esc), the camera went back
-- out to its distance still looking at your face, until you walked or opened the screen again.
-- Turned first, the camera is behind you whether the view turns it or not.
local function MirrorBack()
    if FlipCameraYaw then FlipCameraYaw(180) end
    if DB.mirrorView then
        local v = DB.mirrorView
        MyView(v)
        activeView = v
        DB.zoomed = DB.mirrorPre or 0
    else
        if (DB.mirrorIn or 0) > 0 then Step(DB.mirrorIn, DB.outT) end
    end
    DB.mirrorOn, DB.mirrorView, DB.mirrorPre, DB.mirrorIn = nil, nil, nil, nil
    mirror.tried = false
end

local function Zoom()
    -- 1.7: a conversation is ImmersiveDialogUI's (or yours): nothing moves while it lasts
    if UnitExists("npc") then return end
    -- 1.23/1.24: gathering and a meal never zoom: for the distance they are the moment they happen
    -- in (an inn or a city, or anywhere else), so nothing is put back or stepped for them
    local zm = mode
    if zm == "gather" or zm == "meal" then zm = (DB.restCam and Resting()) and "rest" or "idle" end
    -- 1.25: the mirror is not the inn's: an inn camera kept at the door comes back first (its view is
    -- the one the mirror keeps yours in), and is kept again when the mirror is over
    if zm == "mirror" then zm = "idle" end
    if held then
        if mode == "focus" then return end
        held = nil
    end
    local target = DB.on and mode == "focus" and (DB.zoom or 0) > 0
    -- 1.13: a fight that ends as you go into the inn: the camera it kept (from before it, outside)
    -- becomes the inn's; the walls would make a camera kept in there too near
    if not target and DB.home and DB.homeView and zm == "rest" and not DB.innView then
        DB.innView, DB.innPre = DB.homeView, DB.preZoom or 0
        DB.home, DB.homeView, DB.preZoom = nil, nil, nil
    end
    -- 1.22: a camera is put back only once a step is over. A view turned to while the game was
    -- still zooming kept the rest of the zoom: landing during the zoom back in left the camera
    -- that much nearer, a target dropped while it drew back left it that much farther.
    local stepping = speedUntil ~= nil
    -- a target's camera that is over: your camera back (first, so the inn below keeps that one)
    if not target and DB.home and stepping then return end
    if not target and DB.home then
        DB.home = nil
        if DB.homeView then
            MyView(DB.homeView)
            DB.zoomed = DB.preZoom or 0
        end
        DB.homeView, DB.preZoom = nil, nil
    end
    -- 1.17: a flight. The camera draws back slowly (DB.flightZoom steps over DB.flightT seconds)
    -- for a wide view of the land. The camera you had at take-off is kept in the one of RPG
    -- Camera's views that is not on (never ImmersiveDialogUI's), and put back whole when you land,
    -- behind you (its distance and height as they were): the landing place's walls and trees do
    -- not change it, as steps back the same way would.
    local flying = DB.on and mode == "travel"
    if not flying and DB.flightView and stepping then return end   -- 1.22: the zoom back in first
    if not flying and DB.flightView then
        local v = DB.flightView
        DB.flightView = nil
        MyView(v)
        activeView = v
        DB.zoomed = DB.flightPre or 0
        DB.flightPre = nil
    end
    -- 1.11: the inn. Going in and coming out by the same steps did not end where it began (walls
    -- pull the camera in, and the game's zoom works from there), so the camera you came in with
    -- is kept in the one of RPG Camera's views that is not on, and put back whole when you leave.
    -- 1.13: but with its angle set to behind you first. At the door the camera is often still
    -- swinging round (click-to-move), and its angle from then put the camera in front of you on
    -- the way out. (1.12 put back only the distance, read on the way out; but walking out, the
    -- camera behind you is still inside, the walls make that reading short, and every visit
    -- left the camera farther out.) A target inside the inn is in the inn too.
    -- 1.22: only while the inn zoom is on; without it the camera you have is simply yours (a door
    -- camera put back on the way out snapped the camera back to where it was at the door)
    local inn = DB.on and (DB.restZoom or 0) > 0 and (zm == "rest" or (mode == "focus" and DB.innView and Resting()))
    if not inn and DB.innView and stepping then return end   -- 1.22
    if not inn and DB.innView then
        local v = DB.innView
        DB.innView = nil
        DB.home, DB.homeView, DB.preZoom = nil, nil, nil   -- a target's camera in there ends too
        if target then
            -- 1.13: out of the inn in a fight: the camera kept at the door (outside, before the inn)
            -- is the one the fight gives back; one kept now would be cut short by the walls behind you
            DB.home, DB.homeView, DB.preZoom = true, v, DB.innPre or 0
        else
            MyView(v)
            activeView = v
            DB.zoomed = DB.innPre or 0
        end
        DB.innPre, DB.restIn = nil, nil
    elseif inn and not DB.innView and zm == "rest" then
        if GetTime() < stepAt then return end   -- a camera just put back: keep that one, once it is there
        if not Ours(activeView) then TakeCamera() return end   -- the next look, after its blend
        local v = Other(activeView)
        -- 1.20: the camera swinging round at the door: kept at the next look, once behind you
        if not MyView(v, true) then return end
        DB.innView = v
        DB.innPre = DB.zoomed or 0
    end
    -- 1.25: the mirror (Looking Glass): after your own camera is back from a target's, before the
    -- flight's. While it is up nothing else zooms; when it is over (also with RPG Camera turned off
    -- meanwhile) your camera comes back, once a step still running is over (1.22).
    local mirroring = DB.on and mode == "mirror"
    if not mirroring and DB.mirrorOn then
        if stepping then return end
        MirrorBack()
    end
    if mirroring then
        if not DB.mirrorOn then MirrorStart() end
        return
    end
    -- 1.17: taking off (after the inn's camera, when you fly from a town, is back)
    if flying and not DB.flightView and (DB.flightZoom or 0) > 0 and not noFlightShot then
        if GetTime() < stepAt then return end
        if not Ours(activeView) then TakeCamera() return end   -- the next look, after its blend
        local v = Other(activeView)
        if not MyView(v, true) then return end   -- 1.20: turned away: the next look
        DB.flightView = v
        DB.flightPre = DB.zoomed or 0
    end
    -- a target's camera that begins
    -- 1.27: not while your camera is still coming back from the last one (a view just put back, or
    -- the steps back in still zooming). The camera kept here is the one put back after the fight,
    -- and kept on its way it was the camera half-way out: after that fight the camera came back
    -- farther and higher than yours, a little more with every fight picked up so. It waits for the
    -- next look, once the camera is in (at most the glide back); its steps out waited for that already.
    if target and not DB.home and (stepping or GetTime() < stepAt) then return end
    if target and not DB.home then
        if DB.innView then
            -- in the inn the other view keeps the inn's camera: back by the steps
            DB.homeView = nil
        else
            -- your camera kept until the target or the fight is over, in the one of RPG Camera's
            -- views that is not on (the steps are made in the one that is). 1.20: only a camera
            -- behind you; turned away, none is kept and the steps are undone by steps
            DB.homeView = nil
            if Ours(activeView) or TakeCamera() then
                local v = Other(activeView)
                if MyView(v, true) then DB.homeView = v end
            end
        end
        DB.home, DB.preZoom = true, DB.zoomed or 0
    end
    if zm ~= "rest" and zm ~= "focus" then DB.restIn = nil end   -- a target at the inn keeps it
    local want = WantZoom(zm)
    local have = DB.zoomed or 0
    if mabs(want - have) < 0.01 then return end
    if GetTime() < stepAt then return end   -- the next look, once the view's blend is over
    local seconds = want > have and DB.inT or DB.outT
    if mode == "travel" then seconds = DB.flightT or FLIGHT_T end
    if Step(want - have, seconds) then DB.zoomed = want end   -- 1.20: no step made, none counted
end

-- 1.22: someone else's view (ImmersiveDialogUI's dialog camera, its default camera) that came
-- while one of RPG Camera's steps was still zooming: the game kept zooming after it, and the
-- dialog camera ended nearer or farther than it was saved. The zoom speed goes back to yours at
-- once, and when the step's time is over that view is turned to again (if it is still the one on).
local reView, reAt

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
                    -- 1.22: one of RPG Camera's steps still zooming: that view again once it is over
                    if speedUntil and name == "SetView" then
                        reView, reAt = a1, speedUntil
                        SpeedBack()
                    end
                    -- someone else's camera view: it set the camera itself, so nothing is owed,
                    -- no old camera is put back, and the target's camera keeps out of it
                    DB.home, DB.zoomed, DB.preZoom, DB.homeView = nil, 0, nil, nil
                    DB.flightView, DB.flightPre = nil, nil   -- 1.17: a flight's camera too
                    held = true
                    quietAt = GetTime() + QUIET
                end
                return r
            end)
        end
    end
end

-- 1.18: the route of the flight you take, from the flight map: "where you are > where you go"
local function HookTaxi()
    local orig = getglobal("TakeTaxiNode")
    if type(orig) ~= "function" then return end
    setglobal("TakeTaxiNode", function(a1, a2, a3)
        local from, to
        if NumTaxiNodes and TaxiNodeName then
            to = TaxiNodeName(a1)
            for i = 1, NumTaxiNodes() do
                if TaxiNodeGetType and TaxiNodeGetType(i) == "CURRENT" then from = TaxiNodeName(i) end
            end
        end
        nextKey = (from and to) and (from .. " > " .. to) or nil
        return orig(a1, a2, a3)
    end)
end

-- 1.18: the flight's clock: begins on the flight, and a whole flight teaches its route's time
local function TimeFlight(onTaxi, now)
    if onTaxi and not flightAt then
        flightAt, flightKey, nextKey = now, nextKey, nil
    elseif not onTaxi and flightAt then
        local t = now - flightAt
        if flightKey and t >= MIN_ROUTE then
            if type(DB.routes) ~= "table" then DB.routes = {} end
            DB.routes[flightKey] = math.floor(t * 10 + 0.5) / 10
        end
        flightAt, flightKey = nil, nil
        noFlightShot = nil
    end
end

-- 1.18: /rpgcam panic. Whatever went wrong, the camera goes back to your default view (the one
-- ImmersiveDialogUI's "Set Default Camera" keeps, view 5) and everything RPG Camera kept for
-- later is forgotten, as if it had just been turned on.
local function Panic()
    held = nil
    anim = nil
    -- 1.26: the mirror's turn round is undone too (a view put back does not turn the camera while
    -- you stand, see MirrorBack)
    if DB.mirrorOn and FlipCameraYaw then FlipCameraYaw(180) end
    DB.home, DB.homeView, DB.preZoom = nil, nil, nil
    DB.innView, DB.innPre, DB.restIn = nil, nil, nil
    DB.flightView, DB.flightPre = nil, nil
    DB.mirrorOn, DB.mirrorView, DB.mirrorPre, DB.mirrorIn = nil, nil, nil, nil   -- 1.25
    mirror.want, mirror.tried = false, false
    DB.zoomed = 0
    if mode == "travel" then noFlightShot = true end
    SpeedBack()
    MyView(5)
    activeView = 5
    quietAt = GetTime() + QUIET + BLEND
    if ready then
        Go(DB.on and mode or "idle", 0.5)
        Apply(true)
    end
end
RPGCamera_Panic = function()
    if not DB or noMod then return end
    Panic()
    Print("the camera is back on your default view; nothing is owed.")
end


-- ------------------------------------------------------------
-- 1.23/1.24: gathering, and meals
-- ------------------------------------------------------------
-- Gathering: the game's own casts (its cast bar shows them; SPELLCAST_START gives the spell's name,
-- the same names as in its spell list): "Herb Gathering", "Mining", "Skinning". The camera stays
-- down through the loot window (the game opens it when the cast ends) and a moment after, so the
-- next cast on the same vein does not send it up and down.
-- A meal: the "Food" and "Drink" buffs (the game's spell names) the game gives while you eat or
-- drink sitting down; getting up (or moving) ends them. Their names are read from a hidden tooltip.

local GATHER = { ["Herb Gathering"] = true, ["Mining"] = true, ["Skinning"] = true }
local MEAL = { ["Food"] = true, ["Drink"] = true }
local GATHER_HOLD = 1.2   -- seconds the camera stays down after the work (and after the loot window)
local ACTIVITY = { SPELLCAST_START = true, SPELLCAST_STOP = true, SPELLCAST_FAILED = true,
    SPELLCAST_INTERRUPTED = true, LOOT_OPENED = true, LOOT_CLOSED = true, PLAYER_AURAS_CHANGED = true }
local gathering, looting = false, false
local gatherUntil, lootUntil   -- GetTime(): the camera stays down until then (nil: no gathering)
local eating = false
local scan

local function MealBuff()
    if not GetPlayerBuff then return false end
    if not scan then scan = CreateFrame("GameTooltip", "RPGCameraScanTip", nil, "GameTooltipTemplate") end
    local line = getglobal("RPGCameraScanTipTextLeft1")
    for i = 0, 31 do
        local b = GetPlayerBuff(i, "HELPFUL")
        if b and b >= 0 then
            -- a hidden tooltip loses its owner: set it every time
            scan:SetOwner(WorldFrame, "ANCHOR_NONE")
            scan:ClearLines()
            scan:SetPlayerBuff(b)
            local name = line and line:GetText()
            if name and MEAL[name] then return true end
        end
    end
    return false
end

-- an event of the activity watch; true: what you are doing changed
local function Activity(e)
    local now = GetTime()
    if e == "SPELLCAST_START" then
        if not GATHER[arg1] then return false end
        gathering, looting = true, false
        gatherUntil = now + (tonumber(arg2) or 3000) / 1000 + 10   -- in case its end is never heard
        return true
    elseif e == "SPELLCAST_STOP" or e == "SPELLCAST_FAILED" or e == "SPELLCAST_INTERRUPTED" then
        if not gathering then return false end
        gathering = false
        -- done: the loot comes; cut short (you moved): up again almost at once
        gatherUntil = now + (e == "SPELLCAST_STOP" and GATHER_HOLD or 0.3)
        return true
    elseif e == "LOOT_OPENED" then
        -- the loot of what you gathered (another loot window does not hold the camera)
        if gatherUntil and now < gatherUntil then looting, lootUntil = true, now + 60 end
        return false
    elseif e == "LOOT_CLOSED" then
        if not looting then return false end
        looting = false
        gatherUntil = now + GATHER_HOLD
        return false
    elseif e == "PLAYER_AURAS_CHANGED" then
        local was = eating
        eating = MealBuff()
        return eating ~= was
    end
    return false
end

local function Gathering()
    if not gatherUntil then return false end
    local now = GetTime()
    if (gathering and now < gatherUntil) or (looting and now < lootUntil) or (not gathering and not looting and now < gatherUntil) then
        return true
    end
    gathering, looting, gatherUntil, lootUntil = false, false, nil, nil
    return false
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
    if mirror.want and DB.mirrorCam then return "mirror" end   -- 1.25: Looking Glass is open
    if UnitAffectingCombat("player") or UnitExists("npc") then return "focus" end
    -- 1.23/1.24: before a target (the beast you skin may still be selected, a friend may be)
    if DB.gatherCam and Gathering() then return "gather" end
    if DB.mealCam and eating then return "meal" end
    if Selected() then return "focus" end
    if riding then return "ride" end
    if DB.restCam and IsResting and IsResting() then return "rest" end
    return "idle"
end

local function Look()
    if not DB.on then return end
    local want = Wanted()
    local now = GetTime()
    TimeFlight(want == "travel", now)
    -- 1.18: a step count gone strange (not a number, or far past anything RPG Camera makes) is
    -- forgotten: the camera is where it is, and nothing is owed
    if type(DB.zoomed) ~= "number" or DB.zoomed > 30 or DB.zoomed < -15 then DB.zoomed = 0 end
    if speedUntil and now > speedUntil + 10 then SpeedBack() end
    if UnitAffectingCombat("player") then fightAt = now end
    -- 1.23/1.24: gathering and a meal begin at once, also in the moments after a fight (skinning)
    local busy = want == "gather" or want == "meal" or want == "mirror"
    if want ~= "focus" and mode == "focus" and want ~= "travel" and not busy then
        -- wait a moment: the next enemy may be selected right away; after a fight a little
        -- longer (looting, the next pull)
        idleSince = idleSince or now
        if now - idleSince < DB.delay then return end
        if now - fightAt < (DB.afterFight or 0) then return end
    else
        idleSince = nil
    end
    if want ~= mode then
        Go(want, (want == "focus" or want == "gather" or want == "mirror") and DB.inT or DB.outT)
    end
    Zoom()
    -- 1.10: a quiet moment (no conversation, nothing changing for a second, no target's camera
    -- holding your camera): take the camera into RPG Camera's own view now, not when a step starts
    if not Ours(activeView) and not DB.home and not UnitExists("npc")
        and now >= quietAt and now - modeAt >= 1 and not speedUntil then
        TakeCamera()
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
        or m == "rest" and "the inn camera is back to its first setting."
        or m == "gather" and "the gathering camera is back to its first setting."
        or m == "meal" and "the meal camera is back to its first setting."
        or m == "mirror" and "the character screen's camera is back to its first setting."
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

-- 1.21: riding at the shoulder's height (as tuned on Naisra; 1.20: 0.2 higher)
local function RideOf(idle) return { h = idle.h * 0.35, v = idle.v - 0.02, p = idle.p } end
local function RestOf(idle) return { h = idle.h, v = idle.v - DROP, p = idle.p } end
-- 1.23/1.24: only lower, never nearer or tilted (UnitXP's height steps are 0.11 each)
local function GatherOf(idle) return { h = idle.h, v = idle.v - GATHER_DROP, p = idle.p } end
local function MealOf(idle) return { h = idle.h, v = idle.v - MEAL_DROP, p = idle.p } end
-- 1.25: the mirror looks at your face, so you stand right of the middle whichever shoulder you chose
-- (Looking Glass fills the left half of the screen); height and pitch are the shoulder camera's
local function MirrorOf(idle) return { h = -MIRROR_SIDE, v = idle.v, p = idle.p } end

-- the first camera of each moment, on the shoulder the player chose
FirstPose = function(m)
    local side = (DB and DB.idle and DB.idle.h < 0) and -1 or 1
    local idle = { h = SHOULDER * side, v = 0, p = 0 }
    if m == "focus" then return { h = 0, v = RISE, p = 0 } end
    if m == "ride" then return RideOf(idle) end
    if m == "rest" then return RestOf(idle) end
    if m == "gather" then return GatherOf(idle) end
    if m == "meal" then return MealOf(idle) end
    if m == "mirror" then return MirrorOf(idle) end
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
        who = "enemy",     -- "enemy": only what you can attack; "all": anything you select (1.21: enemy, was all)
        inT = 0.6,         -- seconds to the middle
        outT = 1.0,        -- seconds back over the shoulder
        delay = 1.0,       -- seconds with nothing selected before it goes back
        sway = 1,          -- how much it sways with your steps (0: not at all, 2: twice as much)
        breathe = true,    -- standing still, it breathes
        shake = true,      -- hard hits and landings are felt
        zoom = ZOOM,       -- mouse-wheel steps back while looking at a target (0: not at all)
        rideZoom = RIDE_ZOOM,   -- 1.5: steps back on a mount
        restZoom = REST_ZOOM,   -- 1.5: steps nearer in an inn or a city
        flightZoom = FLIGHT_ZOOM,   -- 1.17: steps back on a flight (0: not at all)
        flightT = FLIGHT_T,     -- 1.17: seconds it takes
        restCam = true,    -- 1.5: the inn camera (nearer and lower)
        gatherCam = true,  -- 1.23: down to your hands while gathering
        mealCam = true,    -- 1.24: down with you while eating or drinking
        mirrorCam = true,  -- 1.25: Looking Glass turns the camera to your face
        mirrorDist = MIRROR_DIST,   -- 1.25: yards from you
        afterFight = AFTER_FIGHT,   -- 1.5: seconds the fight camera stays after a fight
        zoomed = 0,        -- steps out (or in) right now
        idle = idle,
        focus = { h = 0, v = v + RISE, p = p },
        ride = RideOf(idle),
        rest = RestOf(idle),
        gather = GatherOf(idle),
        meal = MealOf(idle),
        mirror = MirrorOf(idle),
    }
end

-- 1.21: a new computer. Only AddOns and the DLLs are moved there and the WTF folder starts empty, so
-- the camera settings tuned on the old one (they live in Config.wtf, which an addon cannot ship) are
-- put in once for the whole install. Not where a camera is already set up: a character that has RPG
-- Camera settings, or UnitXP's shoulder already moved. The game reads its saved views (2-5) only when
-- it starts, so they are there after the game is started again; the rest works at once (field of
-- view after a /reload).
local SETUP = {
    { "FoV", "2.1" },                                                                   -- SuperWoW
    { "cameraView", "5" },
    { "cameraDistanceA", "2.6" }, { "cameraPitchA", "2" }, { "cameraYawA", "335" },     -- dialog (view 2)
    { "cameraDistanceB", "8.5" }, { "cameraPitchB", "11" }, { "cameraYawB", "0" },
    { "cameraDistanceC", "8.5" }, { "cameraPitchC", "11" }, { "cameraYawC", "0" },
    { "cameraDistanceD", "8.5" }, { "cameraPitchD", "11" }, { "cameraYawD", "0" },      -- default (view 5)
    { "cameraDistanceMax", "50" }, { "cameraDistanceMaxFactor", "2" },
    { "cameraYawMoveSpeed", "180" }, { "cameraYawSmoothSpeed", "190" },
    { "cameraCustomViewSmoothing", "1" }, { "cameraSmoothTrackingStyle", "0" },
    { "cameraBobbing", "1" }, { "cameraWaterCollision", "0" },
}
local setupSeen = false

local function FirstInstall(newChar)
    if setupSeen then return end
    setupSeen = true
    if type(RPGCameraSetup) ~= "table" then RPGCameraSetup = {} end
    if RPGCameraSetup.done then return end
    RPGCameraSetup.done = true
    local u = type(UnitXP_SP3_Addon) == "table" and UnitXP_SP3_Addon or {}
    if not newChar or mabs(tonumber(u.cameraHorizontalDisplacement) or 0) >= 0.05 then return end
    for i = 1, tgetn(SETUP) do pcall(SetCVar, SETUP[i][1], SETUP[i][2]) end
    RPGCameraSetup.written = date and date("%Y-%m-%d") or true
    Print("a new install: the camera settings are in (field of view, dialog and default views, speeds). "
        .. "Quit the game and start it again once, so the saved views load.")
end

local function InitDB()
    if type(RPGCameraDB) ~= "table" or type(RPGCameraDB.idle) ~= "table" or type(RPGCameraDB.focus) ~= "table" then
        RPGCameraDB = Defaults()
    end
    DB = RPGCameraDB
    if type(DB.ride) ~= "table" then DB.ride = RideOf(DB.idle) end   -- 1.0 had no riding camera
    if type(DB.rest) ~= "table" then DB.rest = RestOf(DB.idle) end   -- 1.5: the inn camera
    if type(DB.gather) ~= "table" then DB.gather = GatherOf(DB.idle) end   -- 1.23: from your shoulder camera
    if type(DB.meal) ~= "table" then DB.meal = MealOf(DB.idle) end         -- 1.24
    if type(DB.mirror) ~= "table" then DB.mirror = MirrorOf(DB.idle) end   -- 1.25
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
        if DB.zoom == 1 then DB.zoom = 2 end   -- 1.21: 1.5's two (the default is three now)
    end
    -- 1.13: 1.12 noted only a distance in the inn; that is forgotten (the next visit keeps a camera)
    DB.inInn, DB.innDist = nil, nil
    -- 1.10: your camera kept by a target's camera was always in view 4 before. (Not at the inn:
    -- there, since 1.11, a target's camera keeps no view on purpose, the inn's view holds yours;
    -- a /reload with the innkeeper selected put back view 4, the camera from the door.)
    -- 1.20: once only; since 1.20 a target's camera outside keeps no view when yours was turned away
    -- 1.22: the inn and city zoom is off: once for every character (/rpgcam restzoom brings it back)
    if not DB.fix122 then
        DB.fix122 = true
        DB.restZoom = 0
    end
    if not DB.fix120 then
        DB.fix120 = true
        if DB.home and not DB.homeView and not DB.innView then DB.homeView = 4 end
    end
    -- 1.9: 1.8 zoomed in tiny pieces every frame and the game took each piece as a whole step:
    -- the camera went to its farthest or into you, and what RPG Camera knew of it was wrong.
    -- Forget it all, and put the camera on your default view (ImmersiveDialogUI's view 5) once.
    if not DB.fix19 then
        DB.fix19, DB.fix17 = true, true
        DB.zoomed, DB.home, DB.preZoom, DB.restIn, DB.back3 = 0, nil, nil, nil, nil
        DB.back5 = true
    end
    -- 1.7: 1.5 and 1.6 kept your camera in view 3; it is in view 4 now
    if not DB.fix17 then
        DB.fix17 = true
        if DB.home then DB.home, DB.back3 = nil, true end
    end
    -- 1.6: the inn camera's one step hardly showed
    if not DB.fix16 then
        DB.fix16 = true
        if DB.restZoom == 1 then DB.restZoom = 2.5 end   -- 1.22: 1.6's value (the default is 0 now)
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
    DEFAULT_CHAT_FRAME:AddMessage("  gathering: " .. Show(DB.gather) .. (DB.gatherCam and "" or " (off)"))
    DEFAULT_CHAT_FRAME:AddMessage("  eating or drinking: " .. Show(DB.meal) .. (DB.mealCam and "" or " (off)"))
    DEFAULT_CHAT_FRAME:AddMessage(string.format("  the character screen (Looking Glass): %s, %.1f yards%s", Show(DB.mirror),
        DB.mirrorDist or MIRROR_DIST, DB.mirrorCam and "" or " (off)"))
    DEFAULT_CHAT_FRAME:AddMessage(string.format("  wheel steps: %.1f back at a target, %.1f back on a mount, %.1f nearer at an inn,"
        .. " %.1f back on a flight; after a fight it waits %d seconds", DB.zoom or 0, DB.rideZoom or 0, DB.restZoom or 0,
        DB.flightZoom or 0, DB.afterFight or 0))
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
    DB.gather.h = -DB.gather.h
    DB.meal.h = -DB.meal.h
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

-- 1.25: Looking Glass (the character screen) opens (true) or closes (false). The answer: true when
-- RPG Camera turns the camera (and turns it back); false when it does not (no UnitXP SP3, RPG
-- Camera off, or /rpgcam mirror off), and the caller turns the camera itself.
function RPGCamera_Mirror(on)
    mirror.want = on and true or false
    if not DB or noMod or not ready then return false end
    if not on then
        Look()
        Zoom()   -- also with RPG Camera turned off meanwhile: your camera comes back
        return true
    end
    if not DB.on or not DB.mirrorCam then return false end
    Look()
    return true
end

BINDING_HEADER_RPGCAMERA = "RPG Camera"
BINDING_NAME_RPGCAMERA_SWAP = "Swap shoulder"
BINDING_NAME_RPGCAMERA_TOGGLE = "RPG Camera on/off"
BINDING_NAME_RPGCAMERA_PANIC = "Camera back to default (panic)"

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
    elseif cmd == "flight" and (tonumber(rest) or rest == "off") then
        DB.flightZoom = rest == "off" and 0 or Clamp(tonumber(rest), 0, 15)
        if ready then Zoom() end
        Print(DB.flightZoom > 0 and string.format("on a flight it draws back %.1f mouse-wheel steps, slowly; your camera comes back when you land.", DB.flightZoom)
            or "on a flight it stays as near as you set it.")
    elseif cmd == "inn" then
        DB.restCam = OnOff(rest, DB.restCam)
        if ready then Look() end
        Print(DB.restCam and "in an inn or a city the camera comes a little nearer and lower." or "no inn camera.")
    elseif cmd == "gather" then
        DB.gatherCam = OnOff(rest, DB.gatherCam)
        if ready then Look() end
        Print(DB.gatherCam and "gathering a herb, mining or skinning, the camera comes down to your hands." or "no gathering camera.")
    elseif cmd == "meal" then
        DB.mealCam = OnOff(rest, DB.mealCam)
        if ready then Look() end
        Print(DB.mealCam and "eating or drinking, the camera comes down with you." or "no meal camera.")
    elseif cmd == "mirror" and (tonumber(rest) or rest == "on" or rest == "off" or rest == "") then
        if tonumber(rest) then DB.mirrorDist = Clamp(tonumber(rest), 2, 12)
        else DB.mirrorCam = OnOff(rest, DB.mirrorCam) end
        Print(DB.mirrorCam and string.format("the character screen turns the camera to your face, %.1f yards from you.", DB.mirrorDist or MIRROR_DIST)
            or "the character screen leaves the camera to the game (it only turns round).")
    elseif cmd == "hold" and tonumber(rest) then
        DB.afterFight = Clamp(tonumber(rest), 0, 15)
        Print(string.format("after a fight the camera waits %d seconds.", DB.afterFight))
    elseif cmd == "panic" then
        RPGCamera_Panic()
    elseif cmd == "routes" then
        local n = 0
        if type(DB.routes) == "table" then
            for k, t in pairs(DB.routes) do
                n = n + 1
                DEFAULT_CHAT_FRAME:AddMessage(string.format("  %s: %d s", k, t))
            end
        end
        Print(n > 0 and (n .. " flight routes timed: the camera comes back in before you land on them.")
            or "no flight route timed yet: fly one once (from the flight map) and it is.")
    elseif cmd == "calm" then
        DB.sway, DB.breathe, DB.shake = 0, false, false
        Print("no motion at all: only the shoulder and the middle.")
    elseif cmd == "reset" then
        local keep = { DB.on, DB.zoomed, DB.home, DB.preZoom, DB.homeView, DB.innView, DB.innPre, DB.restIn,
            DB.flightView, DB.flightPre, DB.routes, DB.mirrorOn, DB.mirrorView, DB.mirrorPre, DB.mirrorIn }
        RPGCameraDB = nil
        InitDB()
        -- the camera is still where it is, and RPG Camera's views still hold yours
        DB.zoomed, DB.home, DB.preZoom, DB.homeView = keep[2] or 0, keep[3], keep[4], keep[5]
        DB.innView, DB.innPre, DB.restIn = keep[6], keep[7], keep[8]
        DB.flightView, DB.flightPre = keep[9], keep[10]
        DB.routes = keep[11]
        DB.mirrorOn, DB.mirrorView, DB.mirrorPre, DB.mirrorIn = keep[12], keep[13], keep[14], keep[15]   -- 1.25
        DB.back5 = nil   -- a fresh table asks for 1.9's one-time turn to view 5; the camera stays as it is
        local keepOn = keep[1]
        DB.idle = { h = SHOULDER, v = 0, p = 0 }
        DB.focus = { h = 0, v = RISE, p = 0 }
        DB.ride = RideOf(DB.idle)
        DB.rest = RestOf(DB.idle)
        DB.gather = GatherOf(DB.idle)
        DB.meal = MealOf(DB.idle)
        DB.mirror = MirrorOf(DB.idle)
        DB.on = keepOn
        DB.fix12 = true
        Go(mode or "idle", DB.inT)
        Zoom()
        Print("back to the first settings.")
    else
        Status()
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam on | off | swap | enemy | all | speed <0.2-3> | wait <0-5> | reset")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam sway <0-2> | breathe on|off | shake on|off | calm (no motion)")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam zoom <0-5> | ridezoom <0-8> | restzoom <0-3> | flight <0-15> - mouse-wheel steps (0: off)")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam hold <0-15> - seconds after a fight | inn on|off - the inn camera")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam gather on|off - down to your hands while gathering | meal on|off - down with you at a meal")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam mirror on|off | mirror <2-12> - the character screen's camera, yards from you")
        DEFAULT_CHAT_FRAME:AddMessage("  /rpgcam panic - camera back to your default view at once | routes - timed flights")
        DEFAULT_CHAT_FRAME:AddMessage("  Tune it with /unitxp: with nothing selected you set the shoulder camera,"
            .. " with something selected the one that looks at it, on a mount the riding one,"
            .. " gathering or at a meal those, with the character screen open its camera.")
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
for e in pairs(ACTIVITY) do f:RegisterEvent(e) end   -- 1.23/1.24
f:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
        local newChar = type(RPGCameraDB) ~= "table"
        InitDB()
        FirstInstall(newChar)
        Activity("PLAYER_AURAS_CHANGED")   -- a meal going on through a loading screen or a /reload
        if not HasMod() then
            noMod = true
            f:Hide()
            return
        end
        -- UnitXP's addon puts back its saved camera on login (and a loading screen may reset the
        -- mod): take over, or put the camera back where it belongs, a moment later
        startAt = GetTime() + 0.5
        lastX, speed, vz, falling, riding = nil, 0, 0, false, false
    elseif ACTIVITY[event] then
        -- watched also while RPG Camera is off, so it knows when it is turned on again
        if Activity(event) and ready and DB.on then Look() end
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
            HookTaxi()
            ready = true
        end
        Go(DB.on and Wanted() or "idle", 0.8)
        Glide(0)
        Apply(true)   -- also puts the camera back after a loading screen
        SpeedBack()   -- a zoom speed left set by a /reload in the middle of a step
        if DB.back5 then
            DB.back5 = nil
            MyView(5)
        end
        if DB.back3 then
            -- a camera kept by 1.5 or 1.6 is put back from where they kept it
            DB.back3 = nil
            MyView(3)
            DB.zoomed, DB.preZoom = DB.preZoom or 0, nil
        end
        Zoom()        -- after a /reload or a new login: back to your own camera, if it was left out
        quietAt = GetTime() + QUIET + 0.5   -- which view is on after a login is not known
    end
    if not ready then return end
    if speedUntil and GetTime() >= speedUntil then
        SpeedBack()
        -- 1.22: a camera waiting for the step to end is put back now (also when RPG Camera was
        -- turned off meanwhile: then nothing else would look again)
        Zoom()
    end
    -- 1.22: someone else's view cut into a step: turned to again once the step's time is over
    if reView and GetTime() >= reAt then
        local v = reView
        reView = nil
        if activeView == v and SetView then
            ours = true
            SetView(v)
            ours = nil
        end
    end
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
