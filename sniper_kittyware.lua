--[[
    KittyWare - Sniper Duels
    Aim | ESP | Visuals
    Custom UI | No external libraries
    Skybox creds to larpclaude. on dc
]]

---------- Services ----------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Always get fresh camera reference (can change on respawn)
local function getCamera()
    return Workspace.CurrentCamera
end

---------- Theme ----------
local rgb = Color3.fromRGB
local ud2 = UDim2.new

local COLORS = {
    bg        = rgb(18, 18, 22),
    sidebar   = rgb(14, 14, 18),
    card      = rgb(25, 25, 32),
    cardHover = rgb(32, 32, 42),
    accent    = rgb(255, 255, 255),
    text      = rgb(230, 230, 230),
    dim       = rgb(140, 140, 150),
    divider   = rgb(40, 40, 50),
    slider_bg = rgb(35, 35, 45),
    toggle_on = rgb(120, 255, 160),
    toggle_off= rgb(60, 60, 70),
    danger    = rgb(255, 80, 80),
}

-- Font.new() crashes on many executors — use pcall with Enum.Font fallback
local FONT, FONT_BOLD, FONT_SEMI
local useFontFace = false
local ok1, f1 = pcall(function() return Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium) end)
local ok2, f2 = pcall(function() return Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold) end)
local ok3, f3 = pcall(function() return Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold) end)
if ok1 and ok2 and ok3 then
    FONT = f1; FONT_BOLD = f2; FONT_SEMI = f3; useFontFace = true
end

-- If Font.new failed, make FONT vars safe dummy tables that won't crash
-- when assigned to FontFace (the assignment will just silently fail via pcall wrappers)
if not useFontFace then
    -- Create a safe dummy so "FontFace = FONT" doesn't error on the value itself
    local dummy = {}
    setmetatable(dummy, {__tostring = function() return "GothamSSm" end})
    FONT = dummy; FONT_BOLD = dummy; FONT_SEMI = dummy
end

-- Each FontFace assignment is individually wrapped in pcall throughout the script

-- Check Drawing API availability
local hasDrawing = false
pcall(function()
    if Drawing and Drawing.new then
        local test = Drawing.new("Line")
        test:Remove()
        hasDrawing = true
    end
end)

