--------------------------------------------------------------------------
-- PetSmart: Core/Timers.lua
-- Shared timer text for the feed icon's eating timer and the pet buff bar.
--
-- Each of those can use either:
--   "petsmart" - PetSmart draws its own timer text (cooldown-count addons
--                such as tullaCTC or OmniCC can't change it), or
--   "game"     - the game's own cooldown timer, which those addons style.
--
-- PetSmart's own text follows the same idea as tullaCTC's default look:
-- normal text while there's plenty of time left, then red (and a little
-- larger) once it drops to a chosen number of seconds.
-- Per-profile settings: eatTimerStyle, petAuraTimerStyle, timerTextScale
-- (percent), timerRedBelow (seconds, 0 = never), timerEnlargeRed.
--------------------------------------------------------------------------
local addonName, ns = ...

local T = {}
ns.Timer = T

T.MIN_SCALE, T.MAX_SCALE = 50, 200
T.MIN_RED, T.MAX_RED = 0, 30
T.RED_GROW = 1.25 -- how much larger the text gets once it turns red

local function Profile(key, default)
    local v = ns.profile and ns.profile[key]
    if v == nil then return default end
    return v
end

-- Does this element ("eatTimerStyle" / "petAuraTimerStyle") use the game's timer?
function T.UseGame(key)
    return Profile(key, "petsmart") == "game"
end

function T.Scale() return math.max(T.MIN_SCALE, math.min(T.MAX_SCALE, Profile("timerTextScale", 100))) / 100 end
function T.RedBelow() return math.max(T.MIN_RED, math.min(T.MAX_RED, Profile("timerRedBelow", 5))) end

-- "1h", "3m", "45", "10", then tenths under ten seconds ("9.9", "9.8"...
-- "0.1"), like tullaCTC's tenths-of-seconds display.
function T.Format(left)
    if not left or left <= 0 then return "" end
    if left >= 3600 then return ("%dh"):format(math.floor(left / 3600 + 0.5)) end
    if left >= 60 then return ("%dm"):format(math.floor(left / 60 + 0.5)) end
    if left >= 10 then return ("%d"):format(math.ceil(left)) end
    local tenths = math.floor(left * 10) / 10
    if tenths <= 0 then return "" end
    return ("%.1f"):format(tenths)
end

-- Writes `left` seconds into a font string: the chosen size (baseSize x the
-- Timer Text Size setting), white normally, red once it's at or under the
-- Turn Red setting (and a little larger if Enlarge When Red is on).
function T.Apply(fs, left, baseSize, r, g, b)
    if not fs then return end
    local text = T.Format(left)
    local red = text ~= "" and T.RedBelow() > 0 and left <= T.RedBelow()
    local size = math.floor((baseSize or 12) * T.Scale() * ((red and Profile("timerEnlargeRed", true)) and T.RED_GROW or 1) + 0.5)
    if fs.petSmartSize ~= size then
        local path, _, flags = fs:GetFont()
        if path then
            fs:SetFont(path, size, (flags and flags ~= "") and flags or "OUTLINE")
            fs.petSmartSize = size
        end
    end
    if red then
        fs:SetTextColor(1, 0.15, 0.15)
    else
        fs:SetTextColor(r or 1, g or 1, b or 1)
    end
    fs:SetText(text)
end

-- Something about the timers changed in Options: redraw both.
function T.Refresh()
    if ns.PetAuraBar and ns.PetAuraBar.Update then ns.PetAuraBar.Update() end
    if ns.UpdateEatTimer then ns.UpdateEatTimer(true) end
end
