-- ORYs hub loader : charge ORYs_hub.lua puis applique le theme gris fonce + renomme l'interface a l'execution
local SRC     = "https://raw.githubusercontent.com/k2xxopoulr-pixel/ORYs-hub/main/ORYs_hub.lua"
local NAME    = "ORYs hub"
local DISCORD = "discord.gg/oryshub"

local Players  = game:GetService("Players")
local CoreGui  = game:GetService("CoreGui")
local roots = {}
pcall(function() if gethui then roots[#roots+1] = gethui() end end)
roots[#roots+1] = CoreGui
local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

-- ecrans deja presents avant le hub : on n'y touche pas
local before = {}
for _, r in ipairs(roots) do for _, g in ipairs(r:GetChildren()) do before[g] = true end end
if pg then for _, g in ipairs(pg:GetChildren()) do before[g] = true end end

-- ---------- texte ----------
local function fixText(s)
    if type(s) ~= "string" or s == "" then return s end
    local o = s
    o = o:gsub("[Ff][Uu][Nn]%s*[Hh][Uu][Bb]", NAME)
    o = o:gsub("[Dd][Ii][Ss][Cc][Oo][Rr][Dd]%.[Gg][Gg]/[%w_%-]+", DISCORD)
    o = o:gsub("[Dd][Ii][Ss][Cc][Oo][Rr][Dd]%.[Cc][Oo][Mm]/[Ii][Nn][Vv][Ii][Tt][Ee]/[%w_%-]+", DISCORD)
    o = o:gsub("^%.?[Gg][Gg]/[%w_%-]+$", ".gg/oryshub")
    return o
end

-- ---------- couleurs (gris fonce) ----------
local function lum(c) return 0.299*c.R + 0.587*c.G + 0.114*c.B end
local function greyBg(c)   local v = 0.06 + lum(c)*0.28; return Color3.new(v, v, v) end
local function greyText(c) local v = 0.45 + lum(c)*0.55; return Color3.new(v, v, v) end
local function same(a, b) return math.abs(a.R-b.R) < 0.004 and math.abs(a.G-b.G) < 0.004 and math.abs(a.B-b.B) < 0.004 end

local function bind(inst, prop, fn)
    local busy = false
    local function apply()
        if busy then return end
        local ok, cur = pcall(function() return inst[prop] end)
        if not ok then return end
        local new = fn(cur)
        if new ~= nil and ((typeof(cur) == "Color3" and not same(cur, new)) or (typeof(cur) == "string" and cur ~= new)) then
            busy = true
            pcall(function() inst[prop] = new end)
            busy = false
        end
    end
    apply()
    pcall(function() inst:GetPropertyChangedSignal(prop):Connect(apply) end)
end

local function seq(cs, f)
    local k = {}
    for i, p in ipairs(cs.Keypoints) do k[i] = ColorSequenceKeypoint.new(p.Time, f(p.Value)) end
    return ColorSequence.new(k)
end

local function handle(d)
    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
        bind(d, "Text", fixText)
        bind(d, "TextColor3", greyText)
        bind(d, "BackgroundColor3", greyBg)
        if d:IsA("TextBox") then bind(d, "PlaceholderText", fixText) end
    elseif d:IsA("Frame") or d:IsA("ScrollingFrame") or d:IsA("CanvasGroup") or d:IsA("ImageLabel") or d:IsA("ImageButton") then
        bind(d, "BackgroundColor3", greyBg)
    end
    if d:IsA("ScrollingFrame") then bind(d, "ScrollBarImageColor3", greyText) end
    if d:IsA("UIStroke") then bind(d, "Color", greyBg) end
    if d:IsA("UIGradient") then
        local busy = false
        local function apply()
            if busy then return end
            busy = true
            pcall(function() d.Color = seq(d.Color, greyBg) end)
            busy = false
        end
        apply()
        pcall(function() d:GetPropertyChangedSignal("Color"):Connect(apply) end)
    end
end

local function take(gui)
    if not gui:IsA("ScreenGui") or before[gui] then return end
    for _, d in ipairs(gui:GetDescendants()) do handle(d) end
    gui.DescendantAdded:Connect(function(d) task.defer(handle, d) end)
end

for _, r in ipairs(roots) do
    for _, g in ipairs(r:GetChildren()) do take(g) end
    r.ChildAdded:Connect(function(g) task.defer(take, g) end)
end
if pg then
    local t0 = os.clock()
    pg.ChildAdded:Connect(function(g) if os.clock() - t0 < 15 then task.defer(take, g) end end)
end

loadstring(game:HttpGet(SRC))()