---------- Skybox Data ----------
local Skyboxes = {
    ["Default"] = nil, -- restore original
    ["Afternoon"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://162001926", SkyboxDn = "rbxassetid://161998893",
        SkyboxFt = "rbxassetid://162001897", SkyboxBk = "rbxassetid://162001887",
        SkyboxLf = "rbxassetid://162001904", SkyboxRt = "rbxassetid://162001919",
    },
    ["Blue Space"] = {
        StarCount = 0, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://367149078", SkyboxDn = "rbxassetid://367147970",
        SkyboxFt = "rbxassetid://366731193", SkyboxBk = "rbxassetid://366731024",
        SkyboxLf = "rbxassetid://366731613", SkyboxRt = "rbxassetid://366731514",
    },
    ["Classic Roblox"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://11138465883", SkyboxDn = "rbxassetid://11138453351",
        SkyboxFt = "rbxassetid://11138458027", SkyboxBk = "rbxassetid://11138450201",
        SkyboxLf = "rbxassetid://11138460736", SkyboxRt = "rbxassetid://11138463127",
        SunTextureId = "rbxassetid://11138537872",
    },
    ["Dusk"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://9778106496", SkyboxDn = "rbxassetid://9778110864",
        SkyboxFt = "rbxassetid://9778101192", SkyboxBk = "rbxassetid://9778108979",
        SkyboxLf = "rbxassetid://9778103329", SkyboxRt = "rbxassetid://9778104889",
    },
    ["Dawn"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://323478865", SkyboxDn = "rbxassetid://323481190",
        SkyboxFt = "rbxassetid://323480314", SkyboxBk = "rbxassetid://323479840",
        SkyboxLf = "rbxassetid://323480786", SkyboxRt = "rbxassetid://323480131",
    },
    ["Dark Skies"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://149397702", SkyboxDn = "rbxassetid://149397686",
        SkyboxFt = "rbxassetid://149397697", SkyboxBk = "rbxassetid://149397692",
        SkyboxLf = "rbxassetid://149397684", SkyboxRt = "rbxassetid://149397688",
    },
    ["Earth"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://15753304473", SkyboxDn = "rbxassetid://15753362674",
        SkyboxFt = "rbxassetid://15753305823", SkyboxBk = "rbxassetid://15753305495",
        SkyboxLf = "rbxassetid://15753310707", SkyboxRt = "rbxassetid://15753304774",
    },
    ["Ethereal"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://16823395515", SkyboxDn = "rbxassetid://16823388586",
        SkyboxFt = "rbxassetid://16823390254", SkyboxBk = "rbxassetid://16823386986",
        SkyboxLf = "rbxassetid://16823392344", SkyboxRt = "rbxassetid://16823394120",
    },
    ["Galaxy"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://2049518578", SkyboxDn = "rbxassetid://2049519279",
        SkyboxFt = "rbxassetid://2049519882", SkyboxBk = "rbxassetid://2049520382",
        SkyboxLf = "rbxassetid://2049522478", SkyboxRt = "rbxassetid://2049521207",
    },
    ["Heaven"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://7951703855", SkyboxDn = "rbxassetid://7951706908",
        SkyboxFt = "rbxassetid://7951694757", SkyboxBk = "rbxassetid://7951826533",
        SkyboxLf = "rbxassetid://7951697216", SkyboxRt = "rbxassetid://7951700251",
    },
    ["Milky Way"] = {
        StarCount = 0, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://714276621", SkyboxDn = "rbxassetid://714276541",
        SkyboxFt = "rbxassetid://714276657", SkyboxBk = "rbxassetid://714276643",
        SkyboxLf = "rbxassetid://714276648", SkyboxRt = "rbxassetid://714276638",
    },
    ["Nebula"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://171448889", SkyboxDn = "rbxassetid://171448902",
        SkyboxFt = "rbxassetid://171448848", SkyboxBk = "rbxassetid://171448875",
        SkyboxLf = "rbxassetid://171448933", SkyboxRt = "rbxassetid://171448925",
    },
    ["Night"] = {
        StarCount = 0, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://12064131", SkyboxDn = "rbxassetid://12064152",
        SkyboxFt = "rbxassetid://12064121", SkyboxBk = "rbxassetid://12064107",
        SkyboxLf = "rbxassetid://12063984", SkyboxRt = "rbxassetid://12064115",
    },
    ["Ocean Sky"] = {
        StarCount = 3000, SunAngularSize = 1, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://11854708161", SkyboxDn = "rbxassetid://11854687121",
        SkyboxFt = "rbxassetid://11854693863", SkyboxBk = "rbxassetid://11854686548",
        SkyboxLf = "rbxassetid://11854696162", SkyboxRt = "rbxassetid://11854698541",
        SunTextureId = "rbxassetid://4774583925", MoonTextureId = "rbxassetid://4774580371",
    },
    ["Pink Clouds"] = {
        StarCount = 1334, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://271077958", SkyboxDn = "rbxassetid://271077243",
        SkyboxFt = "rbxassetid://271042556", SkyboxBk = "rbxassetid://271042516",
        SkyboxLf = "rbxassetid://271042310", SkyboxRt = "rbxassetid://271042467",
    },
    ["Red Dusk"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://136208328681929", SkyboxDn = "rbxassetid://123407860042117",
        SkyboxFt = "rbxassetid://132624761762466", SkyboxBk = "rbxassetid://85146619291315",
        SkyboxLf = "rbxassetid://102069641249982", SkyboxRt = "rbxassetid://136526747107728",
    },
    ["Saturn"] = {
        StarCount = 3000, SunAngularSize = 10, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://1898736761", SkyboxDn = "rbxassetid://1898727189",
        SkyboxFt = "rbxassetid://1898722814", SkyboxBk = "rbxassetid://1898724755",
        SkyboxLf = "rbxassetid://1898729298", SkyboxRt = "rbxassetid://1898741025",
        MoonTextureId = "rbxassetid://0",
    },
    ["Solid Black"] = {
        StarCount = 0, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://2013298", SkyboxDn = "rbxassetid://2013298",
        SkyboxFt = "rbxassetid://2013298", SkyboxBk = "rbxassetid://2013298",
        SkyboxLf = "rbxassetid://2013298", SkyboxRt = "rbxassetid://2013298",
    },
    ["White"] = {
        StarCount = 0, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://321136141", SkyboxDn = "rbxassetid://321136141",
        SkyboxFt = "rbxassetid://321136141", SkyboxBk = "rbxassetid://321136141",
        SkyboxLf = "rbxassetid://321136141", SkyboxRt = "rbxassetid://321136141",
    },
    ["Sunset"] = {
        StarCount = 5000, SunAngularSize = 18, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://264907379", SkyboxDn = "rbxassetid://264907909",
        SkyboxFt = "rbxassetid://264909420", SkyboxBk = "rbxassetid://264908339",
        SkyboxLf = "rbxassetid://264909758", SkyboxRt = "rbxassetid://264908886",
    },
    ["Underworld"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://171561009", SkyboxDn = "rbxassetid://171561019",
        SkyboxFt = "rbxassetid://171560968", SkyboxBk = "rbxassetid://171560994",
        SkyboxLf = "rbxassetid://171561065", SkyboxRt = "rbxassetid://171561026",
    },
    ["Green Haze"] = {
        SunAngularSize = 0,
        SkyboxUp = "rbxassetid://160193458", SkyboxDn = "rbxassetid://160193466",
        SkyboxFt = "rbxassetid://160193461", SkyboxBk = "rbxassetid://160193404",
        SkyboxLf = "rbxassetid://160193469", SkyboxRt = "rbxassetid://160193463",
    },
    ["Purple Planet"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://16262366016", SkyboxDn = "rbxassetid://16262358026",
        SkyboxFt = "rbxassetid://16262360469", SkyboxBk = "rbxassetid://16262356578",
        SkyboxLf = "rbxassetid://16262362003", SkyboxRt = "rbxassetid://16262363873",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Blizzard"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://16653228333", SkyboxDn = "rbxassetid://16653222701",
        SkyboxFt = "rbxassetid://16653224051", SkyboxBk = "rbxassetid://16653221738",
        SkyboxLf = "rbxassetid://16653225849", SkyboxRt = "rbxassetid://16653227200",
        SunTextureId = "rbxassetid://6196665106", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Winter"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://155674931", SkyboxDn = "rbxassetid://155674246",
        SkyboxFt = "rbxassetid://155657609", SkyboxBk = "rbxassetid://155657655",
        SkyboxLf = "rbxassetid://155657671", SkyboxRt = "rbxassetid://155657619",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Flaming Sunset"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://415688354", SkyboxDn = "rbxassetid://415688193",
        SkyboxFt = "rbxassetid://415688242", SkyboxBk = "rbxassetid://415688378",
        SkyboxLf = "rbxassetid://415688310", SkyboxRt = "rbxassetid://415688274",
        SunTextureId = "rbxassetid://6196665106", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Hell"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://11730857150", SkyboxDn = "rbxassetid://11730842997",
        SkyboxFt = "rbxassetid://11730849615", SkyboxBk = "rbxassetid://11730840088",
        SkyboxLf = "rbxassetid://11730852920", SkyboxRt = "rbxassetid://11730855491",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Nether World"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://14365019327", SkyboxDn = "rbxassetid://14365023350",
        SkyboxFt = "rbxassetid://14365018399", SkyboxBk = "rbxassetid://14365019002",
        SkyboxLf = "rbxassetid://14365018705", SkyboxRt = "rbxassetid://14365018143",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["New York"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://11333967970", SkyboxDn = "rbxassetid://11333969768",
        SkyboxFt = "rbxassetid://11333964303", SkyboxBk = "rbxassetid://11333973069",
        SkyboxLf = "rbxassetid://11333971332", SkyboxRt = "rbxassetid://11333982864",
        SunTextureId = "rbxassetid://6196665106", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Purple Space"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://15983964246", SkyboxDn = "rbxassetid://15983966825",
        SkyboxFt = "rbxassetid://5260817288", SkyboxBk = "rbxassetid://15983968922",
        SkyboxLf = "rbxassetid://15983967420", SkyboxRt = "rbxassetid://15983966246",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Flame"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://6286790025", SkyboxDn = "rbxassetid://6286782353",
        SkyboxFt = "rbxassetid://6286784186", SkyboxBk = "rbxassetid://6286780109",
        SkyboxLf = "rbxassetid://6286785801", SkyboxRt = "rbxassetid://6286788245",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Purple Clouds"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://570557727", SkyboxDn = "rbxassetid://570557775",
        SkyboxFt = "rbxassetid://570557559", SkyboxBk = "rbxassetid://570557514",
        SkyboxLf = "rbxassetid://570557620", SkyboxRt = "rbxassetid://570557672",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Lunar Night"] = {
        StarCount = 0, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://187712111", SkyboxDn = "rbxassetid://187712428",
        SkyboxFt = "rbxassetid://187712836", SkyboxBk = "rbxassetid://187713366",
        SkyboxLf = "rbxassetid://187713755", SkyboxRt = "rbxassetid://187714525",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["FPS Boost"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://11457548274", SkyboxDn = "rbxassetid://11457548274",
        SkyboxFt = "rbxassetid://11457548274", SkyboxBk = "rbxassetid://11457548274",
        SkyboxLf = "rbxassetid://11457548274", SkyboxRt = "rbxassetid://11457548274",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Valentines"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://11427771954", SkyboxDn = "rbxassetid://11427770685",
        SkyboxFt = "rbxassetid://11427769401", SkyboxBk = "rbxassetid://11427769401",
        SkyboxLf = "rbxassetid://11427769401", SkyboxRt = "rbxassetid://11427769401",
    },
    ["Milkyway 2"] = {
        StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://137817405681365", SkyboxDn = "rbxassetid://108406529909981",
        SkyboxFt = "rbxassetid://104400530594543", SkyboxBk = "rbxassetid://129876530632297",
        SkyboxLf = "rbxassetid://73372229972523", SkyboxRt = "rbxassetid://87408857415924",
        SunTextureId = "rbxassetid://8281961896", MoonTextureId = "rbxassetid://6444320592",
    },
    ["Vertical Milky Way"] = {
        StarCount = 3000, SunAngularSize = 1.44, MoonAngularSize = 0.57,
        SkyboxUp = "rbxassetid://5559302033", SkyboxDn = "rbxassetid://5559290893",
        SkyboxFt = "rbxassetid://5559300879", SkyboxBk = "rbxassetid://5559289158",
        SkyboxLf = "rbxassetid://5559292825", SkyboxRt = "rbxassetid://5559302989",
    },
    ["SFOTH"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://1014449", SkyboxDn = "rbxassetid://1012891",
        SkyboxFt = "rbxassetid://1012887", SkyboxBk = "rbxassetid://1012890",
        SkyboxLf = "rbxassetid://1012889", SkyboxRt = "rbxassetid://1012888",
    },
    ["Pink Mountains"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0,
        SkyboxUp = "rbxassetid://160188588", SkyboxDn = "rbxassetid://160188614",
        SkyboxFt = "rbxassetid://160188609", SkyboxBk = "rbxassetid://160188495",
        SkyboxLf = "rbxassetid://160188589", SkyboxRt = "rbxassetid://160188597",
    },
    ["Aesthetic Mountains"] = {
        StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11,
        SkyboxUp = "rbxassetid://15470207755", SkyboxDn = "rbxassetid://15470151245",
        SkyboxFt = "rbxassetid://15470200128", SkyboxBk = "rbxassetid://15470198023",
        SkyboxLf = "rbxassetid://15470202648", SkyboxRt = "rbxassetid://15470204862",
        SunTextureId = "rbxassetid://6196665106", MoonTextureId = "rbxassetid://6444320592",
    },
}

-- Build sorted skybox name list
local skyboxNames = {}
for name in pairs(Skyboxes) do
    table.insert(skyboxNames, name)
end
table.sort(skyboxNames)

---------- Settings ----------
local Settings = {
    -- Aim
    AimEnabled     = false,
    AimKey         = "C",
    AimMode        = "Hold",
    AimPart        = "Head",
    AimSmoothing   = 5,
    AimFOV         = 200,
    ShowFOV        = true,
    FOVColor       = "White",
    SilentAim      = false,
    Prediction     = 0,
    -- ESP
    BoxESP         = false,
    NameESP        = false,
    HealthESP      = false,
    DistESP        = false,
    TracerESP      = false,
    TracerOrigin   = "Bottom",
    SkeletonESP    = false,
    BoxFill        = false,
    BoxFillAlpha   = 0.5,
    FOVFill        = false,
    FOVFillAlpha   = 0.15,
    ESPColor       = "White",
    BulletTracers  = false,
    Chams          = false,
    ChamsColor     = "Red",
    TeamCheck      = true,
    TeamColor      = false,
    -- Visuals
    Skybox         = "Default",
    Fullbright     = false,
    NoFog          = false,
    -- Keybind List
    ShowKeybinds   = true,
}

---------- Helpers ----------
local function tweenProp(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

local function roundify(f, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = f
end

local function addStroke(f, col, thick)
    local s = Instance.new("UIStroke"); s.Color = col or COLORS.divider; s.Thickness = thick or 1; s.Parent = f
end

local function getChar() return player.Character or player.CharacterAdded:Wait() end
local function getRoot() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHumanoid() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end

---------- GUI Setup ----------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KittyWare_SniperDuels"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true

pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
        ScreenGui.Parent = game:GetService("CoreGui")
    end
end)
if not ScreenGui.Parent then pcall(function() if gethui then ScreenGui.Parent = gethui() end end) end
if not ScreenGui.Parent then ScreenGui.Parent = player:WaitForChild("PlayerGui") end

---------- Blur ----------
local blurEffect = Instance.new("BlurEffect"); blurEffect.Size = 0; blurEffect.Parent = Lighting

---------- Main Frame ----------
local MainFrame = Instance.new("Frame")
MainFrame.Size = ud2(0, 500, 0, 360)
MainFrame.Position = ud2(0.5, -250, 0.5, -180)
MainFrame.BackgroundColor3 = COLORS.bg
MainFrame.BackgroundTransparency = 0.15
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
roundify(MainFrame, 10)
addStroke(MainFrame, rgb(50, 50, 60), 1)

---------- Snowfall ----------
local snowContainer = Instance.new("Frame")
snowContainer.Size = ud2(1, 0, 1, 0)
snowContainer.BackgroundTransparency = 1
snowContainer.ClipsDescendants = true
snowContainer.ZIndex = 1
snowContainer.Parent = MainFrame

task.spawn(function()
    while MainFrame and MainFrame.Parent do
        if MainFrame.Visible then
            local flake = Instance.new("Frame")
            flake.Size = ud2(0, math.random(2, 4), 0, math.random(2, 4))
            local sx = math.random(0, 100) / 100
            flake.Position = ud2(sx, 0, 0, -5)
            flake.BackgroundColor3 = rgb(255, 255, 255)
            flake.BackgroundTransparency = math.random(50, 85) / 100
            flake.BorderSizePixel = 0
            flake.ZIndex = 1
            flake.Parent = snowContainer
            roundify(flake, 3)
            local drift = (math.random() - 0.5) * 0.08
            local dur = math.random(30, 60) / 10
            tweenProp(flake, {Position = ud2(sx + drift, 0, 1.05, 0)}, dur)
            task.delay(dur, function() pcall(function() flake:Destroy() end) end)
        end
        task.wait(0.15)
    end
end)

---------- Sidebar ----------
local Sidebar = Instance.new("Frame")
Sidebar.Size = ud2(0, 120, 1, 0)
Sidebar.BackgroundColor3 = COLORS.sidebar
Sidebar.BackgroundTransparency = 0.3
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 3
Sidebar.Parent = MainFrame
roundify(Sidebar, 10)

local Logo = Instance.new("ImageLabel")
Logo.Size = ud2(0, 40, 0, 40)
Logo.Position = ud2(0.5, -20, 0, 12)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://140363064615541"
Logo.ZIndex = 4
Logo.Parent = Sidebar

local Title = Instance.new("TextLabel")
Title.Size = ud2(1, 0, 0, 14)
Title.Position = ud2(0, 0, 0, 55)
Title.BackgroundTransparency = 1
Title.Text = "KittyWare"
pcall(function() Title.FontFace = FONT_BOLD end)
Title.TextSize = 12
Title.TextColor3 = COLORS.accent
Title.ZIndex = 4
Title.Parent = Sidebar

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = ud2(1, 0, 0, 11)
Subtitle.Position = ud2(0, 0, 0, 69)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "Sniper Duels"
pcall(function() Subtitle.FontFace = FONT end)
Subtitle.TextSize = 9
Subtitle.TextColor3 = COLORS.dim
Subtitle.ZIndex = 4
Subtitle.Parent = Sidebar

local sideDivider = Instance.new("Frame")
sideDivider.Size = ud2(0.7, 0, 0, 1)
sideDivider.Position = ud2(0.15, 0, 0, 86)
sideDivider.BackgroundColor3 = COLORS.divider
sideDivider.BorderSizePixel = 0
sideDivider.ZIndex = 4
sideDivider.Parent = Sidebar

---------- Page System ----------
local pages = {}
local tabButtons = {}
local currentPage = nil

local ContentArea = Instance.new("Frame")
ContentArea.Size = ud2(1, -125, 1, -40)
ContentArea.Position = ud2(0, 122, 0, 36)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 3
ContentArea.Parent = MainFrame

local function createPage(name)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = ud2(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = COLORS.dim
    scroll.CanvasSize = ud2(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Visible = false
    scroll.ZIndex = 3
    scroll.Parent = ContentArea
    local layout = Instance.new("UIListLayout"); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Padding = UDim.new(0, 5); layout.Parent = scroll
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 4); pad.PaddingTop = UDim.new(0, 2); pad.Parent = scroll
    pages[name] = scroll
    return scroll
end

local function switchPage(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabButtons) do
        if n == name then
            b.BackgroundColor3 = COLORS.card; b.BackgroundTransparency = 0; b.TextColor3 = COLORS.accent
        else
            b.BackgroundColor3 = COLORS.sidebar; b.BackgroundTransparency = 1; b.TextColor3 = COLORS.dim
        end
    end
    currentPage = name
end

local tabNames = {"Aim", "ESP", "Visuals", "Config"}
for i, name in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    btn.Size = ud2(0.85, 0, 0, 26)
    btn.Position = ud2(0.075, 0, 0, 86 + (i * 30))
    btn.BackgroundColor3 = COLORS.sidebar
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.Text = name
    pcall(function() btn.FontFace = FONT_SEMI end)
    btn.TextSize = 11
    btn.TextColor3 = COLORS.dim
    btn.AutoButtonColor = false
    btn.ZIndex = 4
    btn.Parent = Sidebar
    roundify(btn, 5)
    btn.MouseEnter:Connect(function() if currentPage ~= name then tweenProp(btn, {TextColor3 = COLORS.text}, 0.15) end end)
    btn.MouseLeave:Connect(function() if currentPage ~= name then tweenProp(btn, {TextColor3 = COLORS.dim}, 0.15) end end)
    btn.MouseButton1Click:Connect(function() switchPage(name) end)
    tabButtons[name] = btn
    createPage(name)
end

---------- Header ----------
local Header = Instance.new("TextLabel")
Header.Size = ud2(1, -130, 0, 32)
Header.Position = ud2(0, 125, 0, 4)
Header.BackgroundTransparency = 1
Header.Text = "  Sniper Duels"
pcall(function() Header.FontFace = FONT_BOLD end)
Header.TextSize = 14
Header.TextColor3 = COLORS.text
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.ZIndex = 4
Header.Parent = MainFrame

---------- Close Button ----------
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = ud2(0, 28, 0, 28)
CloseBtn.Position = ud2(1, -32, 0, 5)
CloseBtn.BackgroundColor3 = rgb(60, 30, 30)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "X"
pcall(function() CloseBtn.FontFace = FONT_BOLD end)
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = COLORS.danger
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 5
CloseBtn.Parent = MainFrame
roundify(CloseBtn, 6)

local menuOpen = true
local activeDropFrame = nil

local function setMenuVisible(vis)
    menuOpen = vis
    MainFrame.Visible = vis
    tweenProp(blurEffect, {Size = vis and 12 or 0}, 0.3)
    if not vis and activeDropFrame then activeDropFrame.Visible = false; activeDropFrame = nil end
end

CloseBtn.MouseButton1Click:Connect(function() setMenuVisible(false) end)
CloseBtn.MouseEnter:Connect(function() tweenProp(CloseBtn, {BackgroundColor3 = rgb(80, 35, 35)}, 0.15) end)
CloseBtn.MouseLeave:Connect(function() tweenProp(CloseBtn, {BackgroundColor3 = rgb(60, 30, 30)}, 0.15) end)
tweenProp(blurEffect, {Size = 12}, 0.4)

local DiscLabel = Instance.new("TextLabel")
DiscLabel.Size = ud2(1, 0, 0, 14)
DiscLabel.Position = ud2(0, 0, 1, -18)
DiscLabel.BackgroundTransparency = 1
DiscLabel.Text = ".gg/Kc9Ecy7uyR"
pcall(function() DiscLabel.FontFace = FONT end)
DiscLabel.TextSize = 8
DiscLabel.TextColor3 = COLORS.dim
DiscLabel.ZIndex = 4
DiscLabel.Parent = Sidebar

---------- UI Components ----------
local function createLabel(parent, text, ord)
    local lbl = Instance.new("TextLabel")
    lbl.Size = ud2(1, 0, 0, 20); lbl.BackgroundTransparency = 1
    lbl.Text = "  " .. text; pcall(function() lbl.FontFace = FONT_BOLD end); lbl.TextSize = 12
    lbl.TextColor3 = COLORS.accent; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = ord or 0; lbl.Parent = parent
end

local function createToggle(parent, text, key, ord, callback)
    local holder = Instance.new("Frame")
    holder.Size = ud2(1, 0, 0, 30); holder.BackgroundColor3 = COLORS.card
    holder.BackgroundTransparency = 0.2; holder.BorderSizePixel = 0
    holder.LayoutOrder = ord or 0; holder.Parent = parent; roundify(holder, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = ud2(0.7, 0, 1, 0); lbl.Position = ud2(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = text; pcall(function() lbl.FontFace = FONT end)
    lbl.TextSize = 11; lbl.TextColor3 = COLORS.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = holder

    local togBtn = Instance.new("TextButton")
    togBtn.Size = ud2(0, 36, 0, 18); togBtn.Position = ud2(1, -46, 0.5, -9)
    togBtn.BackgroundColor3 = Settings[key] and COLORS.toggle_on or COLORS.toggle_off
    togBtn.BorderSizePixel = 0; togBtn.Text = ""; togBtn.AutoButtonColor = false
    togBtn.Parent = holder; roundify(togBtn, 9)

    local knob = Instance.new("Frame")
    knob.Size = ud2(0, 14, 0, 14)
    knob.Position = Settings[key] and ud2(1, -16, 0.5, -7) or ud2(0, 2, 0.5, -7)
    knob.BackgroundColor3 = rgb(255, 255, 255); knob.BorderSizePixel = 0
    knob.Parent = togBtn; roundify(knob, 7)

    togBtn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]; local on = Settings[key]
        tweenProp(togBtn, {BackgroundColor3 = on and COLORS.toggle_on or COLORS.toggle_off}, 0.2)
        tweenProp(knob, {Position = on and ud2(1, -16, 0.5, -7) or ud2(0, 2, 0.5, -7)}, 0.2)
        if callback then pcall(callback, on) end
    end)
end

local function createSlider(parent, text, key, min, max, step, ord, callback)
    local holder = Instance.new("Frame")
    holder.Size = ud2(1, 0, 0, 38); holder.BackgroundColor3 = COLORS.card
    holder.BackgroundTransparency = 0.2; holder.BorderSizePixel = 0
    holder.LayoutOrder = ord or 0; holder.Parent = parent; roundify(holder, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = ud2(0.6, 0, 0, 16); lbl.Position = ud2(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1; lbl.Text = text; pcall(function() lbl.FontFace = FONT end)
    lbl.TextSize = 11; lbl.TextColor3 = COLORS.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = holder

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = ud2(0.35, 0, 0, 16); valLbl.Position = ud2(0.62, 0, 0, 2)
    valLbl.BackgroundTransparency = 1; valLbl.Text = tostring(Settings[key])
    pcall(function() valLbl.FontFace = FONT_SEMI end); valLbl.TextSize = 10; valLbl.TextColor3 = COLORS.dim
    valLbl.TextXAlignment = Enum.TextXAlignment.Right; valLbl.Parent = holder

    local track = Instance.new("Frame")
    track.Size = ud2(0.9, 0, 0, 4); track.Position = ud2(0.05, 0, 1, -10)
    track.BackgroundColor3 = COLORS.slider_bg; track.BorderSizePixel = 0
    track.Parent = holder; roundify(track, 2)

    local fill = Instance.new("Frame")
    local pct = (Settings[key] - min) / (max - min)
    fill.Size = ud2(math.clamp(pct, 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = COLORS.toggle_on; fill.BorderSizePixel = 0
    fill.Parent = track; roundify(fill, 2)

    local hitbox = Instance.new("TextButton")
    hitbox.Size = ud2(1, 0, 1, 10); hitbox.Position = ud2(0, 0, 0, -5)
    hitbox.BackgroundTransparency = 1; hitbox.Text = ""; hitbox.Parent = track

    local dragging = false
    local function update(input)
        local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local raw = min + (max - min) * rel
        local val = math.floor(raw / step + 0.5) * step
        val = math.clamp(val, min, max)
        Settings[key] = val; valLbl.Text = tostring(val)
        fill.Size = ud2(math.clamp((val - min) / (max - min), 0, 1), 0, 1, 0)
        if callback then pcall(callback, val) end
    end
    hitbox.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    hitbox.MouseButton1Click:Connect(function()
        local mx = mouse.X
        local rel = math.clamp((mx - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local raw = min + (max - min) * rel
        local val = math.floor(raw / step + 0.5) * step; val = math.clamp(val, min, max)
        Settings[key] = val; valLbl.Text = tostring(val)
        fill.Size = ud2(math.clamp((val - min) / (max - min), 0, 1), 0, 1, 0)
        if callback then pcall(callback, val) end
    end)
end

local function createDropdown(parent, text, key, options, ord, callback)
    local holder = Instance.new("Frame")
    holder.Size = ud2(1, 0, 0, 32); holder.BackgroundColor3 = COLORS.card
    holder.BackgroundTransparency = 0.2; holder.BorderSizePixel = 0
    holder.LayoutOrder = ord or 0; holder.Parent = parent; roundify(holder, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = ud2(0.48, 0, 1, 0); lbl.Position = ud2(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = text; pcall(function() lbl.FontFace = FONT end)
    lbl.TextSize = 11; lbl.TextColor3 = COLORS.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = holder

    local selBtn = Instance.new("TextButton")
    selBtn.Size = ud2(0.48, 0, 0, 22); selBtn.Position = ud2(0.50, 0, 0.5, -11)
    selBtn.BackgroundColor3 = COLORS.slider_bg; selBtn.BorderSizePixel = 0
    selBtn.Text = " " .. tostring(Settings[key]) .. " v"
    pcall(function() selBtn.FontFace = FONT end); selBtn.TextSize = 10; selBtn.TextColor3 = COLORS.text
    selBtn.AutoButtonColor = false; selBtn.Parent = holder; roundify(selBtn, 4)

    local maxVisible = math.min(#options, 6)
    local dropFrame = Instance.new("Frame")
    dropFrame.Size = ud2(0, 140, 0, maxVisible * 24)
    dropFrame.BackgroundColor3 = COLORS.card; dropFrame.BorderSizePixel = 0
    dropFrame.Visible = false; dropFrame.ZIndex = 100; dropFrame.Parent = ScreenGui
    roundify(dropFrame, 4); addStroke(dropFrame, COLORS.divider, 1)

    -- Use ScrollingFrame for long lists
    local dropScroll = Instance.new("ScrollingFrame")
    dropScroll.Size = ud2(1, 0, 1, 0)
    dropScroll.BackgroundTransparency = 1; dropScroll.BorderSizePixel = 0
    dropScroll.ScrollBarThickness = 2; dropScroll.ScrollBarImageColor3 = COLORS.dim
    dropScroll.CanvasSize = ud2(0, 0, 0, #options * 24)
    dropScroll.ZIndex = 100; dropScroll.Parent = dropFrame

    local dLayout = Instance.new("UIListLayout")
    dLayout.SortOrder = Enum.SortOrder.LayoutOrder; dLayout.Parent = dropScroll

    for i, opt in ipairs(options) do
        local ob = Instance.new("TextButton")
        ob.Size = ud2(1, 0, 0, 24); ob.BackgroundColor3 = COLORS.card
        ob.BackgroundTransparency = 0; ob.BorderSizePixel = 0
        ob.Text = "  " .. opt; pcall(function() ob.FontFace = FONT end); ob.TextSize = 11
        ob.TextColor3 = COLORS.text; ob.TextXAlignment = Enum.TextXAlignment.Left
        ob.AutoButtonColor = false; ob.LayoutOrder = i; ob.ZIndex = 101
        ob.Parent = dropScroll
        ob.MouseEnter:Connect(function() ob.BackgroundColor3 = COLORS.cardHover end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3 = COLORS.card end)
        ob.MouseButton1Click:Connect(function()
            Settings[key] = opt; selBtn.Text = " " .. opt .. " v"
            dropFrame.Visible = false; activeDropFrame = nil
            if callback then pcall(callback, opt) end
        end)
    end

    selBtn.MouseButton1Click:Connect(function()
        if activeDropFrame and activeDropFrame ~= dropFrame then activeDropFrame.Visible = false end
        local isOpen = dropFrame.Visible
        if isOpen then dropFrame.Visible = false; activeDropFrame = nil
        else
            local absPos = selBtn.AbsolutePosition; local absSize = selBtn.AbsoluteSize
            dropFrame.Position = ud2(0, absPos.X, 0, absPos.Y + absSize.Y + 2)
            dropFrame.Size = ud2(0, absSize.X, 0, maxVisible * 24)
            dropFrame.Visible = true; activeDropFrame = dropFrame
        end
    end)
end

local function createKeybind(parent, text, key, ord, callback)
    local holder = Instance.new("Frame")
    holder.Size = ud2(1, 0, 0, 30); holder.BackgroundColor3 = COLORS.card
    holder.BackgroundTransparency = 0.2; holder.BorderSizePixel = 0
    holder.LayoutOrder = ord or 0; holder.Parent = parent; roundify(holder, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = ud2(0.55, 0, 1, 0); lbl.Position = ud2(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = text; pcall(function() lbl.FontFace = FONT end)
    lbl.TextSize = 11; lbl.TextColor3 = COLORS.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = holder

    local bindBtn = Instance.new("TextButton")
    bindBtn.Size = ud2(0.4, 0, 0, 20); bindBtn.Position = ud2(0.57, 0, 0.5, -10)
    bindBtn.BackgroundColor3 = COLORS.slider_bg; bindBtn.BorderSizePixel = 0
    bindBtn.Text = "[ " .. tostring(Settings[key]) .. " ]"
    pcall(function() bindBtn.FontFace = FONT_SEMI end); bindBtn.TextSize = 10; bindBtn.TextColor3 = COLORS.text
    bindBtn.AutoButtonColor = false; bindBtn.Parent = holder; roundify(bindBtn, 4)

    local listening = false; local conn = nil
    bindBtn.MouseButton1Click:Connect(function()
        if listening then return end; listening = true
        bindBtn.Text = "[ ... ]"; bindBtn.TextColor3 = rgb(255, 200, 80)
        conn = UserInputService.InputBegan:Connect(function(input, gpe)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                local name = input.KeyCode.Name; Settings[key] = name
                bindBtn.Text = "[ " .. name .. " ]"; bindBtn.TextColor3 = COLORS.text
                listening = false; if conn then conn:Disconnect(); conn = nil end
                if callback then pcall(callback, name) end
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                Settings[key] = "Mouse2"
                bindBtn.Text = "[ Mouse2 ]"; bindBtn.TextColor3 = COLORS.text
                listening = false; if conn then conn:Disconnect(); conn = nil end
                if callback then pcall(callback, "Mouse2") end
            end
        end)
    end)
end

local function createButton(parent, text, ord, callback)
    local btn = Instance.new("TextButton")
    btn.Size = ud2(1, 0, 0, 28); btn.BackgroundColor3 = COLORS.card
    btn.BorderSizePixel = 0; btn.Text = text; pcall(function() btn.FontFace = FONT_SEMI end)
    btn.TextSize = 11; btn.TextColor3 = COLORS.text; btn.AutoButtonColor = false
    btn.LayoutOrder = ord or 0; btn.Parent = parent; roundify(btn, 6)
    btn.MouseEnter:Connect(function() tweenProp(btn, {BackgroundColor3 = COLORS.cardHover}, 0.15) end)
    btn.MouseLeave:Connect(function() tweenProp(btn, {BackgroundColor3 = COLORS.card}, 0.15) end)
    btn.MouseButton1Click:Connect(function() if callback then pcall(callback) end end)
end

---------- Notifications ----------
local function notify(msg, dur)
    dur = dur or 3
    local n = Instance.new("Frame")
    n.Size = ud2(0, 220, 0, 36); n.Position = ud2(1, 0, 1, -50)
    n.BackgroundColor3 = COLORS.card; n.BackgroundTransparency = 0.1
    n.BorderSizePixel = 0; n.ZIndex = 50; n.Parent = ScreenGui
    roundify(n, 8); addStroke(n, COLORS.toggle_on, 1)
    local t = Instance.new("TextLabel")
    t.Size = ud2(1, -16, 1, 0); t.Position = ud2(0, 8, 0, 0)
    t.BackgroundTransparency = 1; t.Text = msg; pcall(function() t.FontFace = FONT end)
    t.TextSize = 11; t.TextColor3 = COLORS.text
    t.TextXAlignment = Enum.TextXAlignment.Left; t.TextTruncate = Enum.TextTruncate.AtEnd
    t.ZIndex = 51; t.Parent = n
    tweenProp(n, {Position = ud2(1, -230, 1, -50)}, 0.4)
    task.delay(dur, function()
        tweenProp(n, {Position = ud2(1, 0, 1, -50)}, 0.3)
        task.delay(0.35, function() pcall(function() n:Destroy() end) end)
    end)
end

---------- AIM PAGE ----------
local aimPage = pages["Aim"]

createLabel(aimPage, "AIMBOT", 1)
createToggle(aimPage, "Aim Assist", "AimEnabled", 2, function(on) notify(on and "Aim ON" or "Aim OFF") end)
createKeybind(aimPage, "Aim Key", "AimKey", 3)
createDropdown(aimPage, "Aim Mode", "AimMode", {"Hold", "Toggle"}, 4)
createDropdown(aimPage, "Aim Part", "AimPart", {"Head", "HumanoidRootPart", "UpperTorso", "Torso"}, 5)
createSlider(aimPage, "Smoothing", "AimSmoothing", 1, 20, 1, 6)
createSlider(aimPage, "FOV Radius", "AimFOV", 50, 600, 10, 7)
createSlider(aimPage, "Prediction", "Prediction", 0, 5, 0.1, 8)

createLabel(aimPage, "FOV CIRCLE", 10)
createToggle(aimPage, "Show FOV", "ShowFOV", 11)
createDropdown(aimPage, "FOV Color", "FOVColor", {"White", "Red", "Green", "Cyan", "Yellow", "Pink"}, 12)
createToggle(aimPage, "Silent Aim", "SilentAim", 13, function(on) notify(on and "Silent Aim ON" or "Silent Aim OFF") end)
createToggle(aimPage, "Team Check", "TeamCheck", 14)

---------- ESP PAGE ----------
local espPage = pages["ESP"]

createLabel(espPage, "BOXES & NAMES", 1)
createToggle(espPage, "Box ESP", "BoxESP", 2, function(on) notify(on and "Box ESP ON" or "Box ESP OFF") end)
createToggle(espPage, "Box Fill", "BoxFill", 3)
createSlider(espPage, "Fill Opacity", "BoxFillAlpha", 0.1, 1, 0.05, 4)
createToggle(espPage, "Name ESP", "NameESP", 5)
createToggle(espPage, "Health Bar", "HealthESP", 6)
createToggle(espPage, "Distance", "DistESP", 7)

createLabel(espPage, "TRACERS & SKELETON", 9)
createToggle(espPage, "Tracers", "TracerESP", 10)
createDropdown(espPage, "Tracer Origin", "TracerOrigin", {"Bottom", "Center", "Top", "Mouse"}, 11)
createToggle(espPage, "Skeleton", "SkeletonESP", 12)
createToggle(espPage, "Bullet Tracers", "BulletTracers", 13, function(on) notify(on and "Bullet Tracers ON" or "Bullet Tracers OFF") end)

createLabel(espPage, "APPEARANCE", 15)
createDropdown(espPage, "ESP Color", "ESPColor", {"White", "Red", "Green", "Cyan", "Yellow", "Pink", "Purple"}, 16)
createToggle(espPage, "FOV Circle Fill", "FOVFill", 17)
createSlider(espPage, "FOV Fill Opacity", "FOVFillAlpha", 0.05, 0.5, 0.05, 18)

createLabel(espPage, "CHAMS", 20)
createToggle(espPage, "Chams (Highlight)", "Chams", 21, function(on) notify(on and "Chams ON" or "Chams OFF") end)
createDropdown(espPage, "Chams Color", "ChamsColor", {"Red", "Green", "Cyan", "Purple", "Yellow", "Pink", "White"}, 22)
createToggle(espPage, "Team Colors", "TeamColor", 23)

---------- VISUALS PAGE ----------
local visualsPage = pages["Visuals"]

createLabel(visualsPage, "SKYBOX", 1)
createDropdown(visualsPage, "Skybox", "Skybox", skyboxNames, 2, function(name)
    local sky = Lighting:FindFirstChildOfClass("Sky")

    if name == "Default" then
        if sky then sky:Destroy() end
        notify("Skybox reset")
        return
    end

    local data = Skyboxes[name]
    if not data then return end

    if not sky then
        sky = Instance.new("Sky"); sky.Parent = Lighting
    end

    sky.SkyboxUp = data.SkyboxUp or ""
    sky.SkyboxDn = data.SkyboxDn or ""
    sky.SkyboxFt = data.SkyboxFt or ""
    sky.SkyboxBk = data.SkyboxBk or ""
    sky.SkyboxLf = data.SkyboxLf or ""
    sky.SkyboxRt = data.SkyboxRt or ""
    sky.StarCount = data.StarCount or 3000
    sky.SunAngularSize = data.SunAngularSize or 21
    sky.MoonAngularSize = data.MoonAngularSize or 11
    if data.SunTextureId then sky.SunTextureId = data.SunTextureId end
    if data.MoonTextureId then sky.MoonTextureId = data.MoonTextureId end

    notify("Skybox: " .. name)
end)

createLabel(visualsPage, "ENVIRONMENT", 4)
createToggle(visualsPage, "Fullbright", "Fullbright", 5, function(on)
    if on then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = rgb(128, 128, 128)
        Lighting.Ambient = rgb(178, 178, 178)
    else
        Lighting.Brightness = 1
        Lighting.GlobalShadows = true
        Lighting.OutdoorAmbient = rgb(128, 128, 128)
        Lighting.Ambient = rgb(0, 0, 0)
    end
    notify(on and "Fullbright ON" or "Fullbright OFF")
end)

createToggle(visualsPage, "No Fog", "NoFog", 6, function(on)
    if on then
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
    else
        Lighting.FogEnd = 10000
        Lighting.FogStart = 0
    end
    notify(on and "Fog removed" or "Fog restored")
end)

---------- CONFIG PAGE ----------
local configPage = pages["Config"]

createLabel(configPage, "MENU", 1)
createToggle(configPage, "Show Keybind List", "ShowKeybinds", 2)

createButton(configPage, "Reset All Settings", 3, function()
    Settings.AimEnabled = false; Settings.BoxESP = false; Settings.NameESP = false
    Settings.HealthESP = false; Settings.DistESP = false; Settings.TracerESP = false
    Settings.SkeletonESP = false; Settings.Chams = false; Settings.SilentAim = false
    Settings.Fullbright = false; Settings.NoFog = false; Settings.BoxFill = false
    Settings.FOVFill = false; Settings.BulletTracers = false; Settings.ESPColor = "White"
    notify("All settings reset")
end)

createLabel(configPage, "CONFIGS", 4)

-- Config save/load using writefile/readfile
local CONFIG_FOLDER = "KittyWare"
local CONFIG_FILE = CONFIG_FOLDER .. "/SniperDuels.json"

local HttpService = game:GetService("HttpService")

local function saveConfig(name)
    local fileName = CONFIG_FOLDER .. "/" .. (name or "SniperDuels") .. ".json"
    local ok, err = pcall(function()
        local data = HttpService:JSONEncode(Settings)
        if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        writefile(fileName, data)
    end)
    if ok then notify("Config saved: " .. (name or "SniperDuels")) else notify("Save failed: " .. tostring(err)) end
end

local function loadConfig(name)
    local fileName = CONFIG_FOLDER .. "/" .. (name or "SniperDuels") .. ".json"
    local ok, err = pcall(function()
        if isfile(fileName) then
            local data = readfile(fileName)
            local decoded = HttpService:JSONDecode(data)
            for k, v in pairs(decoded) do
                if Settings[k] ~= nil then Settings[k] = v end
            end
        else
            notify("No config found")
            return
        end
    end)
    if ok then notify("Config loaded: " .. (name or "SniperDuels")) else notify("Load failed: " .. tostring(err)) end
end

createButton(configPage, "Save Config", 5, function() saveConfig() end)
createButton(configPage, "Load Config", 6, function() loadConfig() end)

createButton(configPage, "Save as Default (auto-load)", 7, function()
    local ok, err = pcall(function()
        local data = HttpService:JSONEncode(Settings)
        if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        writefile(CONFIG_FOLDER .. "/autoload.json", data)
    end)
    if ok then notify("Auto-load config saved") else notify("Save failed: " .. tostring(err)) end
end)

createButton(configPage, "Delete Config", 8, function()
    pcall(function()
        if isfile(CONFIG_FILE) then delfile(CONFIG_FILE) end
        if isfile(CONFIG_FOLDER .. "/autoload.json") then delfile(CONFIG_FOLDER .. "/autoload.json") end
        notify("Config files deleted")
    end)
end)

createLabel(configPage, "INFO", 10)
local infoLbl = Instance.new("TextLabel")
infoLbl.Size = ud2(1, 0, 0, 60); infoLbl.BackgroundColor3 = COLORS.card
infoLbl.BackgroundTransparency = 0.3; infoLbl.BorderSizePixel = 0
infoLbl.Text = "  KittyWare | Sniper Duels\n  Aim + ESP + Visuals v5\n  discord.gg/Kc9Ecy7uyR"
pcall(function() infoLbl.FontFace = FONT end); infoLbl.TextSize = 10; infoLbl.TextColor3 = COLORS.dim
infoLbl.TextXAlignment = Enum.TextXAlignment.Left; infoLbl.TextYAlignment = Enum.TextYAlignment.Center
infoLbl.LayoutOrder = 11; infoLbl.Parent = configPage; roundify(infoLbl, 6)

switchPage("Aim")

---------- FOV Circle ----------
local fovCircle = nil
local fovCircleFill = nil
if hasDrawing then
    pcall(function()
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1
        fovCircle.Filled = false
        fovCircle.Transparency = 0.6
        fovCircle.Visible = false

        fovCircleFill = Drawing.new("Circle")
        fovCircleFill.Thickness = 0
        fovCircleFill.Filled = true
        fovCircleFill.Visible = false
    end)
end

---------- ESP Drawing Storage ----------
local espCache = {}

local colorMap = {
    White = rgb(255,255,255), Red = rgb(255,60,60), Green = rgb(80,255,120),
    Cyan = rgb(60,220,255), Yellow = rgb(255,220,60), Pink = rgb(255,120,200),
    Purple = rgb(180,100,255),
}

local function getFovColor()
    return colorMap[Settings.FOVColor] or rgb(255,255,255)
end

local function getChamsColor()
    return colorMap[Settings.ChamsColor] or rgb(255,60,60)
end

local function getESPColor()
    return colorMap[Settings.ESPColor] or rgb(255,255,255)
end

local bonePairs = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}

-- R6 fallback
local bonePairsR6 = {
    {"Head", "Torso"},
    {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function makeESP(p)
    if not hasDrawing then return end
    local d = {}
    local ok, err = pcall(function()
        d.box = Drawing.new("Square"); d.box.Thickness = 1; d.box.Filled = false; d.box.Visible = false
        d.boxOutline = Drawing.new("Square"); d.boxOutline.Thickness = 3; d.boxOutline.Filled = false; d.boxOutline.Color = rgb(0,0,0); d.boxOutline.Visible = false
        d.boxFill = Drawing.new("Square"); d.boxFill.Filled = true; d.boxFill.Visible = false
        d.name = Drawing.new("Text"); d.name.Size = 13; d.name.Center = true; d.name.Outline = true; d.name.Visible = false; d.name.Font = 2
        d.dist = Drawing.new("Text"); d.dist.Size = 11; d.dist.Center = true; d.dist.Outline = true; d.dist.Visible = false; d.dist.Font = 2
        d.healthBg = Drawing.new("Square"); d.healthBg.Filled = true; d.healthBg.Visible = false
        d.healthBar = Drawing.new("Square"); d.healthBar.Filled = true; d.healthBar.Visible = false
        d.tracer = Drawing.new("Line"); d.tracer.Thickness = 1; d.tracer.Visible = false

        d.skeleton = {}
        for i = 1, 14 do
            local line = Drawing.new("Line"); line.Thickness = 1; line.Visible = false
            d.skeleton[i] = line
        end
    end)
    if not ok then return end
    espCache[p] = d
end

local function removeESP(p)
    local d = espCache[p]
    if not d then return end
    pcall(function() d.box:Remove() end)
    pcall(function() d.boxOutline:Remove() end)
    pcall(function() d.boxFill:Remove() end)
    pcall(function() d.name:Remove() end)
    pcall(function() d.dist:Remove() end)
    pcall(function() d.healthBg:Remove() end)
    pcall(function() d.healthBar:Remove() end)
    pcall(function() d.tracer:Remove() end)
    for _, line in ipairs(d.skeleton) do pcall(function() line:Remove() end) end
    espCache[p] = nil
end

local function hideESP(d)
    d.box.Visible = false; d.boxOutline.Visible = false; d.boxFill.Visible = false
    d.name.Visible = false; d.dist.Visible = false
    d.healthBg.Visible = false; d.healthBar.Visible = false
    d.tracer.Visible = false
    for _, line in ipairs(d.skeleton) do line.Visible = false end
end

local function isTeammate(p)
    if not Settings.TeamCheck then return false end
    if p.Team and player.Team and p.Team == player.Team then return true end
    return false
end

local function updateESP(p, d)
    local cam = getCamera()
    if not cam then hideESP(d); return end

    local char = p.Character
    if not char then hideESP(d); return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not head or not hum or hum.Health <= 0 then hideESP(d); return end
    if isTeammate(p) then hideESP(d); return end

    local myRoot = getRoot()
    if not myRoot then hideESP(d); return end

    -- WorldToViewportPoint returns Vector3(screenX, screenY, depth), bool(onScreen)
    local rootScreenPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
    if not onScreen or rootScreenPos.Z <= 0 then hideESP(d); return end

    -- Get top and bottom screen positions for bounding box
    local topWorld = head.Position + Vector3.new(0, 1.5, 0)
    local botWorld = hrp.Position - Vector3.new(0, 3, 0)
    local topVec3 = cam:WorldToViewportPoint(topWorld)
    local botVec3 = cam:WorldToViewportPoint(botWorld)

    -- Both must be in front of camera
    if topVec3.Z <= 0 or botVec3.Z <= 0 then hideESP(d); return end

    local topY = topVec3.Y
    local botY = botVec3.Y
    local h = math.abs(botY - topY)
    local w = h * 0.6
    local cx = rootScreenPos.X

    -- Min size check
    if h < 4 then hideESP(d); return end

    local espColor = getESPColor()
    if Settings.TeamColor and p.Team then
        espColor = p.TeamColor.Color
    end

    -- Box ESP
    if Settings.BoxESP then
        d.boxOutline.Size = Vector2.new(w + 2, h + 2)
        d.boxOutline.Position = Vector2.new(cx - w/2 - 1, topY - 1)
        d.boxOutline.Visible = true
        d.box.Size = Vector2.new(w, h)
        d.box.Position = Vector2.new(cx - w/2, topY)
        d.box.Color = espColor; d.box.Visible = true
        -- Box Fill
        if Settings.BoxFill then
            d.boxFill.Size = Vector2.new(w, h)
            d.boxFill.Position = Vector2.new(cx - w/2, topY)
            d.boxFill.Color = espColor
            d.boxFill.Transparency = 1 - Settings.BoxFillAlpha
            d.boxFill.Visible = true
        else d.boxFill.Visible = false end
    else d.box.Visible = false; d.boxOutline.Visible = false; d.boxFill.Visible = false end

    -- Name ESP
    if Settings.NameESP then
        d.name.Position = Vector2.new(cx, topY - 16)
        d.name.Text = p.DisplayName; d.name.Color = espColor; d.name.Visible = true
    else d.name.Visible = false end

    -- Distance ESP
    if Settings.DistESP then
        local dist = math.floor((myRoot.Position - hrp.Position).Magnitude)
        d.dist.Position = Vector2.new(cx, botY + 2)
        d.dist.Text = dist .. "m"; d.dist.Color = COLORS.dim; d.dist.Visible = true
    else d.dist.Visible = false end

    -- Health Bar
    if Settings.HealthESP then
        local hpPct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        local barH = h; local barX = cx - w/2 - 6
        d.healthBg.Size = Vector2.new(3, barH); d.healthBg.Position = Vector2.new(barX, topY)
        d.healthBg.Color = rgb(30, 30, 30); d.healthBg.Visible = true
        d.healthBar.Size = Vector2.new(3, barH * hpPct)
        d.healthBar.Position = Vector2.new(barX, topY + barH * (1 - hpPct))
        d.healthBar.Color = Color3.fromHSV(hpPct * 0.3, 1, 1); d.healthBar.Visible = true
    else d.healthBg.Visible = false; d.healthBar.Visible = false end

    -- Tracers
    if Settings.TracerESP then
        local vp = cam.ViewportSize
        local origin = Settings.TracerOrigin
        local fromX, fromY
        if origin == "Bottom" then fromX, fromY = vp.X / 2, vp.Y
        elseif origin == "Center" then fromX, fromY = vp.X / 2, vp.Y / 2
        elseif origin == "Top" then fromX, fromY = vp.X / 2, 0
        elseif origin == "Mouse" then fromX, fromY = mouse.X, mouse.Y
        else fromX, fromY = vp.X / 2, vp.Y end
        d.tracer.From = Vector2.new(fromX, fromY)
        d.tracer.To = Vector2.new(cx, botY)
        d.tracer.Color = espColor; d.tracer.Visible = true
    else d.tracer.Visible = false end

    -- Skeleton ESP
    if Settings.SkeletonESP then
        local isR15 = char:FindFirstChild("UpperTorso") ~= nil
        local bpairs = isR15 and bonePairs or bonePairsR6
        for i, pair in ipairs(bpairs) do
            local line = d.skeleton[i]
            if line then
                local p1 = char:FindFirstChild(pair[1])
                local p2 = char:FindFirstChild(pair[2])
                if p1 and p2 then
                    local s1 = cam:WorldToViewportPoint(p1.Position)
                    local s2 = cam:WorldToViewportPoint(p2.Position)
                    if s1.Z > 0 and s2.Z > 0 then
                        line.From = Vector2.new(s1.X, s1.Y)
                        line.To = Vector2.new(s2.X, s2.Y)
                        line.Color = espColor; line.Visible = true
                    else line.Visible = false end
                else line.Visible = false end
            end
        end
        for i = #bpairs + 1, #d.skeleton do
            d.skeleton[i].Visible = false
        end
    else
        for _, line in ipairs(d.skeleton) do line.Visible = false end
    end
end

-- Init ESP for existing players
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then makeESP(p) end
end
Players.PlayerAdded:Connect(function(p) if p ~= player then makeESP(p) end end)
Players.PlayerRemoving:Connect(function(p) removeESP(p) end)

---------- BillboardGui ESP Fallback (when Drawing API unavailable) ----------
local bbgCache = {}

local function makeBBGEsp(p)
    if hasDrawing then return end -- Drawing ESP handles it
    -- We'll create BillboardGui on their character when it loads
    local function setupChar(char)
        if not char then return end
        local head = char:WaitForChild("Head", 5)
        if not head then return end

        -- Remove old
        local old = head:FindFirstChild("KW_ESP_BBG")
        if old then old:Destroy() end

        local bbg = Instance.new("BillboardGui")
        bbg.Name = "KW_ESP_BBG"
        bbg.Adornee = head
        bbg.Size = UDim2.new(0, 200, 0, 50)
        bbg.StudsOffset = Vector3.new(0, 3, 0)
        bbg.AlwaysOnTop = true
        bbg.Parent = head

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Name = "NameLbl"
        nameLbl.Size = UDim2.new(1, 0, 0, 20)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = p.DisplayName
        nameLbl.TextColor3 = rgb(255, 60, 60)
        nameLbl.TextStrokeTransparency = 0
        nameLbl.TextStrokeColor3 = rgb(0, 0, 0)
        nameLbl.TextSize = 14
        pcall(function() nameLbl.Font = Enum.Font.GothamBold end)
        nameLbl.Parent = bbg

        local distLbl = Instance.new("TextLabel")
        distLbl.Name = "DistLbl"
        distLbl.Size = UDim2.new(1, 0, 0, 16)
        distLbl.Position = UDim2.new(0, 0, 0, 20)
        distLbl.BackgroundTransparency = 1
        distLbl.TextColor3 = rgb(200, 200, 200)
        distLbl.TextStrokeTransparency = 0
        distLbl.TextStrokeColor3 = rgb(0, 0, 0)
        distLbl.TextSize = 12
        pcall(function() distLbl.Font = Enum.Font.Gotham end)
        distLbl.Parent = bbg

        local healthBar = Instance.new("Frame")
        healthBar.Name = "HealthBar"
        healthBar.Size = UDim2.new(0.6, 0, 0, 4)
        healthBar.Position = UDim2.new(0.2, 0, 0, 38)
        healthBar.BackgroundColor3 = rgb(40, 40, 40)
        healthBar.BorderSizePixel = 0
        healthBar.Parent = bbg

        local healthFill = Instance.new("Frame")
        healthFill.Name = "HealthFill"
        healthFill.Size = UDim2.new(1, 0, 1, 0)
        healthFill.BackgroundColor3 = rgb(0, 255, 0)
        healthFill.BorderSizePixel = 0
        healthFill.Parent = healthBar

        bbgCache[p] = bbg
    end

    if p.Character then
        task.spawn(function() pcall(setupChar, p.Character) end)
    end
    p.CharacterAdded:Connect(function(char)
        task.spawn(function() pcall(setupChar, char) end)
    end)
end

local function updateBBGEsp()
    if hasDrawing then return end
    local myRoot = getRoot()
    for p, bbg in pairs(bbgCache) do
        pcall(function()
            if not p or not p.Parent then
                bbg:Destroy()
                bbgCache[p] = nil
                return
            end
            if isTeammate(p) then bbg.Enabled = false; return end

            local anyESP = Settings.NameESP or Settings.DistESP or Settings.HealthESP or Settings.BoxESP
            if not anyESP then bbg.Enabled = false; return end

            bbg.Enabled = true
            local nameLbl = bbg:FindFirstChild("NameLbl")
            local distLbl = bbg:FindFirstChild("DistLbl")
            local healthBar = bbg:FindFirstChild("HealthBar")

            if nameLbl then nameLbl.Visible = Settings.NameESP end

            if distLbl and myRoot then
                distLbl.Visible = Settings.DistESP
                if Settings.DistESP then
                    local char = p.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        distLbl.Text = math.floor((myRoot.Position - hrp.Position).Magnitude) .. "m"
                    end
                end
            end

            if healthBar then
                healthBar.Visible = Settings.HealthESP
                if Settings.HealthESP then
                    local char = p.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        local fill = healthBar:FindFirstChild("HealthFill")
                        if fill then
                            fill.Size = UDim2.new(pct, 0, 1, 0)
                            fill.BackgroundColor3 = Color3.fromHSV(pct * 0.3, 1, 1)
                        end
                    end
                end
            end
        end)
    end
end

-- Init BillboardGui ESP for all existing players
if not hasDrawing then
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then task.spawn(function() pcall(makeBBGEsp, p) end) end
    end
    Players.PlayerAdded:Connect(function(p) if p ~= player then task.spawn(function() pcall(makeBBGEsp, p) end) end end)
    Players.PlayerRemoving:Connect(function(p) if bbgCache[p] then pcall(function() bbgCache[p]:Destroy() end); bbgCache[p] = nil end end)
end

---------- Chams System ----------
local function updateChams(p)
    local char = p.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        local existing = char:FindFirstChild("KW_Chams")
        if existing then existing:Destroy() end
        return
    end
    if isTeammate(p) then
        local existing = char:FindFirstChild("KW_Chams")
        if existing then existing:Destroy() end
        return
    end

    if Settings.Chams then
        local hl = char:FindFirstChild("KW_Chams")
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = "KW_Chams"
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = char
        end
        local col = getChamsColor()
        if Settings.TeamColor and p.Team then
            col = p.TeamColor.Color
        end
        hl.FillColor = col
        hl.FillTransparency = 0.5
        hl.OutlineColor = rgb(255, 255, 255)
        hl.OutlineTransparency = 0
    else
        local existing = char:FindFirstChild("KW_Chams")
        if existing then existing:Destroy() end
    end
end

---------- AIM SYSTEM ----------
local aimActive = false
local aimToggled = false

local function isAimKeyInput(input)
    local key = Settings.AimKey
    if key == "Mouse2" then return input.UserInputType == Enum.UserInputType.MouseButton2 end
    local ok, kc = pcall(function() return Enum.KeyCode[key] end)
    if ok and kc then return input.KeyCode == kc end
    return false
end

local function getAimTarget()
    local cam = getCamera()
    if not cam then return nil end
    local closest, bestDist = nil, Settings.AimFOV
    local vp = cam.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and not isTeammate(p) then
            local part = p.Character:FindFirstChild(Settings.AimPart)
            if not part then part = p.Character:FindFirstChild("Head") end
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if part and hum and hum.Health > 0 then
                local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                if onScreen and screenPos.Z > 0 then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(cx, cy)).Magnitude
                    if dist < bestDist then
                        bestDist = dist; closest = part
                    end
                end
            end
        end
    end
    return closest
end

---------- INPUT HANDLER ----------
local function matchKey(input, keyName)
    if keyName == "Mouse2" then return input.UserInputType == Enum.UserInputType.MouseButton2 end
    local ok, kc = pcall(function() return Enum.KeyCode[keyName] end)
    if ok and kc then return input.KeyCode == kc end
    return false
end

UserInputService.InputBegan:Connect(function(input, gpe)
    if input.KeyCode == Enum.KeyCode.RightShift then
        setMenuVisible(not menuOpen); return
    end
    if gpe then return end

    if Settings.AimEnabled and isAimKeyInput(input) then
        if Settings.AimMode == "Hold" then
            aimActive = true
            local t = getAimTarget()
            if t then notify("Aim locked: " .. tostring(t.Parent and t.Parent.Name or "?"), 1) end
        else
            aimToggled = not aimToggled
            aimActive = aimToggled
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gpe)
    if Settings.AimEnabled and Settings.AimMode == "Hold" and isAimKeyInput(input) then
        aimActive = false
    end
end)

---------- MAIN LOOP (ESP + FOV) ----------
RunService.RenderStepped:Connect(function()
    local cam = getCamera()
    if not cam then return end

    -- FOV Circle
    if fovCircle then
        if Settings.ShowFOV and Settings.AimEnabled then
            local vp = cam.ViewportSize
            local center = Vector2.new(vp.X / 2, vp.Y / 2)
            fovCircle.Position = center
            fovCircle.Radius = Settings.AimFOV
            fovCircle.Color = getFovColor()
            fovCircle.Visible = true
            -- FOV Fill
            if fovCircleFill then
                if Settings.FOVFill then
                    fovCircleFill.Position = center
                    fovCircleFill.Radius = Settings.AimFOV
                    fovCircleFill.Color = getFovColor()
                    fovCircleFill.Transparency = 1 - Settings.FOVFillAlpha
                    fovCircleFill.Visible = true
                else
                    fovCircleFill.Visible = false
                end
            end
        else
            fovCircle.Visible = false
            if fovCircleFill then fovCircleFill.Visible = false end
        end
    end

    -- ESP Updates
    if hasDrawing then
        for p, d in pairs(espCache) do
            pcall(updateESP, p, d)
        end
    end

    -- BillboardGui ESP fallback update
    if not hasDrawing then
        pcall(updateBBGEsp)
    end

    -- Chams Updates (uses Highlight instances, not Drawing — always works)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then pcall(updateChams, p) end
    end
end)

---------- AIMBOT ----------
-- Check if mousemoverel is available (more compatible than CFrame on many executors)
local hasMouseMoveRel = false
pcall(function()
    if mousemoverel and type(mousemoverel) == "function" then
        hasMouseMoveRel = true
    end
end)

-- Method 1: BindToRenderStep CFrame aim (standard method)
local aimBound = false
pcall(function()
    RunService:BindToRenderStep("KW_Aimbot", Enum.RenderPriority.Camera.Value + 1, function()
        if not Settings.AimEnabled or not aimActive then return end

        local cam = getCamera()
        if not cam then return end

        local target = getAimTarget()
        if not target then return end

        local targetPos = target.Position

        -- Velocity prediction
        if Settings.Prediction > 0 then
            local hrp = target.Parent and target.Parent:FindFirstChild("HumanoidRootPart")
            if hrp then
                pcall(function()
                    targetPos = targetPos + hrp.AssemblyLinearVelocity * (Settings.Prediction / 10)
                end)
            end
        end

        -- Try CFrame method first
        local cfOk = pcall(function()
            local aimCF = CFrame.lookAt(cam.CFrame.Position, targetPos)
            local smooth = Settings.AimSmoothing
            if smooth <= 1 then
                cam.CFrame = aimCF
            else
                cam.CFrame = cam.CFrame:Lerp(aimCF, 1 / smooth)
            end
        end)

        -- Fallback: mousemoverel if CFrame didn't work
        if not cfOk and hasMouseMoveRel then
            pcall(function()
                local screenPos = cam:WorldToViewportPoint(targetPos)
                if screenPos.Z > 0 then
                    local vp = cam.ViewportSize
                    local dx = screenPos.X - vp.X / 2
                    local dy = screenPos.Y - vp.Y / 2
                    local smooth = math.max(Settings.AimSmoothing, 1)
                    mousemoverel(dx / smooth, dy / smooth)
                end
            end)
        end
    end)
    aimBound = true
end)

-- Fallback: if BindToRenderStep failed, use RenderStepped
if not aimBound then
    RunService.RenderStepped:Connect(function()
        if not Settings.AimEnabled or not aimActive then return end
        local cam = getCamera()
        if not cam then return end
        local target = getAimTarget()
        if not target then return end
        local targetPos = target.Position

        if hasMouseMoveRel then
            pcall(function()
                local screenPos = cam:WorldToViewportPoint(targetPos)
                if screenPos.Z > 0 then
                    local vp = cam.ViewportSize
                    local dx = screenPos.X - vp.X / 2
                    local dy = screenPos.Y - vp.Y / 2
                    local smooth = math.max(Settings.AimSmoothing, 1)
                    mousemoverel(dx / smooth, dy / smooth)
                end
            end)
        else
            pcall(function()
                local aimCF = CFrame.lookAt(cam.CFrame.Position, targetPos)
                local smooth = Settings.AimSmoothing
                if smooth <= 1 then
                    cam.CFrame = aimCF
                else
                    cam.CFrame = cam.CFrame:Lerp(aimCF, 1 / smooth)
                end
            end)
        end
    end)
end

---------- Bullet Tracers ----------
local bulletLines = {}

local function addBulletTracer(from, to)
    if not hasDrawing or not Settings.BulletTracers then return end
    local cam = getCamera()
    if not cam then return end

    local line = Drawing.new("Line")
    line.Color = getESPColor()
    line.Thickness = 1
    line.Visible = true

    local s1 = cam:WorldToViewportPoint(from)
    local s2 = cam:WorldToViewportPoint(to)
    if s1.Z > 0 and s2.Z > 0 then
        line.From = Vector2.new(s1.X, s1.Y)
        line.To = Vector2.new(s2.X, s2.Y)
    else
        line.Visible = false
    end

    table.insert(bulletLines, {line = line, birth = tick(), from = from, to = to})
end

-- Hook into new projectiles (bullets, etc.)
pcall(function()
    Workspace.DescendantAdded:Connect(function(obj)
        if not Settings.BulletTracers then return end
        task.spawn(function()
            pcall(function()
                -- Look for bullet-like projectiles
                if obj:IsA("BasePart") and (obj.Name == "Bullet" or obj.Name == "bullet" or obj.Name == "Shell" or obj.Name == "Projectile" or obj.Name == "Ray") then
                    local startPos = obj.Position
                    task.wait(0.05)
                    if obj and obj.Parent then
                        addBulletTracer(startPos, obj.Position)
                    end
                end
            end)
        end)
    end)
end)

-- Clean up old bullet tracer lines and update positions each frame
RunService.Heartbeat:Connect(function()
    local cam = getCamera()
    local now = tick()
    local i = 1
    while i <= #bulletLines do
        local bt = bulletLines[i]
        local age = now - bt.birth
        if age > 0.5 then
            pcall(function() bt.line:Remove() end)
            table.remove(bulletLines, i)
        else
            -- Fade out
            pcall(function()
                bt.line.Transparency = 1 - (age / 0.5)
                if cam then
                    local s1 = cam:WorldToViewportPoint(bt.from)
                    local s2 = cam:WorldToViewportPoint(bt.to)
                    if s1.Z > 0 and s2.Z > 0 then
                        bt.line.From = Vector2.new(s1.X, s1.Y)
                        bt.line.To = Vector2.new(s2.X, s2.Y)
                        bt.line.Visible = true
                    else
                        bt.line.Visible = false
                    end
                end
            end)
            i = i + 1
        end
    end
end)

---------- Watermark ----------
local WM = Instance.new("TextLabel")
WM.Size = ud2(0, 180, 0, 18); WM.Position = ud2(0, 6, 0, 4)
WM.BackgroundTransparency = 1; WM.Text = "KittyWare | Sniper Duels"
pcall(function() WM.FontFace = FONT_BOLD end); WM.TextSize = 12; WM.TextColor3 = rgb(255,255,255)
WM.TextTransparency = 0.3; WM.TextXAlignment = Enum.TextXAlignment.Left
WM.ZIndex = 10; WM.Parent = ScreenGui

---------- Keybind List HUD ----------
local keybindFrame = Instance.new("Frame")
keybindFrame.Size = ud2(0, 170, 0, 0); keybindFrame.Position = ud2(1, -176, 0, 60)
keybindFrame.BackgroundColor3 = rgb(10, 10, 14); keybindFrame.BackgroundTransparency = 0.4
keybindFrame.BorderSizePixel = 0; keybindFrame.ZIndex = 8
keybindFrame.AutomaticSize = Enum.AutomaticSize.Y; keybindFrame.Parent = ScreenGui
roundify(keybindFrame, 6)

local kbTitle = Instance.new("TextLabel")
kbTitle.Size = ud2(1, 0, 0, 20); kbTitle.BackgroundTransparency = 1
kbTitle.Text = "  KEYBINDS"; pcall(function() kbTitle.FontFace = FONT_BOLD end); kbTitle.TextSize = 10
kbTitle.TextColor3 = COLORS.accent; kbTitle.TextXAlignment = Enum.TextXAlignment.Left
kbTitle.LayoutOrder = 0; kbTitle.ZIndex = 9; kbTitle.Parent = keybindFrame

local kbLayout = Instance.new("UIListLayout")
kbLayout.SortOrder = Enum.SortOrder.LayoutOrder; kbLayout.Padding = UDim.new(0, 1); kbLayout.Parent = keybindFrame

local kbPad = Instance.new("UIPadding")
kbPad.PaddingTop = UDim.new(0, 4); kbPad.PaddingBottom = UDim.new(0, 4)
kbPad.PaddingLeft = UDim.new(0, 4); kbPad.PaddingRight = UDim.new(0, 4)
kbPad.Parent = keybindFrame

local keybindEntries = {
    {name = "Menu",     toggle = nil,          key = "RightShift", static = true},
    {name = "Aim",      toggle = "AimEnabled", key = "AimKey"},
}

local kbLabels = {}
for i, entry in ipairs(keybindEntries) do
    local row = Instance.new("Frame")
    row.Size = ud2(1, 0, 0, 16); row.BackgroundTransparency = 1
    row.LayoutOrder = i; row.ZIndex = 9; row.Parent = keybindFrame

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = ud2(0.6, 0, 1, 0); nameLbl.BackgroundTransparency = 1
    nameLbl.Text = entry.name; pcall(function() nameLbl.FontFace = FONT end); nameLbl.TextSize = 10
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left; nameLbl.ZIndex = 9; nameLbl.Parent = row

    local keyLbl = Instance.new("TextLabel")
    keyLbl.Size = ud2(0.4, 0, 1, 0); keyLbl.Position = ud2(0.6, 0, 0, 0)
    keyLbl.BackgroundTransparency = 1; pcall(function() keyLbl.FontFace = FONT_SEMI end); keyLbl.TextSize = 10
    keyLbl.TextXAlignment = Enum.TextXAlignment.Right; keyLbl.ZIndex = 9; keyLbl.Parent = row

    local function updateRow()
        local keyText = entry.static and entry.key or tostring(Settings[entry.key])
        keyLbl.Text = "[" .. keyText .. "]"
        if entry.toggle == nil then
            nameLbl.TextColor3 = COLORS.text; keyLbl.TextColor3 = COLORS.dim; row.Visible = true
        elseif Settings[entry.toggle] then
            nameLbl.TextColor3 = COLORS.toggle_on; keyLbl.TextColor3 = COLORS.toggle_on; row.Visible = true
        else row.Visible = false end
    end

    kbLabels[i] = {update = updateRow}; updateRow()
end

RunService.Heartbeat:Connect(function()
    if not Settings.ShowKeybinds then keybindFrame.Visible = false; return end
    keybindFrame.Visible = true
    for _, kbl in ipairs(kbLabels) do kbl.update() end
end)

---------- Init ----------
-- Auto-load config if exists
pcall(function()
    if isfile and isfile(CONFIG_FOLDER .. "/autoload.json") then
        local data = readfile(CONFIG_FOLDER .. "/autoload.json")
        local decoded = HttpService:JSONDecode(data)
        for k, v in pairs(decoded) do
            if Settings[k] ~= nil then Settings[k] = v end
        end
    end
end)

local statusMsg = "KittyWare v5 loaded | RShift toggle"
if hasDrawing then
    statusMsg = statusMsg .. " | Drawing OK"
else
    statusMsg = statusMsg .. " | No Drawing (BBG mode)"
end
notify(statusMsg, 5)
