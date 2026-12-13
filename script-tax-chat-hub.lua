-- سكربت TAX CHAT - إصدار الواجهة العمودية
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local PlayerName = LocalPlayer.DisplayName or LocalPlayer.Name
local UserId = LocalPlayer.UserId
local ScriptStartTime = os.time()

-- [[ CONFIGURABLE SOUND TEMPLATES ]] --
local PHONK_ID = "93202214051700"
local MUSIC_VOLUME = 0.65
local NOTIFICATION_SOUND_ID = "rbxassetid://131661992591924"
local TOGGLE_SOUND_ID = "rbxassetid://12221967195"

-- STATE MANAGEMENT
local IsFullyLoaded = false
local uiToggled = true
local WasChatFrozen = false
local IsChatKicked = false
local unreadMessageCount = 0
local renderedMessageIds = {}
local CurrentThemeColor = Color3.fromRGB(255, 20, 147)
local DarkBG = Color3.fromRGB(18, 18, 24)
local SecondaryBG = Color3.fromRGB(28, 28, 36)

--====================================================
-- 1. INSTALOAD LOADING SYSTEM INITIALIZATION
--====================================================
local TargetGui = CoreGui
if not TargetGui or not pcall(function() local x = TargetGui.Name end) then
    TargetGui = PlayerGui
end

if TargetGui:FindFirstChild("InstaLoad_System") then
    TargetGui:FindFirstChild("InstaLoad_System"):Destroy()
end

local LoadScreenGui = Instance.new("ScreenGui")
LoadScreenGui.Name = "InstaLoad_System"
LoadScreenGui.Parent = TargetGui
LoadScreenGui.IgnoreGuiInset = true

local Blur = Instance.new("BlurEffect")
Blur.Size = 0
Blur.Parent = Lighting

local Overlay = Instance.new("Frame")
Overlay.Size = UDim2.new(1, 0, 1, 0)
Overlay.BackgroundColor3 = Color3.fromRGB(3, 1, 5)
Overlay.BackgroundTransparency = 1
Overlay.Parent = LoadScreenGui

local HaxCredits = Instance.new("TextLabel")
HaxCredits.Name = "HackerCredits"
HaxCredits.Size = UDim2.new(0, 250, 0, 25)
HaxCredits.Position = UDim2.new(0, 15, 0, 15)
HaxCredits.BackgroundTransparency = 1
HaxCredits.Text = "> TAX CHAT"
HaxCredits.TextColor3 = Color3.fromRGB(170, 0, 255)
HaxCredits.Font = Enum.Font.Code
HaxCredits.TextSize = 13
HaxCredits.TextXAlignment = Enum.TextXAlignment.Left
HaxCredits.ZIndex = 5
HaxCredits.Parent = LoadScreenGui

task.spawn(function()
    while task.wait(0.5) do
        if not HaxCredits or not HaxCredits.Parent then break end
        HaxCredits.Text = "> TAX CHAT_"
        task.wait(0.3)
        HaxCredits.Text = "> TAX CHAT "
    end
end)

local BackGlow = Instance.new("Frame")
BackGlow.Size = UDim2.new(0, 470, 0, 270)
BackGlow.Position = UDim2.new(0.5, -235, 0.5, -135)
BackGlow.BackgroundColor3 = Color3.fromRGB(100, 0, 220)
BackGlow.BackgroundTransparency = 0.95
BackGlow.BorderSizePixel = 0
BackGlow.Parent = LoadScreenGui

local GlowCorner = Instance.new("UICorner")
GlowCorner.CornerRadius = UDim.new(0.25, 0)
GlowCorner.Parent = BackGlow

local GlowStroke = Instance.new("UIStroke")
GlowStroke.Thickness = 6
GlowStroke.Transparency = 0.6
GlowStroke.Color = Color3.fromRGB(130, 0, 255)
GlowStroke.Parent = BackGlow

local LoadingFrame = Instance.new("Frame")
LoadingFrame.Size = UDim2.new(0, 450, 0, 250)
LoadingFrame.Position = UDim2.new(0.5, -225, 0.5, -125)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(10, 6, 14)
LoadingFrame.BackgroundTransparency = 0.35
LoadingFrame.BorderSizePixel = 0
LoadingFrame.ClipsDescendants = true
LoadingFrame.Parent = LoadScreenGui

local LoadingCorner = Instance.new("UICorner")
LoadingCorner.CornerRadius = UDim.new(0.25, 0)
LoadingCorner.Parent = LoadingFrame

local LoadingStroke = Instance.new("UIStroke")
LoadingStroke.Thickness = 3.5
LoadingStroke.Color = Color3.fromRGB(130, 0, 255)
LoadingStroke.Parent = LoadingFrame

local InnerGlassBorder = Instance.new("UIStroke")
InnerGlassBorder.Thickness = 1
InnerGlassBorder.Color = Color3.fromRGB(200, 100, 255)
InnerGlassBorder.Transparency = 0.85
InnerGlassBorder.Parent = LoadingFrame

local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 10, 30)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 5, 15))
}
UIGradient.Rotation = 45
UIGradient.Parent = LoadingFrame

local function createPurpleBubble()
    local bubble = Instance.new("TextLabel")
    bubble.Name = "GlassBubble"
    local size = math.random(12, 22)
    bubble.Size = UDim2.new(0, size, 0, size)
    bubble.Position = UDim2.new(math.random(5, 95)/100, 0, 1.05, 0)
    bubble.BackgroundTransparency = 1
    bubble.Text = "●"
    bubble.Font = Enum.Font.GothamBold
    bubble.TextSize = size
    bubble.TextColor3 = Color3.fromRGB(140, 20, 220)
    bubble.TextTransparency = 0.65
    bubble.ZIndex = 2
    bubble.Parent = LoadingFrame
    
    local speed = math.random(3, 5)
    TweenService:Create(bubble, TweenInfo.new(speed, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(bubble.Position.X.Scale, 0, -0.2, 0),
        TextTransparency = 1
    }):Play()
    Debris:AddItem(bubble, speed + 0.2)
end

task.spawn(function()
    while task.wait(0.4) do
        if not LoadingFrame or not LoadingFrame.Parent then break end
        createPurpleBubble()
    end
end)

local AvatarFrame = Instance.new("Frame")
AvatarFrame.Size = UDim2.new(0, 70, 0, 70)
AvatarFrame.Position = UDim2.new(0.5, -35, 0, 20)
AvatarFrame.BackgroundColor3 = Color3.fromRGB(15, 10, 25)
AvatarFrame.BorderSizePixel = 0
AvatarFrame.ZIndex = 3
AvatarFrame.Parent = LoadingFrame

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarFrame

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Thickness = 2.5
AvatarStroke.Color = Color3.fromRGB(130, 0, 255)
AvatarStroke.Parent = AvatarFrame

local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Size = UDim2.new(1, -4, 1, -4)
AvatarImage.Position = UDim2.new(0, 2, 0, 2)
AvatarImage.BackgroundTransparency = 1
AvatarImage.ImageTransparency = 0
AvatarImage.ZIndex = 3
AvatarImage.Parent = AvatarFrame

task.spawn(function()
    local success, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if success then AvatarImage.Image = thumb end
end)

local ImageCorner = Instance.new("UICorner")
ImageCorner.CornerRadius = UDim.new(1, 0)
ImageCorner.Parent = AvatarImage

local LoadTitle = Instance.new("TextLabel")
LoadTitle.Size = UDim2.new(1, 0, 0.25, 0)
LoadTitle.Position = UDim2.new(0, 0, 0.42, 0)
LoadTitle.Text = "TAX CHAT💬"
LoadTitle.TextColor3 = Color3.fromRGB(245, 240, 255)
LoadTitle.TextSize = 28
LoadTitle.Font = Enum.Font.GothamBold
LoadTitle.BackgroundTransparency = 1
LoadTitle.TextStrokeTransparency = 0.75
LoadTitle.TextStrokeColor3 = Color3.fromRGB(30, 0, 50)
LoadTitle.ZIndex = 3
LoadTitle.Parent = LoadingFrame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, 0, 0.15, 0)
Status.Position = UDim2.new(0, 0, 0.72, 0)
Status.Text = ""
Status.TextColor3 = Color3.fromRGB(180, 40, 255)
Status.TextSize = 13
Status.Font = Enum.Font.Code
Status.BackgroundTransparency = 1
Status.TextStrokeTransparency = 0.8
Status.ZIndex = 3
Status.Parent = LoadingFrame

local SOUND_MODE = "DOMAIN"
local function playCoreSfx(assetPath, pitch, vol)
    local s = Instance.new("Sound")
    s.SoundId = assetPath
    s.Volume = vol or 0.5
    s.Pitch = pitch or 1
    s.Parent = LoadScreenGui
    s:Play()
    Debris:AddItem(s, 3)
end

local rgbConnection
local function startSamuraiGlow()
    local wave = 0
    rgbConnection = RunService.Heartbeat:Connect(function(deltaTime)
        wave = (wave + deltaTime * 2) % (math.pi * 2)
        local pulseIntensity = 140 + (math.sin(wave) * 50)
        local samuraiPurple = Color3.fromRGB(pulseIntensity, 20, pulseIntensity + 40)
        LoadingStroke.Color = samuraiPurple
        GlowStroke.Color = samuraiPurple
        AvatarStroke.Color = samuraiPurple
    end)
end

local function typeWrite(label, text, speed)
    label.Text = ""
    for i = 1, #text do
        label.Text = string.sub(text, 1, i)
        if i % 2 == 0 then
            playCoreSfx("rbxasset://sounds/action_click.mp3", (SOUND_MODE == "DOMAIN" and 0.7 or 2.2), 0.3)
        end
        task.wait(speed or 0.04)
    end
end

--====================================================
-- 2. MAIN APPLICATION GLOBAL SYSTEMS & CONFIGS
--====================================================
local LightColors = {"#FF8C8C", "#8CFF8C", "#D28CFF", "#FFFFFF", "#8CE6FF"}
local function getUserColor(uId, sName)
    local num = uId or (sName and #sName) or 1
    return LightColors[(num % #LightColors) + 1]
end

local AvailableThemes = {
    {Name = "وردي TAX CHAT", Color = Color3.fromRGB(255, 20, 147)},
    {Name = "أحمر ياقوتي", Color = Color3.fromRGB(220, 20, 60)},
    {Name = "قرمزي", Color = Color3.fromRGB(180, 0, 0)},
    {Name = "غروب الشمس", Color = Color3.fromRGB(255, 80, 0)},
    {Name = "برتقالي", Color = Color3.fromRGB(255, 140, 0)},
    {Name = "ذهبي", Color = Color3.fromRGB(255, 215, 0)},
    {Name = "ليموني", Color = Color3.fromRGB(50, 205, 50)},
    {Name = "أخضر نيون", Color = Color3.fromRGB(57, 255, 20)},
    {Name = "أزرق مخضر", Color = Color3.fromRGB(0, 128, 128)},
    {Name = "سماوي", Color = Color3.fromRGB(0, 255, 255)},
    {Name = "أزرق ملكي", Color = Color3.fromRGB(65, 105, 225)},
    {Name = "بنفسجي نيون", Color = Color3.fromRGB(176, 38, 255)},
    {Name = "أبيض", Color = Color3.fromRGB(255, 255, 255)}
}

local TagColors = {
    ["صانع المحتوى"] = "#00FFFF",
    ["مميز"] = "#FFD700",
    ["مشرف"] = "#FF4500",
    ["لقب خاص"] = "#A832A8",
    ["أسطورة"] = "#FF0000",
    ["بريميوم"] = "#FFFFFF"
}

local ActiveRegistry = {
    {Name = "CoDev", Display = "TAX_CHAT", Id = 9986575325, Score = 1900, Followers = 19, Tag = "صانع المحتوى"},
    {Name = "viraat_shukla18", Display = "MAF1AxBOSSxVIRAAT", Id = 10810983412, Score = 1502, Followers = 120, Tag = "مميز"},
    {Name = "ERvGxEXcXOwn_Aarav2", Display = "KAIZO", Id = 10851126765, Score = 1501, Followers = 95, Tag = "مميز"},
    {Name = "DEVEL_DADA", Display = "AARAV", Id = 3037269372, Score = 1500, Followers = 110, Tag = "مميز"},
    {Name = "cutie246769", Display = "MAF1AxPxM_JAYDEV", Id = 7510343590, Score = 1202, Followers = 85, Tag = "مشرف"},
    {Name = "SaktLonda125", Display = "HER_DARK", Id = 5671172428, Score = 1201, Followers = 70, Tag = "مشرف"},
    {Name = "NAITIK877", Display = "REALxNaitik_backk", Id = 1985375834, Score = 1200, Followers = 90, Tag = "مشرف"},
    {Name = "zenittttttOG", Display = "BxD_ZeNit", Id = 8515976898, Score = 1000, Followers = 250, Tag = "لقب خاص"},
    {Name = "farhankind123", Display = "NOT_ROLEX", Id = 9112677145, Score = 803, Followers = 310, Tag = "أسطورة"},
    {Name = "IG132_YT", Display = "IshaxannXD", Id = 3676072545, Score = 802, Followers = 150, Tag = "أسطورة"},
    {Name = "The_KrakenHero", Display = "EGOxMAF1A_NOAH", Id = 8520604155, Score = 801, Followers = 420, Tag = "أسطورة"},
    {Name = "goumuan20", Display = "R3FL3XxCREATOR_SAM", Id = 7784898168, Score = 800, Followers = 185, Tag = "أسطورة"}
}

local selfFound = false
for _, v in ipairs(ActiveRegistry) do
    if v.Id == LocalPlayer.UserId then selfFound = true end
end
if not selfFound then
    table.insert(ActiveRegistry, {Name = LocalPlayer.Name, Display = LocalPlayer.DisplayName, Id = LocalPlayer.UserId, Score = 15, Followers = 0, Tag = "بريميوم"})
end

local StickerRegistry = {}
-- Single requested sticker. Replace the placeholder with its Roblox image/decal asset ID.
local baseStickers = {
    {Name = "George / Abdul Sticker 1", ID = "86336709074077"},
    {Name = "George / Abdul Sticker 2", ID = "139741926623794"},
    {Name = "George / Abdul Sticker 3", ID = "94021177383197"},
    {Name = "George / Abdul Sticker 4", ID = "122169582163546"},
    {Name = "George / Abdul Sticker 5", ID = "91689480739185"},
    {Name = "George / Abdul Sticker 6", ID = "128206941638669"},
    {Name = "George / Abdul Sticker 7", ID = "94433422552414"},
    {Name = "George / Abdul Sticker 8", ID = "134375974192668"},
    {Name = "George / Abdul Sticker 9", ID = "130368444127818"},
    {Name = "George / Abdul Sticker 10", ID = "98526009112930"},
    {Name = "George / Abdul Sticker 11", ID = "131098290520080"},
    {Name = "George / Abdul Sticker 12", ID = "115919279365669"},
    {Name = "George / Abdul Sticker 13", ID = "76958994444775"},
    {Name = "George / Abdul Sticker 14", ID = "84785658530383"},
    {Name = "George / Abdul Sticker 15", ID = "101146541690616"},
    {Name = "George / Abdul Sticker 16", ID = "75971558346950"},
    {Name = "George / Abdul Sticker 17", ID = "86948616928582"},
    {Name = "George / Abdul Sticker 18", ID = "92946959090730"},
    {Name = "George / Abdul Sticker 19", ID = "79937896838127"},
    {Name = "George / Abdul Sticker 20", ID = "136715337972321"},
    {Name = "George / Abdul Sticker 21", ID = "103921007681560"},
    {Name = "George / Abdul Sticker 22", ID = "80326528456194"},
    {Name = "George / Abdul Sticker 23", ID = "71638879650420"},
    {Name = "George / Abdul Sticker 24", ID = "74399481230542"},
    {Name = "George / Abdul Sticker 25", ID = "104679573737469"},
    {Name = "George / Abdul Sticker 26", ID = "116620362272399"},
    {Name = "George / Abdul Sticker 27", ID = "119531000446249"},
    {Name = "George / Abdul Sticker 28", ID = "93163855973550"},
    {Name = "George / Abdul Sticker 29", ID = "116431175390835"},
    {Name = "George / Abdul Sticker 30", ID = "104854470548201"},
    {Name = "George / Abdul Sticker 31", ID = "80157054066075"},
    {Name = "George / Abdul Sticker 32", ID = "125052989500568"},
    {Name = "George / Abdul Sticker 33", ID = "139863023298306"},
    {Name = "George / Abdul Sticker 34", ID = "89015750606544"},
    {Name = "George / Abdul Sticker 35", ID = "91938714688502"},
    {Name = "George / Abdul Sticker 36", ID = "139128236887832"},
    {Name = "George / Abdul Sticker 37", ID = "137386267869413"},
    {Name = "George / Abdul Sticker 38", ID = "73411421171511"},
    {Name = "George / Abdul Sticker 39", ID = "119109260332104"},
    {Name = "George / Abdul Sticker 40", ID = "96916903736461"},
    {Name = "George / Abdul Sticker 41", ID = "97024398389133"},
    {Name = "George / Abdul Sticker 42", ID = "129012384792831"},
    {Name = "George / Abdul Sticker 43", ID = "136836756972413"},
    {Name = "George / Abdul Sticker 44", ID = "89709462769666"},
    {Name = "George / Abdul Sticker 45", ID = "110452579373621"},
    {Name = "George / Abdul Sticker 46", ID = "119620594588181"},
    {Name = "George / Abdul Sticker 47", ID = "94969628121564"},
    {Name = "George / Abdul Sticker 48", ID = "134919232918783"},
    {Name = "George / Abdul Sticker 49", ID = "136879380150763"},
    {Name = "George / Abdul Sticker 50", ID = "101510223937716"},
    {Name = "George / Abdul Sticker 51", ID = "104699897840940"},
    {Name = "George / Abdul Sticker 52", ID = "139128678756932"},
    {Name = "George / Abdul Sticker 53", ID = "74372689003599"},
    {Name = "George / Abdul Sticker 54", ID = "116158098410279"},
    {Name = "George / Abdul Sticker 55", ID = "117363694930129"},
    {Name = "George / Abdul Sticker 56", ID = "73388041689497"},
    {Name = "George / Abdul Sticker 57", ID = "80632691471517"},
    {Name = "George / Abdul Sticker 58", ID = "88685674294834"},
    {Name = "George / Abdul Sticker 59", ID = "113252350702977"},
    {Name = "George / Abdul Sticker 60", ID = "82760559484667"},
    {Name = "George / Abdul Sticker 61", ID = "85269218361147"},
    {Name = "George / Abdul Sticker 62", ID = "91446227201061"},
    {Name = "George / Abdul Sticker 63", ID = "131825642772993"},
    {Name = "George / Abdul Sticker 64", ID = "83488750494628"},
    {Name = "George / Abdul Sticker 65", ID = "107382495564278"},
    {Name = "George / Abdul Sticker 66", ID = "89347217517225"},
    {Name = "George / Abdul Sticker 67", ID = "70514243253567"},
    {Name = "George / Abdul Sticker 68", ID = "100956567958166"},
    {Name = "George / Abdul Sticker 69", ID = "136672362562649"},
    {Name = "George / Abdul Sticker 70", ID = "71645772901627"},
    {Name = "George / Abdul Sticker 71", ID = "103132892959691"},
    {Name = "George / Abdul Sticker 72", ID = "90364933157263"},
    {Name = "George / Abdul Sticker 73", ID = "132425529210764"},
    {Name = "George / Abdul Sticker 74", ID = "72694981827877"},
    {Name = "George / Abdul Sticker 75", ID = "76926491557689"},
    {Name = "George / Abdul Sticker 76", ID = "111021865740008"},
    {Name = "George / Abdul Sticker 77", ID = "96376722978692"},
    {Name = "George / Abdul Sticker 78", ID = "127056679363364"},
    {Name = "George / Abdul Sticker 79", ID = "134522073255278"},
    {Name = "George / Abdul Sticker 80", ID = "106435865600563"},
    {Name = "George / Abdul Sticker 81", ID = "91792036280357"},
    {Name = "George / Abdul Sticker 82", ID = "132716700994483"},
    {Name = "George / Abdul Sticker 83", ID = "71358692358836"},
    {Name = "George / Abdul Sticker 84", ID = "107094065601074"},
    {Name = "George / Abdul Sticker 85", ID = "98080953984116"},
    {Name = "George / Abdul Sticker 86", ID = "100985738475871"},
    {Name = "George / Abdul Sticker 87", ID = "79285321382888"},
    {Name = "George / Abdul Sticker 88", ID = "82716683136770"},
    {Name = "George / Abdul Sticker 89", ID = "84062115733603"},
    {Name = "George / Abdul Sticker 90", ID = "82443773212358"},
    {Name = "George / Abdul Sticker 91", ID = "139103226283110"},
    {Name = "George / Abdul Sticker 92", ID = "102667822545867"},
    {Name = "George / Abdul Sticker 93", ID = "75166516948426"},
    {Name = "George / Abdul Sticker 94", ID = "108443241948299"},
    {Name = "George / Abdul Sticker 95", ID = "100913429736788"},
    {Name = "George / Abdul Sticker 96", ID = "126155452969559"},
    {Name = "George / Abdul Sticker 97", ID = "76528918733148"},
    {Name = "George / Abdul Sticker 98", ID = "139746534721570"},
    {Name = "George / Abdul Sticker 99", ID = "107882158860216"},
    {Name = "George / Abdul Sticker 100", ID = "99467189295335"},
    {Name = "George / Abdul Sticker 101", ID = "10180536602"},
    {Name = "George / Abdul Sticker 102", ID = "7784574127"},
    {Name = "George / Abdul Sticker 103", ID = "96463708021010"},
    {Name = "George / Abdul Sticker 104", ID = "124145396344946"},
    {Name = "George / Abdul Sticker 105", ID = "77449075537615"},
    {Name = "George / Abdul Sticker 106", ID = "86278563388796"},
    {Name = "George / Abdul Sticker 107", ID = "75030286063678"},
    {Name = "George / Abdul Sticker 108", ID = "91965007204396"},
    {Name = "George / Abdul Sticker 109", ID = "135700976643537"},
    {Name = "George / Abdul Sticker 110", ID = "81437059666138"},
    {Name = "George / Abdul Sticker 111", ID = "112947637609310"},
    {Name = "George / Abdul Sticker 112", ID = "9535816766"},
    {Name = "George / Abdul Sticker 113", ID = "17597703320"},
    {Name = "George / Abdul Sticker 114", ID = "13166065031"},
    {Name = "George / Abdul Sticker 115", ID = "94625331166483"},
    {Name = "George / Abdul Sticker 116", ID = "103845863474380"},
    {Name = "George / Abdul Sticker 117", ID = "7530801913"},
    {Name = "George / Abdul Sticker 118", ID = "71992024065641"},
    {Name = "George / Abdul Sticker 119", ID = "16022747924"},
    {Name = "George / Abdul Sticker 120", ID = "84406977929953"},
    {Name = "George / Abdul Sticker 121", ID = "11818627075"},
    {Name = "George / Abdul Sticker 122", ID = "2094272667"},
    {Name = "George / Abdul Sticker 123", ID = "2790989672"},
    {Name = "George / Abdul Sticker 124", ID = "14334644220"},
    {Name = "George / Abdul Sticker 125", ID = "14107602842"},
    {Name = "George / Abdul Sticker 126", ID = "130121292590990"},
    {Name = "George / Abdul Sticker 127", ID = "129040222524985"},
    {Name = "George / Abdul Sticker 128", ID = "87239554144904"},
    {Name = "George / Abdul Sticker 129", ID = "107949395268622"},
    {Name = "George / Abdul Sticker 130", ID = "100722574482118"},
    {Name = "George / Abdul Sticker 131", ID = "10843005100"},
    {Name = "George / Abdul Sticker 132", ID = "130819442854007"},
    {Name = "George / Abdul Sticker 133", ID = "85407192167743"},
    {Name = "George / Abdul Sticker 134", ID = "116671713835756"},
    {Name = "George / Abdul Sticker 135", ID = "113433225859507"},
    {Name = "George / Abdul Sticker 136", ID = "135626579756980"},
    {Name = "George / Abdul Sticker 137", ID = "82732486060449"},
    {Name = "George / Abdul Sticker 138", ID = "139957369535197"},
    {Name = "George / Abdul Sticker 139", ID = "76041428119690"},
    {Name = "George / Abdul Sticker 140", ID = "121519423315170"},
    {Name = "George / Abdul Sticker 141", ID = "93373631313287"},
    {Name = "George / Abdul Sticker 142", ID = "97394539876577"},
    {Name = "George / Abdul Sticker 143", ID = "101940253916665"},
    {Name = "George / Abdul Sticker 144", ID = "78230203607312"},
    {Name = "George / Abdul Sticker 145", ID = "80353264115457"},
    {Name = "George / Abdul Sticker 146", ID = "101341480444341"},
    {Name = "George / Abdul Sticker 147", ID = "137764081130069"},
    {Name = "George / Abdul Sticker 148", ID = "129411122687899"},
    {Name = "George / Abdul Sticker 149", ID = "108586661676568"},
    {Name = "George / Abdul Sticker 150", ID = "139170316377078"},
    {Name = "George / Abdul Sticker 151", ID = "131387856318248"},
    {Name = "George / Abdul Sticker 152", ID = "85031627481050"},
    {Name = "George / Abdul Sticker 153", ID = "90949982441987"},
    {Name = "George / Abdul Sticker 154", ID = "123566128421906"},
    {Name = "George / Abdul Sticker 155", ID = "100644268219896"},
    {Name = "George / Abdul Sticker 156", ID = "114738142020573"},
    {Name = "George / Abdul Sticker 157", ID = "129436581353076"},
    {Name = "George / Abdul Sticker 158", ID = "107530665828884"},
    {Name = "George / Abdul Sticker 159", ID = "76701301100474"},
    {Name = "George / Abdul Sticker 160", ID = "106993995656210"},
    {Name = "George / Abdul Sticker 161", ID = "130995533340059"},
    {Name = "George / Abdul Sticker 162", ID = "131265228995244"},
    {Name = "George / Abdul Sticker 163", ID = "101193349519482"},
    {Name = "George / Abdul Sticker 164", ID = "125579400587832"},
    {Name = "George / Abdul Sticker 165", ID = "131777963439240"},
    {Name = "George / Abdul Sticker 166", ID = "96071386522392"},
    {Name = "George / Abdul Sticker 167", ID = "100128373450992"},
    {Name = "George / Abdul Sticker 168", ID = "93950633262670"},
    {Name = "George / Abdul Sticker 169", ID = "77922945260423"},
    {Name = "George / Abdul Sticker 170", ID = "95459780800070"},
    {Name = "George / Abdul Sticker 171", ID = "13138639101"},
    {Name = "George / Abdul Sticker 172", ID = "114817456427928"},
    {Name = "George / Abdul Sticker 173", ID = "83110602515524"},
    {Name = "George / Abdul Sticker 174", ID = "13423732226"},
    {Name = "George / Abdul Sticker 175", ID = "114378743555120"},
    {Name = "George / Abdul Sticker 176", ID = "124389524534393"},
    {Name = "George / Abdul Sticker 177", ID = "131740449428596"},
    {Name = "George / Abdul Sticker 178", ID = "107876597203474"},
    {Name = "George / Abdul Sticker 179", ID = "83960085771129"},
    {Name = "George / Abdul Sticker 180", ID = "8373881910"},
    {Name = "George / Abdul Sticker 181", ID = "126135942985924"},
    {Name = "George / Abdul Sticker 182", ID = "124247673107096"},
    {Name = "George / Abdul Sticker 183", ID = "88542112978385"},
    {Name = "George / Abdul Sticker 184", ID = "102082261254801"},
    {Name = "George / Abdul Sticker 185", ID = "1037608395"},
    {Name = "George / Abdul Sticker 186", ID = "112797727419132"},
    {Name = "George / Abdul Sticker 187", ID = "70394982858921"},
    {Name = "George / Abdul Sticker 188", ID = "134489420818071"},
    {Name = "George / Abdul Sticker 189", ID = "122335366805072"},
    {Name = "George / Abdul Sticker 190", ID = "1107231023"},
    {Name = "George / Abdul Sticker 191", ID = "102457261441513"},
    {Name = "George / Abdul Sticker 192", ID = "133134971626967"},
    {Name = "George / Abdul Sticker 193", ID = "138553332358143"},
    {Name = "George / Abdul Sticker 194", ID = "74304972370571"},
    {Name = "George / Abdul Sticker 195", ID = "7371693428"},
    {Name = "George / Abdul Sticker 196", ID = "80348936684466"},
    {Name = "George / Abdul Sticker 197", ID = "73734598205579"},
    {Name = "George / Abdul Sticker 198", ID = "139102852885974"},
    {Name = "George / Abdul Sticker 199", ID = "74341686656768"},
    {Name = "George / Abdul Sticker 200", ID = "6675554347"},
    {Name = "George / Abdul Sticker 201", ID = "130292610260037"},
    {Name = "George / Abdul Sticker 202", ID = "78136759935135"},
    {Name = "George / Abdul Sticker 203", ID = "80268961445679"},
    {Name = "George / Abdul Sticker 204", ID = "906541849"},
    {Name = "George / Abdul Sticker 205", ID = "1159595282"},
    {Name = "George / Abdul Sticker 206", ID = "102454731178873"},
    {Name = "George / Abdul Sticker 207", ID = "7129155278"},
    {Name = "George / Abdul Sticker 208", ID = "9835676498"},
    {Name = "George / Abdul Sticker 209", ID = "7183911245"},
    {Name = "George / Abdul Sticker 210", ID = "7265936201"},
    {Name = "George / Abdul Sticker 211", ID = "8652665149"},
    {Name = "George / Abdul Sticker 212", ID = "10341849885"},
    {Name = "George / Abdul Sticker 213", ID = "11425468695"},
    {Name = "George / Abdul Sticker 214", ID = "10984594739"},
    {Name = "George / Abdul Sticker 215", ID = "12882821182"},
    {Name = "George / Abdul Sticker 216", ID = "6159452404"},
    {Name = "George / Abdul Sticker 217", ID = "2499469079"},
    {Name = "George / Abdul Sticker 218", ID = "10149736922"},
    {Name = "George / Abdul Sticker 219", ID = "5009915812"},
    {Name = "George / Abdul Sticker 220", ID = "11435555509"},
    {Name = "George / Abdul Sticker 221", ID = "4632517063"},
    {Name = "George / Abdul Sticker 222", ID = "11648237431"},
    {Name = "George / Abdul Sticker 223", ID = "9142678957"},
    {Name = "George / Abdul Sticker 224", ID = "7279137105"},
    {Name = "George / Abdul Sticker 225", ID = "2368504441"},
    {Name = "George / Abdul Sticker 226", ID = "10180628714"},
    {Name = "George / Abdul Sticker 227", ID = "6090344677"},
    {Name = "George / Abdul Sticker 228", ID = "9676276958"},
    {Name = "George / Abdul Sticker 229", ID = "9895184382"},
    {Name = "George / Abdul Sticker 230", ID = "6403436082"},
    {Name = "George / Abdul Sticker 231", ID = "9180622670"},
    {Name = "Requested Image Sticker (needs Roblox Asset ID)", ID = "PASTE_ROBLOX_ASSET_ID_HERE"},
}

for i, sticker in ipairs(baseStickers) do
    table.insert(StickerRegistry, {
        Name = sticker.Name,
        ID = "rbxthumb://type=Asset&id=" .. sticker.ID .. "&w=420&h=420"
    })
end

local ThemeObjects = { Backgrounds = {}, Strokes = {}, Texts = {} }

-- Stabilized Exploit HTTP Interceptor
local request_func = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
if not request_func then
    request_func = function(options)
        local success, result = pcall(function()
            if options.Method == "GET" then
                return {StatusCode = 200, Body = game:HttpGet(options.Url)}
            elseif options.Method == "POST" then
                return {StatusCode = 200, Body = game:HttpPost(options.Url, options.Body)}
            elseif options.Method == "PUT" then
                return HttpService:RequestAsync({
                    Url = options.Url,
                    Method = "PUT",
                    Headers = options.Headers or { ["Content-Type"] = "application/json" },
                    Body = options.Body or ""
                })
            end
        end)
        return success and result or {StatusCode = 400, Body = "null"}
    end
end

--====================================================
-- 3. ROLEPLAY IDENTITY & NETWORK BROADCAST
--====================================================
local RE = ReplicatedStorage:WaitForChild("RE", 5)
if RE then
    local NameRemote = RE:WaitForChild("1RPNam1eTex1t", 5)
    local ColorRemote = RE:WaitForChild("1RPNam1eColo1r", 5)
    if NameRemote and ColorRemote then
        task.spawn(function()
            task.wait(1)
            pcall(function()
                NameRemote:FireServer("RolePlayName"," TAX CHAT ")
                NameRemote:FireServer("RolePlayBio"," ︵‿مرحباً بك، "..string.upper(LocalPlayer.DisplayName or LocalPlayer.Name))
            end)
            while true do
                local c = Color3.fromHSV(tick()%5/5,1,1)
                pcall(function()
                    ColorRemote:FireServer("PickingRPNameColor",c)
                    ColorRemote:FireServer("PickingRPBioColor",c)
                end)
                task.wait(0.1)
            end
        end)
    end
end

--====================================================
-- 4. PRIMARY USER INTERFACE CONSTRUCT
--====================================================
if CoreGui:FindFirstChild("SecretGlobalChat") then CoreGui:FindFirstChild("SecretGlobalChat"):Destroy() end
if CoreGui:FindFirstChild("SecretGlobalChat_Notifs") then CoreGui:FindFirstChild("SecretGlobalChat_Notifs"):Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SecretGlobalChat"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.Enabled = false


-- نافذة الرسائل الخاصة (نظام Private المستعمل في George Chat)
local PRIVATE_BASE = "https://chatgeorge-48b1f-default-rtdb.firebaseio.com/"
local privateTargetId, privateTargetName = nil, nil
local privateSeen = {}
local PrivateFrame = Instance.new("Frame")
PrivateFrame.Name = "TAXPrivateChat"
PrivateFrame.Size = UDim2.new(0, 340, 0, 300)
PrivateFrame.Position = UDim2.new(0.5, -170, 0.5, -150)
PrivateFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
PrivateFrame.BorderSizePixel = 0
PrivateFrame.Visible = false
PrivateFrame.ZIndex = 80
PrivateFrame.Parent = ScreenGui
Instance.new("UICorner", PrivateFrame).CornerRadius = UDim.new(0, 10)
local PrivateTitle = Instance.new("TextLabel")
PrivateTitle.Size = UDim2.new(1, -48, 0, 30)
PrivateTitle.Position = UDim2.new(0, 10, 0, 5)
PrivateTitle.BackgroundTransparency = 1
PrivateTitle.Text = "رسالة خاصة"
PrivateTitle.TextColor3 = Color3.fromRGB(230, 190, 255)
PrivateTitle.Font = Enum.Font.GothamBold
PrivateTitle.TextSize = 13
PrivateTitle.TextXAlignment = Enum.TextXAlignment.Left
PrivateTitle.ZIndex = 81
PrivateTitle.Parent = PrivateFrame
local PrivateClose = Instance.new("TextButton")
PrivateClose.Size = UDim2.new(0, 30, 0, 26)
PrivateClose.Position = UDim2.new(1, -36, 0, 6)
PrivateClose.Text = "X"
PrivateClose.TextColor3 = Color3.new(1,1,1)
PrivateClose.BackgroundColor3 = Color3.fromRGB(70, 45, 80)
PrivateClose.ZIndex = 82
PrivateClose.Parent = PrivateFrame
PrivateClose.Activated:Connect(function() PrivateFrame.Visible = false end)
local PrivateList = Instance.new("ScrollingFrame")
PrivateList.Size = UDim2.new(1, -16, 1, -82)
PrivateList.Position = UDim2.new(0, 8, 0, 38)
PrivateList.BackgroundTransparency = 1
PrivateList.BorderSizePixel = 0
PrivateList.ScrollBarThickness = 3
PrivateList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PrivateList.CanvasSize = UDim2.new(0,0,0,0)
PrivateList.ZIndex = 81
PrivateList.Parent = PrivateFrame
local PrivateLayout = Instance.new("UIListLayout")
PrivateLayout.Padding = UDim.new(0, 5)
PrivateLayout.Parent = PrivateList
local PrivateInput = Instance.new("TextBox")
PrivateInput.Size = UDim2.new(1, -82, 0, 30)
PrivateInput.Position = UDim2.new(0, 8, 1, -36)
PrivateInput.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
PrivateInput.TextColor3 = Color3.new(1,1,1)
PrivateInput.PlaceholderText = "اكتب رسالة خاصة..."
PrivateInput.Text = ""
PrivateInput.ClearTextOnFocus = false
PrivateInput.ZIndex = 82
PrivateInput.Parent = PrivateFrame
local PrivateSend = Instance.new("TextButton")
PrivateSend.Size = UDim2.new(0, 66, 0, 30)
PrivateSend.Position = UDim2.new(1, -74, 1, -36)
PrivateSend.BackgroundColor3 = CurrentThemeColor
PrivateSend.Text = "إرسال"
PrivateSend.TextColor3 = Color3.new(1,1,1)
PrivateSend.ZIndex = 82
PrivateSend.Parent = PrivateFrame
local function addPrivateLine(who, body, mine)
    local line = Instance.new("TextLabel")
    line.BackgroundTransparency = 1
    line.Size = UDim2.new(1, -8, 0, 0)
    line.AutomaticSize = Enum.AutomaticSize.Y
    line.TextWrapped = true
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.Font = Enum.Font.Gotham
    line.TextSize = 12
    line.TextColor3 = mine and Color3.fromRGB(190, 255, 200) or Color3.fromRGB(255,255,255)
    line.Text = tostring(who) .. ": " .. tostring(body)
    line.ZIndex = 82
    line.Parent = PrivateList
    task.defer(function() PrivateList.CanvasPosition = Vector2.new(0, math.max(0, PrivateList.AbsoluteCanvasSize.Y)) end)
end
local function openPrivateChat(targetId, targetName)
    targetId = tonumber(targetId)
    if not targetId or targetId == LocalPlayer.UserId then return end
    privateTargetId, privateTargetName = targetId, tostring(targetName or targetId)
    PrivateTitle.Text = "✉ خاص مع " .. privateTargetName
    PrivateFrame.Visible = true
    for _, child in ipairs(PrivateList:GetChildren()) do if child ~= PrivateLayout then child:Destroy() end end
    table.clear(privateSeen)
    PrivateInput:CaptureFocus()
end
local function sendPrivateMessage()
    local body = tostring(PrivateInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if body == "" or not privateTargetId then return end
    if #body > 200 then body = string.sub(body, 1, 200) end
    PrivateInput.Text = ""
    local id = HttpService:GenerateGUID(false)
    local payload = HttpService:JSONEncode({From=LocalPlayer.DisplayName, FromId=LocalPlayer.UserId, To=privateTargetName, ToId=privateTargetId, Message=body, Time=os.time(), MsgId=id})
    privateSeen[id] = true
    addPrivateLine("أنت", body, true)
    task.spawn(function()
        pcall(function() request_func({Url=PRIVATE_BASE .. "Private/" .. tostring(privateTargetId) .. ".json", Method="POST", Headers={["Content-Type"]="application/json"}, Body=payload}) end)
    end)
end
PrivateSend.Activated:Connect(sendPrivateMessage)
PrivateInput.FocusLost:Connect(function(enterPressed) if enterPressed then sendPrivateMessage() end end)
task.spawn(function()
    while ScreenGui.Parent do
        task.wait(3)
        if privateTargetId then
            local ok, response = pcall(function() return request_func({Url=PRIVATE_BASE .. "Private/" .. tostring(LocalPlayer.UserId) .. ".json", Method="GET"}) end)
            if ok and response and response.Body then
                local decodedOk, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
                if decodedOk and type(data) == "table" then
                    local messages = {}
                    for key, item in pairs(data) do
                        if type(item) == "table" then table.insert(messages, {key=key, value=item}) end
                    end
                    table.sort(messages, function(a,b) return (tonumber(a.value.Time) or 0) < (tonumber(b.value.Time) or 0) end)
                    for _, entry in ipairs(messages) do
                        local m = entry.value
                        local id = tostring(m.MsgId or entry.key)
                        if not privateSeen[id] and tonumber(m.FromId) == privateTargetId and tonumber(m.ToId) == LocalPlayer.UserId then
                            privateSeen[id] = true
                            addPrivateLine(m.From or privateTargetName, m.Message or "", false)
                        end
                    end
                end
            end
        end
    end
end)

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "SecretGlobalChat_Notifs"
NotifGui.Parent = CoreGui
NotifGui.ResetOnSpawn = false

local VerticalToggle = Instance.new("Frame")
VerticalToggle.Size = UDim2.new(0, 54, 0, 160)
VerticalToggle.Position = UDim2.new(0, 10, 0.4, -80)
VerticalToggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
VerticalToggle.BackgroundTransparency = 0.4
VerticalToggle.BorderSizePixel = 0
VerticalToggle.Active = true
VerticalToggle.ZIndex = 20
VerticalToggle.Parent = ScreenGui

local VTCorner = Instance.new("UICorner")
VTCorner.CornerRadius = UDim.new(0, 12)
VTCorner.Parent = VerticalToggle

local VTStroke = Instance.new("UIStroke")
VTStroke.Thickness = 1.5
VTStroke.Color = Color3.fromRGB(80,80,90)
VTStroke.Parent = VerticalToggle

local TopIcon = Instance.new("ImageLabel")
TopIcon.Size = UDim2.new(0, 32, 0, 32)
TopIcon.Position = UDim2.new(0.5, -16, 0, 10)
TopIcon.BackgroundTransparency = 1
TopIcon.Image = "rbxassetid://6031763426"
TopIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
pcall(function() TopIcon.Selectable = false end)
TopIcon.ZIndex = 21
TopIcon.Parent = VerticalToggle

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(1, 0, 1, -45)
ToggleButton.Position = UDim2.new(0, 0, 0, 45)
ToggleButton.BackgroundTransparency = 1
ToggleButton.Text = "T\nA\nX"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.Active = true
ToggleButton.ZIndex = 22
ToggleButton.AutoButtonColor = false
ToggleButton.Parent = VerticalToggle

-- عدّاد الرسائل الجديدة التي وصلت والنافذة مغلقة.
local UnreadBadge = Instance.new("TextLabel")
UnreadBadge.Name = "UnreadBadge"
UnreadBadge.Size = UDim2.new(0, 23, 0, 23)
UnreadBadge.Position = UDim2.new(1, -10, 0, -8)
UnreadBadge.BackgroundColor3 = Color3.fromRGB(235, 55, 75)
UnreadBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
UnreadBadge.Text = ""
UnreadBadge.TextSize = 13
UnreadBadge.Font = Enum.Font.GothamBold
UnreadBadge.Visible = false
UnreadBadge.BorderSizePixel = 0
UnreadBadge.ZIndex = 30
UnreadBadge.Parent = VerticalToggle

local UnreadBadgeCorner = Instance.new("UICorner")
UnreadBadgeCorner.CornerRadius = UDim.new(1, 0)
UnreadBadgeCorner.Parent = UnreadBadge

local UnreadBadgeStroke = Instance.new("UIStroke")
UnreadBadgeStroke.Thickness = 1.5
UnreadBadgeStroke.Color = Color3.fromRGB(255, 255, 255)
UnreadBadgeStroke.Parent = UnreadBadge

local function updateUnreadBadge()
    if unreadMessageCount > 0 then
        UnreadBadge.Text = unreadMessageCount > 99 and "99+" or tostring(unreadMessageCount)
        UnreadBadge.Visible = true
    else
        UnreadBadge.Text = ""
        UnreadBadge.Visible = false
    end
end

local MainFrame = Instance.new("CanvasGroup")
MainFrame.Size = UDim2.new(0, 460, 0, 440)
MainFrame.Position = UDim2.new(0.5, -230, 0.4, -190)
MainFrame.BackgroundColor3 = DarkBG
MainFrame.GroupTransparency = 0
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 2
MainStroke.Color = CurrentThemeColor
MainStroke.Parent = MainFrame
table.insert(ThemeObjects.Strokes, MainStroke)

--====================================================
-- INSTANT TOGGLE EVENT BINDINGS
--====================================================
local function toggleMenu()
    if not IsFullyLoaded or IsChatKicked then return end
    uiToggled = not uiToggled
    local sfx = Instance.new("Sound")
    sfx.SoundId = TOGGLE_SOUND_ID
    sfx.Volume = 0.8
    sfx.Parent = MainFrame
    sfx:Play()
    Debris:AddItem(sfx, 2)
    
    if uiToggled then
        unreadMessageCount = 0
        updateUnreadBadge()
        MainFrame.Visible = true
        TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {GroupTransparency = 0}):Play()
    else
        local fadeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {GroupTransparency = 1})
        fadeTween:Play()
        fadeTween.Completed:Connect(function()
            if not uiToggled then MainFrame.Visible = false end
        end)
    end
end

-- زر الفتح والإغلاق: سحب بالماوس أو اللمس، والنقرة العادية تفتح/تخفي الواجهة.
-- فصلنا السحب عن Activated حتى لا تتعارض حركة الزر مع النقر عليه.
local togglePressInput = nil
local togglePressPosition = nil
local toggleStartPosition = nil
local toggleWasDragged = false
local toggleDragThreshold = 7

ToggleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        togglePressInput = input
        togglePressPosition = input.Position
        toggleStartPosition = VerticalToggle.Position
        toggleWasDragged = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not togglePressInput then return end

    local isMouseMove = togglePressInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchMove = togglePressInput.UserInputType == Enum.UserInputType.Touch
        and input == togglePressInput

    if isMouseMove or isTouchMove then
        local delta = input.Position - togglePressPosition
        if math.abs(delta.X) > toggleDragThreshold or math.abs(delta.Y) > toggleDragThreshold then
            toggleWasDragged = true
        end
        if toggleWasDragged then
            VerticalToggle.Position = UDim2.new(
                toggleStartPosition.X.Scale, toggleStartPosition.X.Offset + delta.X,
                toggleStartPosition.Y.Scale, toggleStartPosition.Y.Offset + delta.Y
            )
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if togglePressInput and (
        input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local wasClick = not toggleWasDragged
        togglePressInput = nil
        togglePressPosition = nil
        toggleStartPosition = nil
        toggleWasDragged = false
        if wasClick then
            toggleMenu()
        end
    end
end)

UserInputService.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.X then
        toggleMenu()
    end
end)

local function startModernBackgroundBubbles()
    task.spawn(function()
        while true do
            task.wait(math.random(6, 12) / 10)
            if not MainFrame or not MainFrame.Parent then break end
            if MainFrame.Visible and MainFrame.GroupTransparency < 0.9 then
                local b = Instance.new("TextLabel")
                b.Name = "AmbientBubble"
                local diameter = math.random(14, 28)
                b.Size = UDim2.new(0, diameter, 0, diameter)
                b.Position = UDim2.new(math.random(3, 93) / 100, 0, 1, 5)
                b.BackgroundTransparency = 1
                b.Text = "●"
                b.Font = Enum.Font.GothamBold
                b.TextSize = diameter
                b.TextColor3 = CurrentThemeColor
                b.TextTransparency = 0.95
                b.ZIndex = 1
                b.Parent = MainFrame
                
                local duration = math.random(4, 7)
                TweenService:Create(b, TweenInfo.new(duration * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2.new(b.Position.X.Scale, 0, 0.5, 0),
                    TextTransparency = 0.55
                }):Play()
                
                task.delay(duration * 0.4, function()
                    if b and b.Parent then
                        TweenService:Create(b, TweenInfo.new(duration * 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Position = UDim2.new(b.Position.X.Scale, 0, -0.1, 0),
                            TextTransparency = 1
                        }):Play()
                    end
                end)
                Debris:AddItem(b, duration + 0.5)
            end
        end
    end)
end

local ContextMenu = Instance.new("Frame")
ContextMenu.Size = UDim2.new(0, 158, 0, 102)
ContextMenu.BackgroundColor3 = SecondaryBG
ContextMenu.BorderSizePixel = 0
ContextMenu.Visible = false
ContextMenu.ZIndex = 100
ContextMenu.Parent = ScreenGui

local CMCorn = Instance.new("UICorner")
CMCorn.CornerRadius = UDim.new(0, 6)
CMCorn.Parent = ContextMenu

local CMStroke = Instance.new("UIStroke")
CMStroke.Thickness = 1
CMStroke.Color = CurrentThemeColor
CMStroke.Parent = ContextMenu
table.insert(ThemeObjects.Strokes, CMStroke)

local CMCopyBtn = Instance.new("TextButton")
CMCopyBtn.Size = UDim2.new(1, 0, 0, 34)
CMCopyBtn.BackgroundTransparency = 1
CMCopyBtn.Text = "نسخ الرسالة"
CMCopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CMCopyBtn.Font = Enum.Font.GothamBold
CMCopyBtn.TextSize = 12
CMCopyBtn.ZIndex = 101
CMCopyBtn.Parent = ContextMenu

local CMProfileBtn = Instance.new("TextButton")
CMProfileBtn.Name = "ViewSenderProfile"
CMProfileBtn.Position = UDim2.new(0, 0, 0, 34)
CMProfileBtn.Size = UDim2.new(1, 0, 0, 34)
CMProfileBtn.BackgroundTransparency = 1
CMProfileBtn.Text = "👤 عرض الملف الشخصي"
CMProfileBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CMProfileBtn.Font = Enum.Font.GothamBold
CMProfileBtn.TextSize = 11
CMProfileBtn.ZIndex = 101
CMProfileBtn.Parent = ContextMenu

local CMPrivateBtn = Instance.new("TextButton")
CMPrivateBtn.Name = "PrivateMessageAction"
CMPrivateBtn.Position = UDim2.new(0, 0, 0, 68)
CMPrivateBtn.Size = UDim2.new(1, 0, 0, 34)
CMPrivateBtn.BackgroundTransparency = 1
CMPrivateBtn.Text = "إرسال خاص"
CMPrivateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CMPrivateBtn.Font = Enum.Font.GothamBold
CMPrivateBtn.TextSize = 12
CMPrivateBtn.ZIndex = 101
CMPrivateBtn.Parent = ContextMenu

local contextCopyText = ""
local contextTargetId, contextTargetName = nil, nil
local function showSenderProfile()
    if not contextTargetId then return end
    local old = ScreenGui:FindFirstChild("TAXSenderProfile")
    if old then old:Destroy() end

    local profile = Instance.new("Frame")
    profile.Name = "TAXSenderProfile"
    profile.Size = UDim2.new(0, 290, 0, 220)
    profile.Position = UDim2.new(0.5, -145, 0.5, -110)
    profile.BackgroundColor3 = SecondaryBG
    profile.BorderSizePixel = 0
    profile.ZIndex = 150
    profile.Parent = ScreenGui
    Instance.new("UICorner", profile).CornerRadius = UDim.new(0, 12)
    local stroke = Instance.new("UIStroke")
    stroke.Color = CurrentThemeColor
    stroke.Thickness = 2
    stroke.Parent = profile

    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.new(0, 64, 0, 64)
    avatar.Position = UDim2.new(0.5, -32, 0, 14)
    avatar.BackgroundTransparency = 1
    avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(contextTargetId) .. "&w=150&h=150"
    avatar.ZIndex = 151
    avatar.Parent = profile
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 24)
    title.Position = UDim2.new(0, 10, 0, 84)
    title.BackgroundTransparency = 1
    title.Text = contextTargetName
    title.TextColor3 = CurrentThemeColor
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.ZIndex = 151
    title.Parent = profile

    local account = Instance.new("TextLabel")
    account.Size = UDim2.new(1, -20, 0, 42)
    account.Position = UDim2.new(0, 10, 0, 110)
    account.BackgroundTransparency = 1
    account.Text = "Roblox User ID: " .. tostring(contextTargetId)
    account.TextColor3 = Color3.fromRGB(230, 230, 235)
    account.Font = Enum.Font.Gotham
    account.TextSize = 12
    account.TextWrapped = true
    account.ZIndex = 151
    account.Parent = profile

    local function profileButton(label, x, width, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(width, -8, 0, 34)
        b.Position = UDim2.new(x, 4, 1, -44)
        b.BackgroundColor3 = CurrentThemeColor
        b.Text = label
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.ZIndex = 152
        b.Parent = profile
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        b.Activated:Connect(callback)
    end

    profileButton("✉ رسالة خاصة", 0, 0.5, function()
        local id, name = contextTargetId, contextTargetName
        profile:Destroy()
        openPrivateChat(id, name)
    end)
    profileButton("نسخ الحساب", 0.5, 0.5, function()
        if setclipboard then pcall(function() setclipboard(tostring(contextTargetName) .. " | ID: " .. tostring(contextTargetId)) end) end
        profile:Destroy()
    end)

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 28, 0, 26)
    close.Position = UDim2.new(1, -34, 0, 5)
    close.BackgroundTransparency = 1
    close.Text = "×"
    close.TextColor3 = Color3.new(1, 1, 1)
    close.TextSize = 18
    close.ZIndex = 152
    close.Parent = profile
    close.Activated:Connect(function() profile:Destroy() end)
end

CMCopyBtn.Activated:Connect(function()
    local copier = setclipboard or toclipboard
    local copied = false
    if type(copier) == "function" then
        copied = pcall(copier, tostring(contextCopyText or ""))
    end
    ContextMenu.Visible = false
    if copied then
        addMessageToUI(nil, "✓ تم نسخ الرسالة إلى الحافظة.", nil, true)
    else
        addMessageToUI(nil, "هذا المشغل لا يدعم نسخ النصوص (clipboard).", nil, true)
    end
end)
CMProfileBtn.Activated:Connect(function()
    ContextMenu.Visible = false
    showSenderProfile()
end)
CMPrivateBtn.Activated:Connect(function()
    ContextMenu.Visible = false
    if contextTargetId then openPrivateChat(contextTargetId, contextTargetName) end
end)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundTransparency = 1
Header.ZIndex = 3
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.4, 0, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "TAX CHAT "
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 3
Title.Parent = Header

local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(0, 340, 0, 30)
TabContainer.Position = UDim2.new(1, -355, 0, 7)
TabContainer.BackgroundColor3 = SecondaryBG
TabContainer.ZIndex = 3
TabContainer.Parent = Header

local TCInfo = Instance.new("UICorner")
TCInfo.CornerRadius = UDim.new(0,8)
TCInfo.Parent = TabContainer

local ChatTabBtn = Instance.new("TextButton")
ChatTabBtn.Size = UDim2.new(0.2, 0, 1, 0)
ChatTabBtn.BackgroundTransparency = 1
ChatTabBtn.Text = "دردشة"
ChatTabBtn.TextColor3 = CurrentThemeColor
ChatTabBtn.Font = Enum.Font.GothamBold
ChatTabBtn.TextSize = 9
ChatTabBtn.ZIndex = 50
ChatTabBtn.Parent = TabContainer

local PrivateTabBtn = Instance.new("TextButton")
PrivateTabBtn.Size = UDim2.new(0.2, 0, 1, 0)
PrivateTabBtn.Position = UDim2.new(0.2, 0, 0, 0)
PrivateTabBtn.BackgroundTransparency = 1
PrivateTabBtn.Text = "الخاص"
PrivateTabBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
PrivateTabBtn.Font = Enum.Font.GothamBold
PrivateTabBtn.TextSize = 9
PrivateTabBtn.ZIndex = 50
PrivateTabBtn.Parent = TabContainer

local ThemeTabBtn = Instance.new("TextButton")
ThemeTabBtn.Size = UDim2.new(0.2, 0, 1, 0)
ThemeTabBtn.Position = UDim2.new(0.4, 0, 0, 0)
ThemeTabBtn.BackgroundTransparency = 1
ThemeTabBtn.Text = "المظهر"
ThemeTabBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
ThemeTabBtn.Font = Enum.Font.GothamBold
ThemeTabBtn.TextSize = 9
ThemeTabBtn.ZIndex = 50
ThemeTabBtn.Parent = TabContainer

local TopTabBtn = Instance.new("TextButton")
TopTabBtn.Size = UDim2.new(0.2, 0, 1, 0)
TopTabBtn.Position = UDim2.new(0.6, 0, 0, 0)
TopTabBtn.BackgroundTransparency = 1
TopTabBtn.Text = "المطورون"
TopTabBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
TopTabBtn.Font = Enum.Font.GothamBold
TopTabBtn.TextSize = 9
TopTabBtn.ZIndex = 50
TopTabBtn.Parent = TabContainer

local ProfileTabBtn = Instance.new("TextButton")
ProfileTabBtn.Name = "ProfileSettingsTab"
ProfileTabBtn.Size = UDim2.new(0.2, 0, 1, 0)
ProfileTabBtn.Position = UDim2.new(0.8, 0, 0, 0)
ProfileTabBtn.BackgroundTransparency = 1
ProfileTabBtn.Text = "اسمي"
ProfileTabBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
ProfileTabBtn.Font = Enum.Font.GothamBold
ProfileTabBtn.TextSize = 9
ProfileTabBtn.ZIndex = 50
ProfileTabBtn.Parent = TabContainer

local AdminTabBtn
if LocalPlayer.Name == "TOMETO_OFICIAL" or LocalPlayer.Name == "N_apoleon2" or LocalPlayer.Name == "AHDBCBMF" then
    local tabButtons = {ChatTabBtn, PrivateTabBtn, ThemeTabBtn, TopTabBtn, ProfileTabBtn}
    for index, tabButton in ipairs(tabButtons) do
        tabButton.Size = UDim2.new(1/6, 0, 1, 0)
        tabButton.Position = UDim2.new((index-1)/6, 0, 0, 0)
    end
    AdminTabBtn = Instance.new("TextButton")
    AdminTabBtn.Name = "DeveloperAdminTab"
    AdminTabBtn.Size = UDim2.new(1/6, 0, 1, 0)
    AdminTabBtn.Position = UDim2.new(5/6, 0, 0, 0)
    AdminTabBtn.BackgroundTransparency = 1
    AdminTabBtn.Text = "الإدارة"
    AdminTabBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
    AdminTabBtn.Font = Enum.Font.GothamBold
    AdminTabBtn.TextSize = 9
    AdminTabBtn.ZIndex = 50
    AdminTabBtn.Parent = TabContainer
end

--====================================================
-- 5. TAB VIEW FRAMES CONTENT SYSTEM
--====================================================
local ChatContentFrame = Instance.new("Frame", MainFrame)
ChatContentFrame.Size = UDim2.new(1, 0, 1, -45)
ChatContentFrame.Position = UDim2.new(0, 0, 0, 45)
ChatContentFrame.BackgroundTransparency = 1

local ThemeContentFrame = Instance.new("Frame", MainFrame)
ThemeContentFrame.Size = UDim2.new(1, 0, 1, -45)
ThemeContentFrame.Position = UDim2.new(0, 0, 0, 45)
ThemeContentFrame.BackgroundTransparency = 1
ThemeContentFrame.Visible = false

local ThemeDisplay = Instance.new("ScrollingFrame")
ThemeDisplay.Size = UDim2.new(1, -30, 1, -20)
ThemeDisplay.Position = UDim2.new(0, 15, 0, 10)
ThemeDisplay.BackgroundTransparency = 1
ThemeDisplay.CanvasSize = UDim2.new(0, 0, 0, 0)
ThemeDisplay.ScrollBarThickness = 2
ThemeDisplay.ZIndex = 2
ThemeDisplay.Parent = ThemeContentFrame

local ThemeGrid = Instance.new("UIGridLayout")
ThemeGrid.CellSize = UDim2.new(0, 70, 0, 60)
ThemeGrid.CellPadding = UDim2.new(0, 10, 0, 10)
ThemeGrid.Parent = ThemeDisplay

local TopContentFrame = Instance.new("Frame", MainFrame)
TopContentFrame.Size = UDim2.new(1, 0, 1, -45)
TopContentFrame.Position = UDim2.new(0, 0, 0, 45)
TopContentFrame.BackgroundTransparency = 1
TopContentFrame.Visible = false
TopContentFrame.ZIndex = 2

local PrivateContentFrame = Instance.new("Frame", MainFrame)
PrivateContentFrame.Size = UDim2.new(1, 0, 1, -45)
PrivateContentFrame.Position = UDim2.new(0, 0, 0, 45)
PrivateContentFrame.BackgroundTransparency = 1
PrivateContentFrame.Visible = false
PrivateContentFrame.ZIndex = 2

local ProfileContentFrame = Instance.new("Frame", MainFrame)
ProfileContentFrame.Name = "ProfileSettingsContent"
ProfileContentFrame.Size = UDim2.new(1, 0, 1, -45)
ProfileContentFrame.Position = UDim2.new(0, 0, 0, 45)
ProfileContentFrame.BackgroundTransparency = 1
ProfileContentFrame.Visible = false
ProfileContentFrame.ZIndex = 2

local AdminContentFrame
if AdminTabBtn then
    AdminContentFrame = Instance.new("Frame", MainFrame)
    AdminContentFrame.Name = "DeveloperAdminContent"
    AdminContentFrame.Size = UDim2.new(1, 0, 1, -45)
    AdminContentFrame.Position = UDim2.new(0, 0, 0, 45)
    AdminContentFrame.BackgroundTransparency = 1
    AdminContentFrame.Visible = false
    AdminContentFrame.ZIndex = 2
end

local ProfileSettingsTitle = Instance.new("TextLabel")
ProfileSettingsTitle.Size = UDim2.new(1, -24, 0, 28)
ProfileSettingsTitle.Position = UDim2.new(0, 12, 0, 8)
ProfileSettingsTitle.BackgroundTransparency = 1
ProfileSettingsTitle.Text = "🎨 تخصيص اسمك في TAX CHAT"
ProfileSettingsTitle.TextColor3 = CurrentThemeColor
ProfileSettingsTitle.Font = Enum.Font.GothamBold
ProfileSettingsTitle.TextSize = 14
ProfileSettingsTitle.TextXAlignment = Enum.TextXAlignment.Right
ProfileSettingsTitle.ZIndex = 4
ProfileSettingsTitle.Parent = ProfileContentFrame

local ProfileNamePreview = Instance.new("TextLabel")
ProfileNamePreview.Size = UDim2.new(1, -24, 0, 34)
ProfileNamePreview.Position = UDim2.new(0, 12, 0, 40)
ProfileNamePreview.BackgroundColor3 = SecondaryBG
ProfileNamePreview.Text = "🔥  " .. tostring(LocalPlayer.DisplayName or LocalPlayer.Name)
ProfileNamePreview.TextColor3 = Color3.fromRGB(255, 255, 255)
ProfileNamePreview.Font = Enum.Font.GothamBold
ProfileNamePreview.TextSize = 16
ProfileNamePreview.ZIndex = 4
ProfileNamePreview.Parent = ProfileContentFrame
Instance.new("UICorner", ProfileNamePreview).CornerRadius = UDim.new(0, 8)

local ProfileColorHint = Instance.new("TextLabel")
ProfileColorHint.Size = UDim2.new(1, -24, 0, 22)
ProfileColorHint.Position = UDim2.new(0, 12, 0, 82)
ProfileColorHint.BackgroundTransparency = 1
ProfileColorHint.Text = "لون اسمك"
ProfileColorHint.TextColor3 = Color3.fromRGB(220, 220, 230)
ProfileColorHint.Font = Enum.Font.GothamBold
ProfileColorHint.TextSize = 12
ProfileColorHint.TextXAlignment = Enum.TextXAlignment.Right
ProfileColorHint.ZIndex = 4
ProfileColorHint.Parent = ProfileContentFrame

local ProfileColorGrid = Instance.new("Frame")
ProfileColorGrid.Size = UDim2.new(1, -24, 0, 62)
ProfileColorGrid.Position = UDim2.new(0, 12, 0, 106)
ProfileColorGrid.BackgroundTransparency = 1
ProfileColorGrid.ZIndex = 4
ProfileColorGrid.Parent = ProfileContentFrame
local ProfileColorLayout = Instance.new("UIGridLayout")
ProfileColorLayout.CellSize = UDim2.new(0, 42, 0, 25)
ProfileColorLayout.CellPadding = UDim2.new(0, 7, 0, 7)
ProfileColorLayout.Parent = ProfileColorGrid

local ProfileEmojiHint = Instance.new("TextLabel")
ProfileEmojiHint.Size = UDim2.new(1, -24, 0, 22)
ProfileEmojiHint.Position = UDim2.new(0, 12, 0, 208)
ProfileEmojiHint.BackgroundTransparency = 1
ProfileEmojiHint.Text = "اختر إيموجي للبداية أو النهاية (تقدر تختار الاثنين)"
ProfileEmojiHint.TextColor3 = Color3.fromRGB(220, 220, 230)
ProfileEmojiHint.Font = Enum.Font.GothamBold
ProfileEmojiHint.TextSize = 12
ProfileEmojiHint.TextXAlignment = Enum.TextXAlignment.Right
ProfileEmojiHint.ZIndex = 4
ProfileEmojiHint.Parent = ProfileContentFrame

local ProfileEmojiGrid = Instance.new("ScrollingFrame")
ProfileEmojiGrid.Size = UDim2.new(1, -24, 0, 76)
ProfileEmojiGrid.Position = UDim2.new(0, 12, 0, 270)
ProfileEmojiGrid.BackgroundTransparency = 1
ProfileEmojiGrid.BorderSizePixel = 0
ProfileEmojiGrid.ScrollBarThickness = 2
ProfileEmojiGrid.CanvasSize = UDim2.new(0, 0, 0, 0)
ProfileEmojiGrid.AutomaticCanvasSize = Enum.AutomaticSize.Y
ProfileEmojiGrid.ZIndex = 4
ProfileEmojiGrid.Parent = ProfileContentFrame
local ProfileEmojiLayout = Instance.new("UIGridLayout")
ProfileEmojiLayout.CellSize = UDim2.new(0, 38, 0, 27)
ProfileEmojiLayout.CellPadding = UDim2.new(0, 5, 0, 5)
ProfileEmojiLayout.Parent = ProfileEmojiGrid

local SaveProfileBtn = Instance.new("TextButton")
SaveProfileBtn.Size = UDim2.new(1, -24, 0, 36)
SaveProfileBtn.Position = UDim2.new(0, 12, 1, -45)
SaveProfileBtn.BackgroundColor3 = CurrentThemeColor
SaveProfileBtn.Text = "💾 حفظ التخصيص"
SaveProfileBtn.TextColor3 = Color3.new(1, 1, 1)
SaveProfileBtn.Font = Enum.Font.GothamBold
SaveProfileBtn.TextSize = 12
SaveProfileBtn.ZIndex = 5
SaveProfileBtn.Parent = ProfileContentFrame
Instance.new("UICorner", SaveProfileBtn).CornerRadius = UDim.new(0, 8)

local PrivatePlayersDisplay = Instance.new("ScrollingFrame")
PrivatePlayersDisplay.Name = "ActivePrivatePlayers"
PrivatePlayersDisplay.Size = UDim2.new(1, -30, 1, -20)
PrivatePlayersDisplay.Position = UDim2.new(0, 15, 0, 10)
PrivatePlayersDisplay.BackgroundTransparency = 1
PrivatePlayersDisplay.BorderSizePixel = 0
PrivatePlayersDisplay.CanvasSize = UDim2.new(0, 0, 0, 0)
PrivatePlayersDisplay.ScrollBarThickness = 3
PrivatePlayersDisplay.ZIndex = 3
PrivatePlayersDisplay.Parent = PrivateContentFrame

local PrivatePlayersLayout = Instance.new("UIListLayout")
PrivatePlayersLayout.SortOrder = Enum.SortOrder.LayoutOrder
PrivatePlayersLayout.Padding = UDim.new(0, 7)
PrivatePlayersLayout.Parent = PrivatePlayersDisplay

local PrivatePlayersHint = Instance.new("TextLabel")
PrivatePlayersHint.Name = "ActivePlayersHint"
PrivatePlayersHint.Size = UDim2.new(1, 0, 0, 28)
PrivatePlayersHint.BackgroundTransparency = 1
PrivatePlayersHint.Text = "اللاعبون الذين فعّلوا TAX CHAT في هذا السيرفر"
PrivatePlayersHint.TextColor3 = Color3.fromRGB(190, 190, 200)
PrivatePlayersHint.Font = Enum.Font.Gotham
PrivatePlayersHint.TextSize = 11
PrivatePlayersHint.TextXAlignment = Enum.TextXAlignment.Right
PrivatePlayersHint.LayoutOrder = 0
PrivatePlayersHint.ZIndex = 4
PrivatePlayersHint.Parent = PrivatePlayersDisplay

local TopDisplay = Instance.new("ScrollingFrame")
TopDisplay.Size = UDim2.new(1, -30, 1, -20)
TopDisplay.Position = UDim2.new(0, 15, 0, 10)
TopDisplay.BackgroundTransparency = 1
TopDisplay.CanvasSize = UDim2.new(0, 0, 0, 0)
TopDisplay.ScrollBarThickness = 2
TopDisplay.ZIndex = 2
TopDisplay.Parent = TopContentFrame

local TopListLayout = Instance.new("UIListLayout")
TopListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TopListLayout.Padding = UDim.new(0, 6)
TopListLayout.Parent = TopDisplay

local ChatDisplay = Instance.new("ScrollingFrame")
ChatDisplay.Size = UDim2.new(1, -30, 1, -110)
ChatDisplay.Position = UDim2.new(0, 15, 0, 5)
ChatDisplay.BackgroundTransparency = 1
ChatDisplay.CanvasSize = UDim2.new(0, 0, 0, 0)
ChatDisplay.ScrollBarThickness = 2
ChatDisplay.ZIndex = 2
ChatDisplay.Parent = ChatContentFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.Parent = ChatDisplay

local TypingLabel = Instance.new("TextLabel")
TypingLabel.Size = UDim2.new(1, -30, 0, 15)
TypingLabel.Position = UDim2.new(0, 15, 1, -70)
TypingLabel.BackgroundTransparency = 1
TypingLabel.Text = ""
TypingLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
TypingLabel.Font = Enum.Font.Gotham
TypingLabel.TextSize = 11
TypingLabel.TextXAlignment = Enum.TextXAlignment.Left
TypingLabel.ZIndex = 3
TypingLabel.Parent = ChatContentFrame

local StickerPanel = Instance.new("Frame")
StickerPanel.Size = UDim2.new(1, -30, 0, 180)
StickerPanel.Position = UDim2.new(0, 15, 1, 10)
StickerPanel.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
StickerPanel.Visible = false
StickerPanel.ClipsDescendants = true
StickerPanel.ZIndex = 10
StickerPanel.Parent = ChatContentFrame

local SPCorn = Instance.new("UICorner")
SPCorn.CornerRadius = UDim.new(0, 10)
SPCorn.Parent = StickerPanel

local SPStroke = Instance.new("UIStroke")
SPStroke.Thickness = 1.5
SPStroke.Color = CurrentThemeColor
SPStroke.Parent = StickerPanel
table.insert(ThemeObjects.Strokes, SPStroke)

local PanelHeaderTitle = Instance.new("TextLabel")
PanelHeaderTitle.Size = UDim2.new(1, 0, 0, 28)
PanelHeaderTitle.BackgroundTransparency = 1
PanelHeaderTitle.Text = "مكتبة الملصقات"
PanelHeaderTitle.Font = Enum.Font.GothamBold
PanelHeaderTitle.TextColor3 = Color3.fromRGB(180, 180, 190)
PanelHeaderTitle.TextSize = 11
PanelHeaderTitle.ZIndex = 11
PanelHeaderTitle.Parent = StickerPanel

local StickerScroller = Instance.new("ScrollingFrame")
StickerScroller.Size = UDim2.new(1, -10, 1, -32)
StickerScroller.Position = UDim2.new(0, 5, 0, 28)
StickerScroller.BackgroundTransparency = 1
StickerScroller.CanvasSize = UDim2.new(0, 0, 0, 0)
StickerScroller.ScrollBarThickness = 4
StickerScroller.ZIndex = 11
StickerScroller.Parent = StickerPanel

local StickerLayout = Instance.new("UIGridLayout")
StickerLayout.CellSize = UDim2.new(0, 85, 0, 85)
StickerLayout.CellPadding = UDim2.new(0, 15, 0, 15)
StickerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
StickerLayout.SortOrder = Enum.SortOrder.LayoutOrder
StickerLayout.Parent = StickerScroller

local InputBar = Instance.new("Frame")
InputBar.Size = UDim2.new(1, -30, 0, 42)
InputBar.Position = UDim2.new(0, 15, 1, -52)
InputBar.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
InputBar.ZIndex = 3
InputBar.Parent = ChatContentFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 20)
InputCorner.Parent = InputBar

local InputStroke = Instance.new("UIStroke")
InputStroke.Thickness = 1.5
InputStroke.Color = CurrentThemeColor
InputStroke.Parent = InputBar
table.insert(ThemeObjects.Strokes, InputStroke)

local ImageMenuBtn = Instance.new("TextButton")
ImageMenuBtn.Size = UDim2.new(0, 32, 0, 32)
ImageMenuBtn.Position = UDim2.new(0, 6, 0, 5)
ImageMenuBtn.BackgroundTransparency = 1
ImageMenuBtn.Text = "📁"
ImageMenuBtn.TextSize = 16
ImageMenuBtn.ZIndex = 50
ImageMenuBtn.Parent = InputBar

local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(1, -150, 1, 0)
TextBox.Position = UDim2.new(0, 45, 0, 0)
TextBox.BackgroundTransparency = 1
TextBox.PlaceholderText = "اكتب رسالتك هنا... (/help للمساعدة)"
TextBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
TextBox.Text = ""
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.Font = Enum.Font.Gotham
TextBox.TextSize = 13
TextBox.TextXAlignment = Enum.TextXAlignment.Left
TextBox.ZIndex = 3
TextBox.Parent = InputBar

local SendBtn = Instance.new("TextButton")
SendBtn.Size = UDim2.new(0, 32, 0, 32)
SendBtn.Position = UDim2.new(1, -38, 0, 5)
SendBtn.BackgroundColor3 = CurrentThemeColor
SendBtn.Text = "↑"
SendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SendBtn.Font = Enum.Font.GothamBold
SendBtn.TextSize = 16
SendBtn.ZIndex = 50
SendBtn.Parent = InputBar

local SendCorner = Instance.new("UICorner")
SendCorner.CornerRadius = UDim.new(1, 0)
SendCorner.Parent = SendBtn
table.insert(ThemeObjects.Backgrounds, SendBtn)

local sendSecretMessage

-- Shared audio-message picker. Selecting a sound sends its ID as a chat message;
-- every client running this updated script renders a playable audio bubble.
local AudioMenuBtn = Instance.new("TextButton")
AudioMenuBtn.Name = "AudioMessageButton"
AudioMenuBtn.Size = UDim2.new(0, 30, 0, 30)
AudioMenuBtn.Position = UDim2.new(0, 42, 0, 6)
AudioMenuBtn.BackgroundTransparency = 1
AudioMenuBtn.Text = "♫"
AudioMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AudioMenuBtn.TextSize = 19
AudioMenuBtn.ZIndex = 50
AudioMenuBtn.Parent = InputBar
TextBox.Position = UDim2.new(0, 78, 0, 0)
TextBox.Size = UDim2.new(1, -183, 1, 0)

local AudioPicker = Instance.new("Frame")
AudioPicker.Name = "TAXAudioPicker"
AudioPicker.Size = UDim2.new(0, 245, 0, 220)
AudioPicker.Position = UDim2.new(0, 15, 1, -278)
AudioPicker.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
AudioPicker.BorderSizePixel = 0
AudioPicker.Visible = false
AudioPicker.ZIndex = 30
AudioPicker.Parent = ChatContentFrame
Instance.new("UICorner", AudioPicker).CornerRadius = UDim.new(0, 10)
local AudioPickerStroke = Instance.new("UIStroke")
AudioPickerStroke.Color = CurrentThemeColor
AudioPickerStroke.Thickness = 1.3
AudioPickerStroke.Parent = AudioPicker

local AudioPickerTitle = Instance.new("TextLabel")
AudioPickerTitle.Size = UDim2.new(1, -12, 0, 28)
AudioPickerTitle.Position = UDim2.new(0, 6, 0, 3)
AudioPickerTitle.BackgroundTransparency = 1
AudioPickerTitle.Text = "اختر صوتاً لإرساله في الشات"
AudioPickerTitle.TextColor3 = Color3.fromRGB(245, 220, 255)
AudioPickerTitle.Font = Enum.Font.GothamBold
AudioPickerTitle.TextSize = 12
AudioPickerTitle.ZIndex = 31
AudioPickerTitle.Parent = AudioPicker

local AudioList = Instance.new("ScrollingFrame")
AudioList.Size = UDim2.new(1, -12, 1, -38)
AudioList.Position = UDim2.new(0, 6, 0, 34)
AudioList.BackgroundTransparency = 1
AudioList.BorderSizePixel = 0
AudioList.ScrollBarThickness = 3
AudioList.AutomaticCanvasSize = Enum.AutomaticSize.Y
AudioList.CanvasSize = UDim2.new(0, 0, 0, 0)
AudioList.ZIndex = 31
AudioList.Parent = AudioPicker
local AudioListLayout = Instance.new("UIListLayout")
AudioListLayout.Padding = UDim.new(0, 5)
AudioListLayout.SortOrder = Enum.SortOrder.LayoutOrder
AudioListLayout.Parent = AudioList

local TAX_AUDIO_SOUNDS = {
    {Name = "مادا تريد أيها العبد", Id = "136789813621839"},
    {Name = "سيد مالك", Id = "136567226775990"},
    {Name = "سيكس سيفن", Id = "103561309094892"},
    {Name = "رياكشن أبو عيير يا مجنون", Id = "72631772042241"},
    {Name = "يا كذاب", Id = "7173348285"},
    {Name = "لحومي - 999 - القرد", Id = "13194565505360"},
    {Name = "تعالي عند دادي", Id = "136852664458926"},
    {Name = "رياكشن محسن مضحك", Id = "99663240898044"},
    {Name = "رياكشن محسن مضحك 2", Id = "118601190028891"},
    {Name = "أغنية طرب", Id = "131070552720374"},
    {Name = "دبكة", Id = "90060098919854"},
    {Name = "أغنية إسلامية", Id = "113052183515304"},
    {Name = "أمي يا ورداً في الدار", Id = "122268584750241"},
    {Name = "أحمر أخضر أصفر", Id = "90390662535933"},
    {Name = "GET OUT", Id = "99796748877356"},
    {Name = "صوت مهرج", Id = "108896377576102"},
    {Name = "صوت قرد", Id = "7196237097"},
    {Name = "دجاجة تصرخ", Id = "117909139728666"},
    {Name = "ضحكة شريرة", Id = "91169856615626"},
    {Name = "ميمز عراقي", Id = "104478883440821"},
    {Name = "عندكو شامبو", Id = "113979649468645"},
}
for index, audioInfo in ipairs(TAX_AUDIO_SOUNDS) do
    local pick = Instance.new("TextButton")
    pick.Name = "AudioPick_" .. tostring(index)
    pick.Size = UDim2.new(1, -4, 0, 29)
    pick.BackgroundColor3 = Color3.fromRGB(38, 35, 47)
    pick.BorderSizePixel = 0
    pick.Text = "♫  " .. audioInfo.Name
    pick.TextColor3 = Color3.fromRGB(255, 255, 255)
    pick.Font = Enum.Font.Gotham
    pick.TextSize = 11
    pick.ZIndex = 32
    pick.Parent = AudioList
    Instance.new("UICorner", pick).CornerRadius = UDim.new(0, 6)
    pick.Activated:Connect(function()
        AudioPicker.Visible = false
        sendSecretMessage("TAXAUDIO|" .. audioInfo.Id .. "|" .. audioInfo.Name)
    end)
end
AudioMenuBtn.Activated:Connect(function()
    AudioPicker.Visible = not AudioPicker.Visible
    StickerPanel.Visible = false
end)

local ProfileOverlay = Instance.new("Frame")
ProfileOverlay.Size = UDim2.new(0, 260, 0, 180)
ProfileOverlay.Position = UDim2.new(0.5, -130, 0.5, -90)
ProfileOverlay.BackgroundColor3 = SecondaryBG
ProfileOverlay.ZIndex = 10
ProfileOverlay.Visible = false
ProfileOverlay.Parent = MainFrame

local POCorner = Instance.new("UICorner")
POCorner.CornerRadius = UDim.new(0,12)
POCorner.Parent = ProfileOverlay

local POStroke = Instance.new("UIStroke")
POStroke.Thickness = 2
POStroke.Color = CurrentThemeColor
POStroke.Parent = ProfileOverlay
table.insert(ThemeObjects.Strokes, ProfileOverlay)

local ProPic = Instance.new("ImageLabel")
ProPic.Size = UDim2.new(0, 50, 0, 50)
ProPic.Position = UDim2.new(0, 15, 0, 15)
ProPic.BackgroundColor3 = DarkBG
ProPic.ZIndex = 11
ProPic.Parent = ProfileOverlay

local ProPicCorner = Instance.new("UICorner")
ProPicCorner.CornerRadius = UDim.new(1,0)
ProPicCorner.Parent = ProPic

local ProName = Instance.new("TextLabel")
ProName.Size = UDim2.new(1, -85, 0, 25)
ProName.Position = UDim2.new(0, 75, 0, 15)
ProName.BackgroundTransparency = 1
ProName.Font = Enum.Font.GothamBold
ProName.TextSize = 14
ProName.TextColor3 = Color3.fromRGB(255,255,255)
ProName.TextXAlignment = Enum.TextXAlignment.Left
ProName.ZIndex = 11
ProName.Parent = ProfileOverlay

local FollowCountLabel = Instance.new("TextLabel")
FollowCountLabel.Size = UDim2.new(1, -20, 0, 20)
FollowCountLabel.Position = UDim2.new(0, 15, 0, 75)
FollowCountLabel.BackgroundTransparency = 1
FollowCountLabel.Font = Enum.Font.GothamMedium
FollowCountLabel.TextSize = 12
FollowCountLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
FollowCountLabel.TextXAlignment = Enum.TextXAlignment.Left
FollowCountLabel.ZIndex = 11
local ProFollowCountLabel = FollowCountLabel
FollowCountLabel.Parent = ProfileOverlay

local FollowActionBtn = Instance.new("TextButton")
FollowActionBtn.Size = UDim2.new(1, -30, 0, 35)
FollowActionBtn.Position = UDim2.new(0, 15, 1, -50)
FollowActionBtn.BackgroundColor3 = CurrentThemeColor
FollowActionBtn.Text = "متابعة اللاعب"
FollowActionBtn.TextColor3 = Color3.fromRGB(255,255,255)
FollowActionBtn.Font = Enum.Font.GothamBold
FollowActionBtn.TextSize = 13
FollowActionBtn.ZIndex = 50
FollowActionBtn.Parent = ProfileOverlay

local FABCorner = Instance.new("UICorner")
FABCorner.CornerRadius = UDim.new(0,8)
FABCorner.Parent = FollowActionBtn
table.insert(ThemeObjects.Backgrounds, FollowActionBtn)

local CloseProBtn = Instance.new("TextButton")
CloseProBtn.Size = UDim2.new(0, 20, 0, 20)
CloseProBtn.Position = UDim2.new(1, -25, 0, 10)
CloseProBtn.BackgroundTransparency = 1
CloseProBtn.Text = "✕"
CloseProBtn.TextColor3 = Color3.fromRGB(150,150,160)
CloseProBtn.Font = Enum.Font.GothamBold
CloseProBtn.TextSize = 14
CloseProBtn.ZIndex = 50
CloseProBtn.Parent = ProfileOverlay

CloseProBtn.Activated:Connect(function()
    ProfileOverlay.Visible = false
end)

--====================================================
-- 6. CORE UTILITIES & REALTIME RENDERER
--====================================================
local function createOverheadBubble(player, text)
    if not player or not player.Character then return end
    local head = player.Character:FindFirstChild("Head")
    if not head then return end

    local oldBubble = head:FindFirstChild("RechatOverhead")
    if oldBubble then oldBubble:Destroy() end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "RechatOverhead"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = false
    billboard.ResetOnSpawn = false
    billboard.Parent = head

    local background = Instance.new("Frame")
    background.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    background.BackgroundTransparency = 0.1
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BorderSizePixel = 0
    background.Parent = billboard

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = background

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -10, 1, 0)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(0, 0, 0)
    label.TextWrapped = true
    label.Text = (string.find(text, "roblox.com/asset") or string.find(text, "rbxassetid://") or string.find(text, "rbxthumb://")) and "[أرسل ملصقاً أو صورة]" or text
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Parent = background

    task.defer(function()
        if label.Parent then
            billboard.Size = UDim2.new(0, 200, 0, math.clamp(label.TextBounds.Y + 16, 36, 80))
        end
    end)

    task.delay(5, function()
        if billboard and billboard.Parent then billboard:Destroy() end
    end)
end

local function assignMessageClickMenu(uiObject, textToCopy, targetId, targetName)
    local isAssetMedia = string.find(textToCopy, "roblox.com/asset") ~= nil or string.find(textToCopy, "rbxassetid://") ~= nil or string.find(textToCopy, "rbxthumb://") ~= nil
    uiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            contextCopyText = tostring(textToCopy or "")
            contextTargetId = targetId and tonumber(targetId) or nil
            contextTargetName = tostring(targetName or "مستخدم")
            CMCopyBtn.Text = isAssetMedia and "نسخ الرابط" or "نسخ الرسالة"
            CMPrivateBtn.Visible = contextTargetId ~= nil and contextTargetId ~= LocalPlayer.UserId
            CMProfileBtn.Visible = contextTargetId ~= nil
            ContextMenu.Size = UDim2.new(0, 158, 0, contextTargetId and 102 or 34)
            ContextMenu.Position = UDim2.new(0, math.clamp(input.Position.X, 0, math.max(0, ScreenGui.AbsoluteSize.X - 166)), 0, math.clamp(input.Position.Y, 0, math.max(0, ScreenGui.AbsoluteSize.Y - 110)))
            ContextMenu.Visible = true
        end
    end)
end

local function sendNotification(senderName, text, userId)
    if NotifGui:FindFirstChild("CurrentNotif") then
        NotifGui.CurrentNotif:Destroy()
    end
    
    local NotifGroup = Instance.new("CanvasGroup")
    NotifGroup.Name = "CurrentNotif"
    NotifGroup.Size = UDim2.new(0, 270, 0, 65)
    NotifGroup.Position = UDim2.new(0, -300, 1, -100)
    NotifGroup.BackgroundColor3 = DarkBG
    NotifGroup.GroupTransparency = 1
    NotifGroup.Parent = NotifGui
    
    local NCorner = Instance.new("UICorner")
    NCorner.CornerRadius = UDim.new(0, 12)
    NCorner.Parent = NotifGroup
    
    local NStroke = Instance.new("UIStroke")
    NStroke.Thickness = 2
    NStroke.Color = CurrentThemeColor
    NStroke.Parent = NotifGroup
    
    local NAvatar = Instance.new("ImageLabel")
    NAvatar.Size = UDim2.new(0, 44, 0, 44)
    NAvatar.Position = UDim2.new(0, 12, 0.5, -22)
    NAvatar.BackgroundColor3 = SecondaryBG
    NAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId or 0) .. "&w=48&h=48"
    NAvatar.ImageColor3 = Color3.fromRGB(255, 255, 255)
    NAvatar.Parent = NotifGroup
    
    local NACorner = Instance.new("UICorner")
    NACorner.CornerRadius = UDim.new(1, 0)
    NACorner.Parent = NAvatar
    
    local NName = Instance.new("TextLabel")
    NName.Size = UDim2.new(1, -75, 0, 18)
    NName.Position = UDim2.new(0, 65, 0, 12)
    NName.BackgroundTransparency = 1
    NName.Text = senderName or "مستخدم عام"
    NName.TextColor3 = CurrentThemeColor
    NName.Font = Enum.Font.GothamBold
    NName.TextSize = 13
    NName.TextXAlignment = Enum.TextXAlignment.Left
    NName.Parent = NotifGroup
    
    local NText = Instance.new("TextLabel")
    NText.Size = UDim2.new(1, -75, 0, 25)
    NText.Position = UDim2.new(0, 65, 0, 28)
    NText.BackgroundTransparency = 1
    
    local parsedPreviewText = text or ""
    if string.find(parsedPreviewText, "roblox.com/asset") or string.find(parsedPreviewText, "rbxassetid://") or string.find(parsedPreviewText, "rbxthumb://") then
        parsedPreviewText = "أرسل ملصقاً"
    else
        parsedPreviewText = "الرسالة: " .. parsedPreviewText
    end
    
    if #parsedPreviewText > 28 then
        parsedPreviewText = string.sub(parsedPreviewText, 1, 25) .. "..."
    end
    NText.Text = parsedPreviewText
    NText.TextColor3 = Color3.fromRGB(255, 255, 255)
    NText.Font = Enum.Font.Gotham
    NText.TextSize = 11
    NText.TextXAlignment = Enum.TextXAlignment.Left
    NText.TextWrapped = true
    NText.Parent = NotifGroup
    
    local Sound = Instance.new("Sound")
    Sound.SoundId = NOTIFICATION_SOUND_ID
    Sound.Volume = 1
    Sound.Parent = NotifGroup
    Sound:Play()
    
    TweenService:Create(NotifGroup, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {GroupTransparency = 0, Position = UDim2.new(0, 15, 1, -100)}):Play()
    
    task.delay(4, function()
        if NotifGroup and NotifGroup.Parent then
            local fadeOut = TweenService:Create(NotifGroup, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {GroupTransparency = 1, Position = UDim2.new(0, -300, 1, -100)})
            fadeOut:Play()
            fadeOut.Completed:Connect(function()
                NotifGroup:Destroy()
            end)
        end
    end)
end

-- NEW FIREBASE URLS INTEGRATED
local FirebaseURL = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/SecretChat.json"

-- User-selected display styling (stored separately so it syncs to every TAX CHAT user).
local ProfileBaseURL = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/SecretProfiles/"
local ProfileCache = {}
local MyProfileStyle = {NameColor = "#FF1493", Emoji = "🔥", EmojiPosition = "Start", EmojiStart = "🔥", EmojiEnd = "", Rainbow = false}
local selectedEmojiSlot = "Start"
local selectedProfileColor = MyProfileStyle.NameColor
local selectedProfileEmoji = MyProfileStyle.Emoji
local ProfileStyleLoading = {}
local AllowedProfileEmojis = {
    ["🔥"] = true, ["😎"] = true, ["💀"] = true, ["❤️"] = true, ["👑"] = true,
    ["⚡"] = true, ["🌙"] = true, ["🐉"] = true, ["🥶"] = true, ["✨"] = true,
    ["🖤"] = true, ["🎮"] = true, ["🦋"] = true, ["🚀"] = true, ["🌸"] = true,
    ["🎀"] = true, ["🩷"] = true, ["🪽"] = true, ["🌷"] = true, ["🧸"] = true,
    ["🐰"] = true, ["💗"] = true, ["🪄"] = true, ["💎"] = true, ["🪷"] = true,
    ["🐾"] = true, ["🍓"] = true, ["🫧"] = true, ["🦢"] = true, ["🌺"] = true
}

local function validProfileColor(value)
    return type(value) == "string" and value:match("^#%x%x%x%x%x%x$") ~= nil
end

local function fetchProfileStyle(userId)
    local key = tostring(userId or "")
    if key == "" or ProfileCache[key] or ProfileStyleLoading[key] then return end
    ProfileStyleLoading[key] = true
    task.spawn(function()
        local ok, response = pcall(function()
            return request_func({Url = ProfileBaseURL .. key .. ".json", Method = "GET", Headers = {["Content-Type"] = "application/json"}})
        end)
        if ok and response and response.StatusCode and response.StatusCode >= 200 and response.StatusCode < 300 then
            local decodedOk, data = pcall(function() return HttpService:JSONDecode(response.Body or "null") end)
            if decodedOk and type(data) == "table" then
                ProfileCache[key] = {
                    NameColor = validProfileColor(data.NameColor) and string.upper(data.NameColor) or nil,
                    Emoji = type(data.Emoji) == "string" and AllowedProfileEmojis[data.Emoji] and data.Emoji or "",
                    EmojiPosition = data.EmojiPosition == "End" and "End" or "Start",
                    EmojiStart = (type(data.EmojiStart) == "string" and (data.EmojiStart == "" or AllowedProfileEmojis[data.EmojiStart]) and data.EmojiStart)
                        or ((data.EmojiPosition ~= "End" and type(data.Emoji) == "string" and AllowedProfileEmojis[data.Emoji]) and data.Emoji or ""),
                    EmojiEnd = (type(data.EmojiEnd) == "string" and (data.EmojiEnd == "" or AllowedProfileEmojis[data.EmojiEnd]) and data.EmojiEnd)
                        or ((data.EmojiPosition == "End" and type(data.Emoji) == "string" and AllowedProfileEmojis[data.Emoji]) and data.Emoji or ""),
                    Rainbow = data.Rainbow == true
                }
            else
                ProfileCache[key] = {NameColor = nil, Emoji = "", EmojiPosition = "Start", EmojiStart = "", EmojiEnd = ""}
            end
        else
            ProfileCache[key] = {NameColor = nil, Emoji = "", EmojiPosition = "Start", EmojiStart = "", EmojiEnd = ""}
        end
        ProfileStyleLoading[key] = nil
    end)
end

task.spawn(function()
    fetchProfileStyle(LocalPlayer.UserId)
    local started = os.clock()
    while ProfileStyleLoading[tostring(LocalPlayer.UserId)] and os.clock() - started < 8 do task.wait(0.1) end
    local loaded = ProfileCache[tostring(LocalPlayer.UserId)]
    if loaded then
        MyProfileStyle.NameColor = loaded.NameColor or MyProfileStyle.NameColor
        MyProfileStyle.Emoji = loaded.Emoji or ""
        MyProfileStyle.EmojiPosition = loaded.EmojiPosition or "Start"
        MyProfileStyle.EmojiStart = loaded.EmojiStart or (loaded.EmojiPosition == "End" and "" or loaded.Emoji or "")
        MyProfileStyle.EmojiEnd = loaded.EmojiEnd or (loaded.EmojiPosition == "End" and loaded.Emoji or "")
        MyProfileStyle.Rainbow = loaded.Rainbow == true
        selectedProfileColor = MyProfileStyle.NameColor
        selectedProfileEmoji = MyProfileStyle.Emoji
    end
end)

local function saveMyProfileStyle()
    local payload = HttpService:JSONEncode(MyProfileStyle)
    local ok, response = pcall(function()
        return request_func({
            Url = ProfileBaseURL .. tostring(LocalPlayer.UserId) .. ".json",
            Method = "PUT",
            Headers = {["Content-Type"] = "application/json"},
            Body = payload
        })
    end)
    if ok and response and ((response.StatusCode and response.StatusCode >= 200 and response.StatusCode < 300) or response.Success == true) then
        ProfileCache[tostring(LocalPlayer.UserId)] = {
            NameColor = MyProfileStyle.NameColor,
            Emoji = MyProfileStyle.Emoji,
            EmojiPosition = MyProfileStyle.EmojiPosition or "Start",
            EmojiStart = MyProfileStyle.EmojiStart or "",
            EmojiEnd = MyProfileStyle.EmojiEnd or "",
            Rainbow = MyProfileStyle.Rainbow == true
        }
        return true
    end
    return false
end
local FirebaseTypingURL = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/SecretTyping.json"
local FirebaseModerationURL = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/SecretChatModeration.json"
local FirebasePresenceURL = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/SecretChatPresence.json"
local FirebaseGameCommandsURL = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/Commands.json"
local LocalChatSessionToken = HttpService:GenerateGUID(false)
local ModerationCache = {}
local PresenceCache = {}

-- صلاحيات الإدارة محصورة بهذه الحسابات داخل واجهة السكربت.
local DeveloperUsers = {
    ["TOMETO_OFICIAL"] = "مطور 1 — TOMETO",
    ["N_apoleon2"] = "مطور سكربت 2 — GERO",
    ["AHDBCBMF"] = "مطور سكربت 3 — ESKANOR"
}

local function isDeveloper()
    return DeveloperUsers[LocalPlayer.Name] ~= nil
end

-- لوحة التحكم العليا لا تظهر إلا لصاحب السكربت.
local function isOwner()
    return LocalPlayer.Name == "TOMETO_OFICIAL"
end

local function moderationApplies(record, sessionToken)
    return type(record) == "table"
        and tostring(record.SessionToken or "") == tostring(sessionToken or "")
        and (record.Action == "MUTE" or record.Action == "KICK")
end

local function isCurrentUserBlocked()
    local record = ModerationCache[tostring(LocalPlayer.UserId)]
    return moderationApplies(record, LocalChatSessionToken), record and record.Action
end

local function isCurrentUserFrozen()
    local record = ModerationCache[tostring(LocalPlayer.UserId)]
    return type(record) == "table"
        and tostring(record.SessionToken or "") == tostring(LocalChatSessionToken or "")
        and record.Action == "FREEZE"
end

function addMessageToUI(sender, text, userId, isSystem, username, messageId)
    -- Deduplicate every Firebase message, including system/join notices.
    -- System messages without a Firebase ID (local warnings) remain unaffected.
    if messageId then
        messageId = tostring(messageId)
        if renderedMessageIds[messageId] then
            return false
        end
        renderedMessageIds[messageId] = true
    end

    local MsgFrame = Instance.new("Frame")
    MsgFrame.Size = UDim2.new(1, 0, 0, 0)
    MsgFrame.AutomaticSize = Enum.AutomaticSize.Y
    MsgFrame.BackgroundTransparency = 1
    MsgFrame.Active = true
    MsgFrame.ZIndex = 2
    MsgFrame.Parent = ChatDisplay
    
    local Padding = Instance.new("UIPadding")
    Padding.PaddingLeft = UDim.new(0, 35)
    Padding.Parent = MsgFrame
    
    local UIScale = Instance.new("UIScale")
    UIScale.Scale = 0.3
    UIScale.Parent = MsgFrame
    TweenService:Create(UIScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    
    if userId and not isSystem then
        local MiniAvatar = Instance.new("ImageLabel")
        MiniAvatar.Size = UDim2.new(0, 24, 0, 24)
        MiniAvatar.Position = UDim2.new(0, -30, 0, 2)
        MiniAvatar.BackgroundColor3 = SecondaryBG
        MiniAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=48&h=48"
        MiniAvatar.ImageColor3 = Color3.fromRGB(255, 255, 255)
        MiniAvatar.ZIndex = 2
        MiniAvatar.Parent = MsgFrame
        
        local MACorner = Instance.new("UICorner")
        MACorner.CornerRadius = UDim.new(1,0)
        MACorner.Parent = MiniAvatar
        
        local matchPlr = Players:GetPlayerByUserId(userId)
        if matchPlr then 
            createOverheadBubble(matchPlr, text)
        end
    end
    
    local audioId, audioName = tostring(text):match("^TAXAUDIO|(%d+)|(.+)$")
    local isAudioMessage = audioId ~= nil
    local isImageMessage = string.find(text, "roblox.com/asset") ~= nil or string.find(text, "rbxassetid://") ~= nil or string.find(text, "rbxthumb://") ~= nil
    -- Single click opens message actions (copy / private), no long press required.
    assignMessageClickMenu(MsgFrame, text, (not isSystem) and userId or nil, username or sender)
    
    if isSystem then
        Padding.PaddingLeft = UDim.new(0, 10)
        MsgFrame.BackgroundColor3 = Color3.fromRGB(45, 20, 35)
        MsgFrame.BackgroundTransparency = 0.5
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0,6)
        c.Parent = MsgFrame
        
        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(1, 0, 1, 0)
        Label.AutomaticSize = Enum.AutomaticSize.Y
        Label.BackgroundTransparency = 1
        Label.TextSize = 13
        Label.Font = Enum.Font.GothamMedium
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.TextWrapped = true
        Label.RichText = true
        Label.ZIndex = 2
        Label.Parent = MsgFrame
        Label.TextColor3 = CurrentThemeColor
        table.insert(ThemeObjects.Texts, Label)
        Label.Text = "⚡ <b>[النظام] :</b> " .. text
    else
        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(1, 0, 0, 16)
        Label.BackgroundTransparency = 1
        Label.TextSize = 13
        Label.Font = Enum.Font.GothamMedium
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.RichText = true
        Label.ZIndex = 2
        Label.Parent = MsgFrame

        local nameHex = getUserColor(userId, sender)
        if userId then
            fetchProfileStyle(userId)
            local savedStyle = ProfileCache[tostring(userId)]
            if savedStyle and validProfileColor(savedStyle.NameColor) then
                nameHex = savedStyle.NameColor
            end
        end
        local actualUsername = username
        if (not actualUsername or actualUsername == "") and userId then
            local onlinePlayer = Players:GetPlayerByUserId(tonumber(userId) or userId)
            if onlinePlayer then
                actualUsername = onlinePlayer.Name
            end
        end
        local developerTitle = actualUsername and DeveloperUsers[actualUsername]

        local function updateSenderName()
            local savedStyle = userId and ProfileCache[tostring(userId)] or nil
            local legacyEmoji = savedStyle and savedStyle.Emoji or ""
            local legacyPosition = savedStyle and savedStyle.EmojiPosition or "Start"
            local emojiStart = savedStyle and savedStyle.EmojiStart
            local emojiEnd = savedStyle and savedStyle.EmojiEnd
            if emojiStart == nil then emojiStart = legacyPosition == "End" and "" or legacyEmoji end
            if emojiEnd == nil then emojiEnd = legacyPosition == "End" and legacyEmoji or "" end
            local emojiPrefix = (emojiStart ~= "" and emojiStart ~= nil) and (emojiStart .. " ") or ""
            local emojiSuffix = (emojiEnd ~= "" and emojiEnd ~= nil) and (" " .. emojiEnd) or ""
            local color = (savedStyle and validProfileColor(savedStyle.NameColor)) and savedStyle.NameColor or nameHex
            if savedStyle and savedStyle.Rainbow then
                local hue = (os.clock() * 0.22) % 1
                local rainbow = Color3.fromHSV(hue, 1, 1)
                color = string.format("#%02X%02X%02X", math.floor(rainbow.R * 255), math.floor(rainbow.G * 255), math.floor(rainbow.B * 255))
            end
            if developerTitle then
                Label.Text = '<font color="#FFD700"><b>【 ' .. developerTitle .. ' 】</b></font> <font color="' .. color .. '"><b>' .. emojiPrefix .. sender .. emojiSuffix .. '</b></font>:'
            else
                Label.Text = '<font color="' .. color .. '"><b>' .. emojiPrefix .. sender .. emojiSuffix .. '</b></font>:'
            end
        end
        updateSenderName()
        if userId then
            task.spawn(function()
                while Label and Label.Parent do
                    local style = ProfileCache[tostring(userId)]
                    if style and style.Rainbow then updateSenderName() end
                    task.wait(0.12)
                end
            end)
        end
        if userId and ProfileStyleLoading[tostring(userId)] then
            task.spawn(function()
                local started = os.clock()
                while ProfileStyleLoading[tostring(userId)] and os.clock() - started < 5 do task.wait(0.1) end
                if Label and Label.Parent then updateSenderName() end
            end)
        end
        
        if isAudioMessage then
            local AudioBubble = Instance.new("TextButton")
            AudioBubble.Name = "SharedAudioMessage"
            AudioBubble.Size = UDim2.new(0, 220, 0, 38)
            AudioBubble.Position = UDim2.new(0, 0, 0, 20)
            AudioBubble.BackgroundColor3 = Color3.fromRGB(42, 34, 54)
            AudioBubble.BorderSizePixel = 0
            AudioBubble.Text = "▶  " .. audioName
            AudioBubble.TextColor3 = Color3.fromRGB(255, 255, 255)
            AudioBubble.Font = Enum.Font.GothamMedium
            AudioBubble.TextSize = 12
            AudioBubble.ZIndex = 3
            AudioBubble.Parent = MsgFrame
            Instance.new("UICorner", AudioBubble).CornerRadius = UDim.new(0, 9)
            local audioPlaying = false
            local audioObject = nil
            AudioBubble.Activated:Connect(function()
                if audioPlaying then
                    if audioObject then audioObject:Stop(); audioObject:Destroy(); audioObject = nil end
                    audioPlaying = false
                    AudioBubble.Text = "▶  " .. audioName
                    return
                end
                local sound = Instance.new("Sound")
                sound.Name = "TAXSharedChatAudio"
                sound.SoundId = "rbxassetid://" .. audioId
                sound.Volume = 0.8
                sound.Parent = SoundService
                audioObject = sound
                audioPlaying = true
                AudioBubble.Text = "■  " .. audioName
                local ok = pcall(function() sound:Play() end)
                if not ok then
                    audioPlaying = false
                    AudioBubble.Text = "تعذر تشغيل الصوت"
                    sound:Destroy()
                    audioObject = nil
                    return
                end
                sound.Ended:Connect(function()
                    audioPlaying = false
                    AudioBubble.Text = "▶  " .. audioName
                    if audioObject == sound then audioObject = nil end
                    sound:Destroy()
                end)
            end)
            local Spacer = Instance.new("Frame")
            Spacer.Size = UDim2.new(1, 0, 0, 62)
            Spacer.BackgroundTransparency = 1
            Spacer.Parent = MsgFrame
        elseif isImageMessage then
            local SharedImg = Instance.new("ImageLabel")
            SharedImg.Size = UDim2.new(0, 110, 0, 110)
            SharedImg.Position = UDim2.new(0, 0, 0, 20)
            SharedImg.BackgroundColor3 = SecondaryBG
            SharedImg.Image = text
            SharedImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
            SharedImg.ScaleType = Enum.ScaleType.Fit
            SharedImg.ZIndex = 2
            SharedImg.Parent = MsgFrame
            
            local SICorn = Instance.new("UICorner")
            SICorn.CornerRadius = UDim.new(0, 8)
            SICorn.Parent = SharedImg
            
            local Spacer = Instance.new("Frame")
            Spacer.Size = UDim2.new(1,0,0,135)
            Spacer.BackgroundTransparency = 1
            Spacer.Parent = MsgFrame
        else
            local TextBlock = Instance.new("TextLabel")
            TextBlock.Size = UDim2.new(1, 0, 0, 0)
            TextBlock.Position = UDim2.new(0,0,0,20)
            TextBlock.AutomaticSize = Enum.AutomaticSize.Y
            TextBlock.BackgroundTransparency = 1
            TextBlock.TextSize = 13
            TextBlock.Font = Enum.Font.Gotham
            TextBlock.TextColor3 = Color3.fromRGB(255,255,255)
            TextBlock.TextXAlignment = Enum.TextXAlignment.Left
            TextBlock.TextWrapped = true
            TextBlock.Text = text
            TextBlock.ZIndex = 2
            TextBlock.Parent = MsgFrame
            
            local Spacer = Instance.new("Frame")
            Spacer.Size = UDim2.new(1,0,0,22)
            Spacer.AutomaticSize = Enum.AutomaticSize.Y
            Spacer.BackgroundTransparency = 1
            Spacer.Parent = MsgFrame
        end
    end
    return true
end

UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ChatDisplay.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 45)
    TweenService:Create(ChatDisplay, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        CanvasPosition = Vector2.new(0, math.max(0, UIListLayout.AbsoluteContentSize.Y - ChatDisplay.AbsoluteWindowSize.Y + 45))
    }):Play()
end)

-- Fast send path: only guard the short local submission step, never wait for the network.
local isSendingMessage = false
local MAX_MESSAGE_WORDS = 20
local SEND_COOLDOWN_SECONDS = 2
local nextAllowedSendAt = 0

local function countMessageWords(value)
    local count = 0
    for _ in value:gmatch("%S+") do
        count = count + 1
    end
    return count
end

sendSecretMessage = function(message)
    if type(message) ~= "string" then return end

    message = message:gsub("^%s+", ""):gsub("%s+$", "")
    if message == "" then return end

    local blocked, blockAction = isCurrentUserBlocked()
    if blocked then
        addMessageToUI(nil, blockAction == "KICK" and "تم منعك من استخدام TAX CHAT في هذه الجلسة." or "أنت مكتوم في TAX CHAT حتى تخرج وتعود إلى السيرفر.", nil, true)
        return
    end
    if isCurrentUserFrozen() then
        addMessageToUI(nil, "تم تجميدك في TAX CHAT؛ لا يمكنك إرسال الرسائل حالياً.", nil, true)
        return
    end

    -- Validate before checking the send lock so an over-limit message always shows its warning.
    -- Sticker asset identifiers are media, not ordinary text messages.
    local isStickerMessage = message:match("^rbxthumb://") or message:match("^rbxassetid://")
    local isAudioPayload = message:match("^TAXAUDIO|%d+|.+$") ~= nil
    if not isStickerMessage and not isAudioPayload and string.lower(message) ~= "/help" then
        local wordCount = countMessageWords(message)
        if wordCount > MAX_MESSAGE_WORDS then
            addMessageToUI(nil, "الحد الأقصى للرسالة هو 20 كلمة. اختصر رسالتك ثم أرسلها.", nil, true)
            return
        end
    end

    if isSendingMessage then return end

    local now = os.clock()
    if now < nextAllowedSendAt then
        local remaining = math.max(1, math.ceil(nextAllowedSendAt - now))
        addMessageToUI(nil, "انتظر " .. tostring(remaining) .. " ثانية قبل إرسال رسالة أخرى.", nil, true)
        return
    end

    isSendingMessage = true
    nextAllowedSendAt = now + SEND_COOLDOWN_SECONDS

    if string.lower(message) == "/help" then
        TextBox.Text = ""
        isSendingMessage = false
        if setclipboard then
            pcall(function() setclipboard("mx_Mickey1199_49693") end)
        end
        addMessageToUI(nil, "تم نسخ رابط الدعم إلى الحافظة: mx_Mickey1199_49693", nil, true)
        return
    end

    TextBox.Text = ""
    local msgId = "msg_" .. tostring(LocalPlayer.UserId) .. "_" .. HttpService:GenerateGUID(false)
    addMessageToUI(LocalPlayer.DisplayName, message, LocalPlayer.UserId, false, LocalPlayer.Name, msgId)

    local payload = HttpService:JSONEncode({
        Sender = LocalPlayer.DisplayName,
        Text = message,
        Timestamp = os.time(),
        UserId = LocalPlayer.UserId,
        Username = LocalPlayer.Name,
        SessionToken = LocalChatSessionToken
    })

    -- Release immediately. Each message gets its own async request, so a slow
    -- previous request cannot block the next message.
    isSendingMessage = false
    task.spawn(function()
        local ok, err = pcall(function()
            local putUrl = string.gsub(FirebaseURL, "%.json$", "/" .. msgId .. ".json")
            local response = request_func({
                Url = putUrl,
                Method = "PUT",
                Headers = { ["Content-Type"] = "application/json" },
                Body = payload
            })
            if response and response.StatusCode and response.StatusCode >= 400 then
                error("Firebase returned HTTP " .. tostring(response.StatusCode))
            end
        end)
        if not ok then
            warn("TAX CHAT send failed: " .. tostring(err))
            renderedMessageIds[msgId] = nil
        end
    end)
end

function buildLeaderboard()
    for _, item in ipairs(TopDisplay:GetChildren()) do
        if item:IsA("Frame") or item:IsA("TextButton") or item:IsA("TextLabel") then item:Destroy() end
    end

    local function addDeveloperCard(title, details, order, parent, width, xPosition)
        local card = Instance.new("Frame")
        card.Name = "DeveloperCard_" .. tostring(order)
        card.Size = UDim2.new(width or 1, 0, 0, 76)
        card.Position = UDim2.new(xPosition or 0, 0, 0, 0)
        card.BackgroundColor3 = SecondaryBG
        card.LayoutOrder = order
        card.ZIndex = 3
        card.Parent = parent or TopDisplay

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 9)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Color = CurrentThemeColor
        stroke.Transparency = 0.35
        stroke.Parent = card

        local heading = Instance.new("TextLabel")
        heading.Size = UDim2.new(1, -20, 0, 25)
        heading.Position = UDim2.new(0, 10, 0, 7)
        heading.BackgroundTransparency = 1
        heading.Text = title
        heading.TextColor3 = CurrentThemeColor
        heading.Font = Enum.Font.GothamBold
        heading.TextSize = 13
        heading.TextXAlignment = Enum.TextXAlignment.Right
        heading.ZIndex = 4
        heading.Parent = card

        local body = Instance.new("TextLabel")
        body.Size = UDim2.new(1, -20, 0, 34)
        body.Position = UDim2.new(0, 10, 0, 34)
        body.BackgroundTransparency = 1
        body.Text = details
        body.TextColor3 = Color3.fromRGB(235, 235, 240)
        body.Font = Enum.Font.Gotham
        body.TextSize = 11
        body.TextWrapped = true
        body.TextXAlignment = Enum.TextXAlignment.Right
        body.TextYAlignment = Enum.TextYAlignment.Center
        body.ZIndex = 4
        body.Parent = card
    end

    local discord = Instance.new("TextButton")
    discord.Name = "OurDiscordServer"
    discord.Size = UDim2.new(1, 0, 0, 82)
    discord.BackgroundColor3 = SecondaryBG
    discord.LayoutOrder = 0
    discord.Text = ""
    discord.ZIndex = 3
    discord.Parent = TopDisplay
    local dcCorner = Instance.new("UICorner")
    dcCorner.CornerRadius = UDim.new(0, 9)
    dcCorner.Parent = discord
    local dcStroke = Instance.new("UIStroke")
    dcStroke.Thickness = 1.5
    dcStroke.Color = CurrentThemeColor
    dcStroke.Parent = discord

    local dcTitle = Instance.new("TextLabel")
    dcTitle.Size = UDim2.new(1, -20, 0, 25)
    dcTitle.Position = UDim2.new(0, 10, 0, 7)
    dcTitle.BackgroundTransparency = 1
    dcTitle.Text = "سيرفرنا على Discord"
    dcTitle.TextColor3 = CurrentThemeColor
    dcTitle.Font = Enum.Font.GothamBold
    dcTitle.TextSize = 13
    dcTitle.TextXAlignment = Enum.TextXAlignment.Right
    dcTitle.ZIndex = 4
    dcTitle.Parent = discord

    local dcInfo = Instance.new("TextLabel")
    dcInfo.Size = UDim2.new(1, -20, 0, 38)
    dcInfo.Position = UDim2.new(0, 10, 0, 34)
    dcInfo.BackgroundTransparency = 1
    dcInfo.Text = "discord.gg/nBmkJCvhG  |  الكود: u2aMhYCQA4\nاضغط لنسخ رابط الدعوة"
    dcInfo.TextColor3 = Color3.fromRGB(235, 235, 240)
    dcInfo.Font = Enum.Font.Gotham
    dcInfo.TextSize = 11
    dcInfo.TextWrapped = true
    dcInfo.TextXAlignment = Enum.TextXAlignment.Right
    dcInfo.ZIndex = 4
    dcInfo.Parent = discord

    discord.Activated:Connect(function()
        if setclipboard then
            pcall(function() setclipboard("https://discord.gg/nBmkJCvhG") end)
        end
    end)

    -- بطاقات المطورين
    addDeveloperCard("مطور 1 — TOMETO", "USER ROBLOX: TOMETO_OFICIAL   |   TikTok: tometo.111   |   Instagram: abdelmalek__w", 1)
    addDeveloperCard("مطور سكربت 2 — GERO", "USER ROBLOX: N_apoleon2   |   TikTok: gero_255", 2)
    addDeveloperCard("مطور سكربت 3 — ESKANOR", "USER ROBLOX: AHDBCBMF", 3)
  

    task.delay(0.1, function()
        TopDisplay.CanvasSize = UDim2.new(0, 0, 0, TopListLayout.AbsoluteContentSize.Y + 15)
    end)
end

-- لوحة الإدارة مستقلة عن صفحة تعريف المطورين، ولا تظهر إلا للمطورين الثلاثة.
function buildAdminPanel()
    if not AdminContentFrame or not isDeveloper() then return end
    for _, child in ipairs(AdminContentFrame:GetChildren()) do child:Destroy() end

    local list = Instance.new("ScrollingFrame")
    list.Name = "DeveloperModerationList"
    list.Size = UDim2.new(1, -24, 1, -18)
    list.Position = UDim2.new(0, 12, 0, 9)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.ZIndex = 3
    list.Parent = AdminContentFrame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 38)
    header.BackgroundTransparency = 1
    header.Text = "🔒 إدارة مستخدمي TAX CHAT النشطين"
    header.TextColor3 = CurrentThemeColor
    header.Font = Enum.Font.GothamBold
    header.TextSize = 13
    header.TextXAlignment = Enum.TextXAlignment.Right
    header.LayoutOrder = 0
    header.ZIndex = 4
    header.Parent = list

    local function canModerate(targetUsername)
        if targetUsername == LocalPlayer.Name then return false end
        if isOwner() then return true end
        return targetUsername ~= "TOMETO_OFICIAL"
    end

    local function openModerationChoice(target)
        local old = MainFrame:FindFirstChild("ModerationChoice")
        if old then
            -- الضغط مرة ثانية على نفس زر الأوامر يغلق الواجهة، والضغط على لاعب آخر ينقلها له.
            if old:GetAttribute("TargetUserId") == tostring(target.UserId) then
                old:Destroy()
                return
            end
            old:Destroy()
        end
        local modal = Instance.new("Frame")
        modal.Name = "ModerationChoice"
        modal:SetAttribute("TargetUserId", tostring(target.UserId))
        modal.Size = UDim2.new(0, 270, 0, 330)
        modal.Position = UDim2.new(0.5, -135, 0.5, -115)
        modal.BackgroundColor3 = SecondaryBG
        modal.BorderSizePixel = 0
        modal.ZIndex = 100
        modal.Parent = MainFrame
        Instance.new("UICorner", modal).CornerRadius = UDim.new(0, 10)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -20, 0, 38)
        title.Position = UDim2.new(0, 10, 0, 5)
        title.BackgroundTransparency = 1
        title.Text = "أوامر @" .. target.Name
        title.TextColor3 = CurrentThemeColor
        title.Font = Enum.Font.GothamBold
        title.TextSize = 13
        title.ZIndex = 101
        title.Parent = modal

        local function choiceButton(label, y, color, action)
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(1, -24, 0, 34)
            button.Position = UDim2.new(0, 12, 0, y)
            button.BackgroundColor3 = color
            button.Text = label
            button.TextColor3 = Color3.new(1,1,1)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 12
            button.ZIndex = 101
            button.Parent = modal
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
            button.Activated:Connect(function() modal:Destroy(); action() end)
        end

        -- الأوامر الجديدة فقط: أوامر داخل اللعبة، وليست أوامر كتم/حظر TAX CHAT القديمة.
        local function sendGameCommand(action, extra)
            if not canModerate(target.Name) then return end
            task.spawn(function()
                local ok, err = pcall(function()
                    local presenceUrl = string.gsub(FirebasePresenceURL, "%.json$", "/" .. tostring(target.UserId) .. ".json")
                    local pr = request_func({Url = presenceUrl, Method = "GET"})
                    if not pr or pr.StatusCode ~= 200 or not pr.Body or pr.Body == "null" then
                        error("اللاعب غير متصل بـ TAX CHAT.")
                    end
                    local presence = HttpService:JSONDecode(pr.Body)
                    if type(presence) ~= "table" or not presence.SessionToken then error("جلسة اللاعب غير متاحة.") end
                    local record = {
                        Action = action, Time = os.time(), By = LocalPlayer.UserId,
                        ByName = LocalPlayer.Name, JobId = game.JobId,
                        Id = HttpService:GenerateGUID(false), SessionToken = tostring(presence.SessionToken)
                    }
                    if extra then for k,v in pairs(extra) do record[k] = v end end
                    local commandUrl = string.gsub(FirebaseGameCommandsURL, "%.json$", "/" .. tostring(target.UserId) .. ".json")
                    local response = request_func({Url = commandUrl, Method = "PUT",
                        Headers = {["Content-Type"] = "application/json"},
                        Body = HttpService:JSONEncode(record)})
                    if not response or (response.StatusCode and response.StatusCode >= 400) then error("تعذر إرسال أمر اللعبة.") end
                    addMessageToUI(nil, "تم إرسال أمر " .. action .. " إلى @" .. target.Name .. ".", nil, true)
                end)
                if not ok then addMessageToUI(nil, tostring(err), nil, true) end
            end)
        end
        choiceButton("☠️ قتل اللاعب", 48, Color3.fromRGB(145, 55, 55), function()
            sendGameCommand("kill")
        end)
        choiceButton("🔒 حبس اللاعب", 89, Color3.fromRGB(155, 95, 35), function()
            sendGameCommand("jail")
        end)
        choiceButton("🔓 فك الحبس", 130, Color3.fromRGB(55, 135, 100), function()
            sendGameCommand("unjail")
        end)
        choiceButton("⬇️ سحب اللاعب لمكانك", 171, Color3.fromRGB(45, 115, 145), function()
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not root then addMessageToUI(nil, "شخصيتك غير جاهزة للسحب.", nil, true); return end
            local pos = (root.CFrame * CFrame.new(0, 0, -4)).Position
            sendGameCommand("bring", {X = pos.X, Y = pos.Y + 1, Z = pos.Z, JobId = game.JobId})
        end)
        choiceButton("👢 طرد من اللعبة", 212, Color3.fromRGB(155, 55, 65), function()
            sendGameCommand("kick", {Reason = "تم إخراجك بواسطة إدارة TAX CHAT"})
        end)
        choiceButton("💃 تشغيل الرقص", 253, Color3.fromRGB(115, 75, 165), function()
            sendGameCommand("dance", {Off = false})
        end)
        choiceButton("⏹ إيقاف الرقص", 294, Color3.fromRGB(75, 75, 90), function()
            sendGameCommand("dance", {Off = true})
        end)
    end

    local activeUsers = {}
    for userId, presence in pairs(PresenceCache) do
        if type(presence) == "table"
            and tostring(presence.Username or "") ~= ""
            and tostring(presence.SessionToken or "") ~= ""
            and (os.time() - (tonumber(presence.Time) or 0)) <= 12
            and canModerate(tostring(presence.Username)) then
            table.insert(activeUsers, {
                UserId = tonumber(userId) or userId,
                Name = tostring(presence.Username),
                DisplayName = tostring(presence.DisplayName or presence.Username)
            })
        end
    end
    table.sort(activeUsers, function(a,b) return string.lower(a.Name) < string.lower(b.Name) end)

    local order = 1
    for _, target in ipairs(activeUsers) do
        local row = Instance.new("Frame")
        row.Name = "ModerationTarget_" .. target.Name
        row.Size = UDim2.new(1, 0, 0, 50)
        row.BackgroundColor3 = SecondaryBG
        row.LayoutOrder = order
        row.ZIndex = 4
        row.Parent = list
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -112, 1, 0)
        label.Position = UDim2.new(0, 8, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = target.DisplayName .. "  @" .. target.Name
        label.TextColor3 = Color3.fromRGB(245,245,245)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 11
        label.TextXAlignment = Enum.TextXAlignment.Right
        label.ZIndex = 5
        label.Parent = row

        local manage = Instance.new("TextButton")
        manage.Size = UDim2.new(0, 92, 0, 32)
        manage.Position = UDim2.new(0, 8, 0.5, -16)
        manage.BackgroundColor3 = CurrentThemeColor
        manage.Text = "كتم / طرد"
        manage.TextColor3 = Color3.new(1,1,1)
        manage.Font = Enum.Font.GothamBold
        manage.TextSize = 10
        manage.ZIndex = 5
        manage.Parent = row
        Instance.new("UICorner", manage).CornerRadius = UDim.new(0, 7)
        manage.Activated:Connect(function() openModerationChoice(target) end)
        order = order + 1
    end

    if #activeUsers == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 42)
        empty.BackgroundTransparency = 1
        empty.Text = "ما فيه مستخدمون نشطون تقدر تديرهم حالياً."
        empty.TextColor3 = Color3.fromRGB(190,190,200)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 11
        empty.LayoutOrder = 1
        empty.ZIndex = 4
        empty.Parent = list
    end

    task.defer(function()
        if list and list.Parent then list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12) end
    end)
end

local StickerOpened = false
for i, item in ipairs(StickerRegistry) do
    local StkBtn = Instance.new("ImageButton")
    StkBtn.Image = item.ID
    StkBtn.BackgroundColor3 = SecondaryBG
    StkBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
    StkBtn.ScaleType = Enum.ScaleType.Fit
    StkBtn.ZIndex = 50
    StkBtn.Parent = StickerLayout.Parent
    
    local SBCorn = Instance.new("UICorner")
    SBCorn.CornerRadius = UDim.new(0, 6)
    SBCorn.Parent = StkBtn
    
    StkBtn.Activated:Connect(function()
        StickerOpened = false
        local closeTween = TweenService:Create(StickerPanel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0, 15, 1, 10)
        })
        closeTween:Play()
        closeTween.Completed:Connect(function()
            if not StickerOpened then StickerPanel.Visible = false end
        end)
        sendSecretMessage(item.ID)
    end)
end

task.delay(0.1, function() 
    StickerScroller.CanvasSize = UDim2.new(0, 0, 0, StickerLayout.AbsoluteContentSize.Y + 10)
end)

ImageMenuBtn.Activated:Connect(function()
    if not StickerOpened then
        StickerOpened = true
        StickerPanel.Visible = true
        StickerPanel.Position = UDim2.new(0, 15, 1, 10)
        TweenService:Create(StickerPanel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 15, 1, -238)
        }):Play()
    else
        StickerOpened = false
        local closeTween = TweenService:Create(StickerPanel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0, 15, 1, 10)
        })
        closeTween:Play()
        closeTween.Completed:Connect(function()
            if not StickerOpened then StickerPanel.Visible = false end
        end)
    end
end)

local lastTypingSent = 0
TextBox:GetPropertyChangedSignal("Text"):Connect(function()
    if TextBox.Text ~= "" and (tick() - lastTypingSent) > 2 then
        lastTypingSent = tick()
        task.spawn(function()
            pcall(function()
                request_func({Url = "https://riserchat-b8295-default-rtdb.asia-southeast1.firebasedatabase.app/SecretTyping/"..LocalPlayer.UserId..".json", Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode({Name = LocalPlayer.DisplayName, Time = os.time()})})
            end)
        end)
    end
end)

local function ApplyTheme(newColor)
    CurrentThemeColor = newColor
    for _, obj in ipairs(ThemeObjects.Backgrounds) do
        if obj and obj.Parent then obj.BackgroundColor3 = newColor end
    end
    for _, obj in ipairs(ThemeObjects.Strokes) do
        if obj and obj.Parent then obj.Color = newColor end
    end
    for _, obj in ipairs(ThemeObjects.Texts) do
        if obj and obj.Parent then obj.TextColor3 = newColor end
    end
    if ChatContentFrame.Visible then
        ChatTabBtn.TextColor3 = newColor
    elseif PrivateContentFrame.Visible then
        PrivateTabBtn.TextColor3 = newColor
    elseif ThemeContentFrame.Visible then
        ThemeTabBtn.TextColor3 = newColor
    elseif TopContentFrame.Visible then
        TopTabBtn.TextColor3 = newColor
    elseif ProfileContentFrame.Visible then
        ProfileTabBtn.TextColor3 = newColor
    elseif AdminContentFrame and AdminContentFrame.Visible and AdminTabBtn then
        AdminTabBtn.TextColor3 = newColor
    end
    for _, item in ipairs(MainFrame:GetChildren()) do
        if item.Name == "AmbientBubble" and item:IsA("TextLabel") then
            item.TextColor3 = newColor
        end
    end
end

for i, theme in ipairs(AvailableThemes) do
    local ColorBtn = Instance.new("TextButton")
    ColorBtn.BackgroundColor3 = theme.Color
    ColorBtn.Text = ""
    ColorBtn.ZIndex = 50
    ColorBtn.Parent = ThemeDisplay
    
    local CCorner = Instance.new("UICorner")
    CCorner.CornerRadius = UDim.new(0, 12)
    CCorner.Parent = ColorBtn
    
    local NameLbl = Instance.new("TextLabel")
    NameLbl.Size = UDim2.new(1, 0, 0, 15)
    NameLbl.Position = UDim2.new(0, 0, 1, -15)
    NameLbl.BackgroundTransparency = 1
    NameLbl.Text = theme.Name
    NameLbl.TextColor3 = Color3.fromRGB(255,255,255)
    NameLbl.Font = Enum.Font.GothamBold
    NameLbl.TextSize = 8
    NameLbl.ZIndex = 51
    NameLbl.Parent = ColorBtn
    
    ColorBtn.Activated:Connect(function()
        ApplyTheme(theme.Color)
    end)
end

local function refreshPrivatePlayers()
    for _, child in ipairs(PrivatePlayersDisplay:GetChildren()) do
        if child ~= PrivatePlayersLayout and child ~= PrivatePlayersHint then child:Destroy() end
    end

    local active = {}
    local currentJobId = tostring(game.JobId or "")
    for userId, presence in pairs(PresenceCache) do
        if type(presence) == "table"
            and tostring(userId) ~= tostring(LocalPlayer.UserId)
            and tostring(presence.Username or "") ~= ""
            and tostring(presence.SessionToken or "") ~= ""
            and tostring(presence.JobId or "") == currentJobId
            and (os.time() - (tonumber(presence.Time) or 0)) <= 12 then
            table.insert(active, {
                UserId = tonumber(userId) or userId,
                Username = tostring(presence.Username),
                DisplayName = tostring(presence.DisplayName or presence.Username)
            })
        end
    end

    table.sort(active, function(a, b)
        return string.lower(a.DisplayName) < string.lower(b.DisplayName)
    end)

    local order = 1
    for _, playerInfo in ipairs(active) do
        local playerButton = Instance.new("TextButton")
        playerButton.Name = "PrivatePlayer_" .. tostring(playerInfo.UserId)
        playerButton.Size = UDim2.new(1, 0, 0, 46)
        playerButton.BackgroundColor3 = SecondaryBG
        playerButton.BorderSizePixel = 0
        playerButton.Text = "  ●  " .. playerInfo.DisplayName .. "   @" .. playerInfo.Username .. "   ›"
        playerButton.TextColor3 = Color3.fromRGB(245, 245, 245)
        playerButton.Font = Enum.Font.GothamMedium
        playerButton.TextSize = 11
        playerButton.TextXAlignment = Enum.TextXAlignment.Right
        playerButton.LayoutOrder = order
        playerButton.ZIndex = 4
        playerButton.Parent = PrivatePlayersDisplay
        Instance.new("UICorner", playerButton).CornerRadius = UDim.new(0, 8)

        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 7, 0, 7)
        dot.Position = UDim2.new(0, 12, 0.5, -3)
        dot.BackgroundColor3 = Color3.fromRGB(60, 220, 110)
        dot.BorderSizePixel = 0
        dot.ZIndex = 5
        dot.Parent = playerButton
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        playerButton.Activated:Connect(function()
            openPrivateChat(playerInfo.UserId, playerInfo.DisplayName)
        end)
        order = order + 1
    end

    if #active == 0 then
        local none = Instance.new("TextLabel")
        none.Name = "NoActivePrivatePlayers"
        none.Size = UDim2.new(1, 0, 0, 42)
        none.BackgroundTransparency = 1
        none.Text = "ما فيه أحد ثاني مشغّل TAX CHAT في هذا السيرفر حالياً."
        none.TextColor3 = Color3.fromRGB(190, 190, 200)
        none.Font = Enum.Font.Gotham
        none.TextSize = 11
        none.LayoutOrder = 1
        none.ZIndex = 4
        none.Parent = PrivatePlayersDisplay
    end

    task.defer(function()
        PrivatePlayersDisplay.CanvasSize = UDim2.new(0, 0, 0, PrivatePlayersLayout.AbsoluteContentSize.Y + 8)
    end)
end

local function SwitchTab(tab)
    ChatTabBtn.TextColor3 = (tab == "Chat") and CurrentThemeColor or Color3.fromRGB(150, 150, 160)
    PrivateTabBtn.TextColor3 = (tab == "Private") and CurrentThemeColor or Color3.fromRGB(150, 150, 160)
    ThemeTabBtn.TextColor3 = (tab == "Theme") and CurrentThemeColor or Color3.fromRGB(150, 150, 160)
    TopTabBtn.TextColor3 = (tab == "Top") and CurrentThemeColor or Color3.fromRGB(150, 150, 160)
    ProfileTabBtn.TextColor3 = (tab == "Profile") and CurrentThemeColor or Color3.fromRGB(150, 150, 160)
    if AdminTabBtn then AdminTabBtn.TextColor3 = (tab == "Admin") and CurrentThemeColor or Color3.fromRGB(150, 150, 160) end

    ChatContentFrame.Visible = (tab == "Chat")
    if tab ~= "Chat" and AudioPicker then AudioPicker.Visible = false end
    PrivateContentFrame.Visible = (tab == "Private")
    ThemeContentFrame.Visible = (tab == "Theme")
    TopContentFrame.Visible = (tab == "Top")
    ProfileContentFrame.Visible = (tab == "Profile")
    if AdminContentFrame then AdminContentFrame.Visible = (tab == "Admin") end
    if tab == "Top" then buildLeaderboard() end
    if tab == "Admin" and type(buildAdminPanel) == "function" then buildAdminPanel() end
    if tab == "Private" and type(refreshPrivatePlayers) == "function" then refreshPrivatePlayers() end
end

ChatTabBtn.Activated:Connect(function() SwitchTab("Chat") end)
PrivateTabBtn.Activated:Connect(function() SwitchTab("Private") end)
ThemeTabBtn.Activated:Connect(function() SwitchTab("Theme") end)
TopTabBtn.Activated:Connect(function() SwitchTab("Top") end)
ProfileTabBtn.Activated:Connect(function() SwitchTab("Profile") end)
if AdminTabBtn then AdminTabBtn.Activated:Connect(function() SwitchTab("Admin") end) end

local profileColorChoices = {
    {Color = "#FF1493", Label = "وردي"}, {Color = "#FF4040", Label = "أحمر"},
    {Color = "#FFD700", Label = "ذهبي"}, {Color = "#39FF14", Label = "أخضر"},
    {Color = "#00D5FF", Label = "سماوي"}, {Color = "#4169E1", Label = "أزرق"},
    {Color = "#B35DFF", Label = "بنفسجي"}, {Color = "#FFFFFF", Label = "أبيض"},
    {Color = "#FF9A3D", Label = "برتقالي"}, {Color = "#00C896", Label = "نعناعي"}
}
local profileEmojiChoices = {"✖", "🔥", "😎", "💀", "❤️", "👑", "⚡", "🌙", "🐉", "🥶", "✨", "🎮", "🦋", "🎀", "🩷", "🪽", "🌷", "🧸", "🐰", "💗", "🪄", "💎", "🪷", "🐾", "🍓", "🫧", "🦢", "🌺"}
local function refreshProfilePreview()
    local name = tostring(LocalPlayer.DisplayName or LocalPlayer.Name)
    local prefix = (MyProfileStyle.EmojiStart and MyProfileStyle.EmojiStart ~= "") and (MyProfileStyle.EmojiStart .. " ") or ""
    local suffix = (MyProfileStyle.EmojiEnd and MyProfileStyle.EmojiEnd ~= "") and (" " .. MyProfileStyle.EmojiEnd) or ""
    ProfileNamePreview.Text = prefix .. name .. suffix
    local hex = selectedProfileColor:gsub("#", "")
    local r = tonumber(hex:sub(1,2),16) or 255
    local g = tonumber(hex:sub(3,4),16) or 255
    local b = tonumber(hex:sub(5,6),16) or 255
    if MyProfileStyle.Rainbow then
        local hue = (os.clock() * 0.22) % 1
        ProfileNamePreview.TextColor3 = Color3.fromHSV(hue, 1, 1)
    else
        ProfileNamePreview.TextColor3 = Color3.fromRGB(r,g,b)
    end
end

local RainbowButton = Instance.new("TextButton")
RainbowButton.Name = "RainbowNameButton"
RainbowButton.Size = UDim2.new(0, 190, 0, 30)
RainbowButton.Position = UDim2.new(0, 12, 0, 174)
RainbowButton.BackgroundColor3 = Color3.fromRGB(110, 45, 175)
RainbowButton.Text = "🌈 RGB: إيقاف"
RainbowButton.TextColor3 = Color3.fromRGB(255,255,255)
RainbowButton.Font = Enum.Font.GothamBold
RainbowButton.TextSize = 12
RainbowButton.ZIndex = 5
RainbowButton.Parent = ProfileContentFrame
Instance.new("UICorner", RainbowButton).CornerRadius = UDim.new(0, 7)

local function setRainbowEnabled(enabled)
    MyProfileStyle.Rainbow = enabled == true
    RainbowButton.Text = MyProfileStyle.Rainbow and "🌈 RGB: تشغيل" or "🌈 RGB: إيقاف"
    RainbowButton.BackgroundColor3 = MyProfileStyle.Rainbow and Color3.fromRGB(150, 65, 220) or Color3.fromRGB(75, 55, 95)
    local localKey = tostring(LocalPlayer.UserId)
    ProfileCache[localKey] = ProfileCache[localKey] or {}
    ProfileCache[localKey].NameColor = MyProfileStyle.NameColor or selectedProfileColor
    ProfileCache[localKey].EmojiStart = MyProfileStyle.EmojiStart or ""
    ProfileCache[localKey].EmojiEnd = MyProfileStyle.EmojiEnd or ""
    ProfileCache[localKey].Rainbow = MyProfileStyle.Rainbow
    refreshProfilePreview()
end
RainbowButton.Activated:Connect(function()
    setRainbowEnabled(not MyProfileStyle.Rainbow)
end)
setRainbowEnabled(MyProfileStyle.Rainbow == true)
task.spawn(function()
    local localKey = tostring(LocalPlayer.UserId)
    local started = os.clock()
    while ProfileStyleLoading[localKey] and os.clock() - started < 8 do task.wait(0.1) end
    local loadedStyle = ProfileCache[localKey]
    if loadedStyle then
        MyProfileStyle.Rainbow = loadedStyle.Rainbow == true
        setRainbowEnabled(MyProfileStyle.Rainbow)
    end
end)
task.spawn(function()
    while ProfileContentFrame and ProfileContentFrame.Parent do
        if MyProfileStyle.Rainbow then refreshProfilePreview() end
        task.wait(0.12)
    end
end)

local EmojiStartSelect = Instance.new("TextButton")
EmojiStartSelect.Name = "EmojiStartSelect"
EmojiStartSelect.Size = UDim2.new(0, 135, 0, 26)
EmojiStartSelect.Position = UDim2.new(0, 12, 0, 232)
EmojiStartSelect.BackgroundColor3 = CurrentThemeColor
EmojiStartSelect.Text = "إيموجي البداية"
EmojiStartSelect.TextColor3 = Color3.new(1,1,1)
EmojiStartSelect.Font = Enum.Font.GothamBold
EmojiStartSelect.TextSize = 10
EmojiStartSelect.ZIndex = 5
EmojiStartSelect.Parent = ProfileContentFrame
Instance.new("UICorner", EmojiStartSelect).CornerRadius = UDim.new(0, 6)

local EmojiEndSelect = Instance.new("TextButton")
EmojiEndSelect.Name = "EmojiEndSelect"
EmojiEndSelect.Size = UDim2.new(0, 135, 0, 26)
EmojiEndSelect.Position = UDim2.new(0, 155, 0, 232)
EmojiEndSelect.BackgroundColor3 = SecondaryBG
EmojiEndSelect.Text = "إيموجي النهاية"
EmojiEndSelect.TextColor3 = Color3.new(1,1,1)
EmojiEndSelect.Font = Enum.Font.GothamBold
EmojiEndSelect.TextSize = 10
EmojiEndSelect.ZIndex = 5
EmojiEndSelect.Parent = ProfileContentFrame
Instance.new("UICorner", EmojiEndSelect).CornerRadius = UDim.new(0, 6)

local function setEmojiSlot(slot)
    selectedEmojiSlot = slot
    EmojiStartSelect.BackgroundColor3 = slot == "Start" and CurrentThemeColor or SecondaryBG
    EmojiEndSelect.BackgroundColor3 = slot == "End" and CurrentThemeColor or SecondaryBG
end
EmojiStartSelect.Activated:Connect(function() setEmojiSlot("Start") end)
EmojiEndSelect.Activated:Connect(function() setEmojiSlot("End") end)
setEmojiSlot("Start")

for _, choice in ipairs(profileColorChoices) do
    local colorButton = Instance.new("TextButton")
    colorButton.BackgroundColor3 = Color3.fromRGB(
        tonumber(choice.Color:sub(2,3),16),
        tonumber(choice.Color:sub(4,5),16),
        tonumber(choice.Color:sub(6,7),16)
    )
    colorButton.Text = ""
    colorButton.ZIndex = 5
    colorButton.Parent = ProfileColorGrid
    Instance.new("UICorner", colorButton).CornerRadius = UDim.new(0, 6)
    colorButton.Activated:Connect(function()
        selectedProfileColor = choice.Color
        MyProfileStyle.NameColor = choice.Color
        MyProfileStyle.Rainbow = false
        setRainbowEnabled(false)
        refreshProfilePreview()
    end)
end

for _, emoji in ipairs(profileEmojiChoices) do
    local emojiButton = Instance.new("TextButton")
    emojiButton.BackgroundColor3 = SecondaryBG
    emojiButton.Text = emoji
    emojiButton.TextSize = 20
    emojiButton.Font = Enum.Font.Gotham
    emojiButton.ZIndex = 5
    emojiButton.Parent = ProfileEmojiGrid
    Instance.new("UICorner", emojiButton).CornerRadius = UDim.new(0, 6)
    emojiButton.Activated:Connect(function()
        local chosen = emoji == "✖" and "" or emoji
        if selectedEmojiSlot == "Start" then
            MyProfileStyle.EmojiStart = chosen
        else
            MyProfileStyle.EmojiEnd = chosen
        end
        selectedProfileEmoji = chosen
        refreshProfilePreview()
    end)
end

SaveProfileBtn.Activated:Connect(function()
    MyProfileStyle.NameColor = selectedProfileColor
    MyProfileStyle.Emoji = selectedProfileEmoji
    MyProfileStyle.EmojiStart = MyProfileStyle.EmojiStart or ""
    MyProfileStyle.EmojiEnd = MyProfileStyle.EmojiEnd or ""
    MyProfileStyle.Rainbow = MyProfileStyle.Rainbow == true
    MyProfileStyle.EmojiPosition = "Both"
    SaveProfileBtn.Text = "⏳ جاري الحفظ..."
    SaveProfileBtn.Active = false
    task.spawn(function()
        local success = saveMyProfileStyle()
        SaveProfileBtn.Active = true
        SaveProfileBtn.Text = success and "✓ تم الحفظ" or "تعذر الحفظ - حاول مجدداً"
        if success then
            refreshProfilePreview()
            task.delay(2, function()
                if SaveProfileBtn and SaveProfileBtn.Parent then SaveProfileBtn.Text = "💾 حفظ التخصيص" end
            end)
        end
    end)
end)

refreshProfilePreview()

SendBtn.Activated:Connect(function()
    if TextBox.Text ~= "" then sendSecretMessage(TextBox.Text) end
end)
TextBox.FocusLost:Connect(function(enterPressed)
    if enterPressed and TextBox.Text ~= "" then sendSecretMessage(TextBox.Text) end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if ContextMenu.Visible then ContextMenu.Visible = false end
    end
end)

-- Drag support: move the main chat window by its header and move the TAX toggle itself.
local function makeDraggable(target, dragHandle)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPosition = nil

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = target.Position
            dragInput = input
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dragInput = nil
        end
    end)
end

makeDraggable(MainFrame, Header)
-- VerticalToggle has its own drag-and-click handler above.

--====================================================
-- REALTIME BACKGROUND CHANNEL POLLING
--====================================================
task.spawn(function()
    local startupMessages = {}
    pcall(function()
        local res = request_func({ Url = FirebaseURL, Method = "GET" })
        if res and res.StatusCode == 200 and res.Body ~= "null" then
            local allMessages = HttpService:JSONDecode(res.Body)
            if type(allMessages) == "table" then
                startupMessages = allMessages
                for id, _ in pairs(allMessages) do
                    renderedMessageIds[tostring(id)] = true
                end
            end
        end
    end)

    -- Announce this player only if this server-session join record is not already present.
    local function announcePlayerJoined(player)
        if not player then return end
        -- Stable key per player per live server: rerunning the script won't create
        -- another join notice for the same player in this server.
        local serverSessionId = game.JobId
        if not serverSessionId or serverSessionId == "" then
            serverSessionId = tostring(game.PlaceId) .. "_" .. tostring(game.PlaceVersion)
        end
        local joinId = "join_" .. tostring(player.UserId) .. "_" .. tostring(serverSessionId)
        local joinPayload = HttpService:JSONEncode({
            Sender = player.Name,
            Username = player.Name,
            Text = player.Name .. " دخل الشات",
            Timestamp = os.time(),
            UserId = player.UserId,
            IsSystem = true,
            EventType = "PlayerJoined"
        })
        -- Prevent duplicate join announcements when the script is rerun.
        if startupMessages[joinId] then return end

        task.spawn(function()
            pcall(function()
                local putUrl = string.gsub(FirebaseURL, "%.json$", "/" .. joinId .. ".json")
                local response = request_func({
                    Url = putUrl,
                    Method = "PUT",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = joinPayload
                })
                if response and response.StatusCode and response.StatusCode >= 400 then
                    error("Firebase returned HTTP " .. tostring(response.StatusCode))
                end
            end)
        end)
    end

    announcePlayerJoined(LocalPlayer)

    -- نشر رمز جلسة فريد؛ يتغير عند خروج اللاعب وعودته.
    local function publishPresence()
        pcall(function()
            local url = string.gsub(FirebasePresenceURL, "%.json$", "/" .. tostring(LocalPlayer.UserId) .. ".json")
            request_func({Url = url, Method = "PUT", Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode({Username = LocalPlayer.Name, DisplayName = LocalPlayer.DisplayName, SessionToken = LocalChatSessionToken, Time = os.time(), JobId = game.JobId, PlaceId = game.PlaceId})})
        end)
    end
    publishPresence()

    IsFullyLoaded = true
    local messageFetchRunning = false
    local lastPresencePublish = 0
    local lastModerationRefresh = 0
    local lastGameCommandCheck = 0
    local lastGameCommandId = nil
    local activeAdminDanceTrack = nil
    local adminJailSavedState = nil
    local TAX_DANCE_ANIMATION = "128156281604243"
    while task.wait(0.8) do
        -- تنفيذ أوامر اللعبة الواردة لهذا المستخدم من المطورين المعتمدين فقط.
        if os.clock() - lastGameCommandCheck >= 1.8 then
            lastGameCommandCheck = os.clock()
            pcall(function()
                local commandUrl = string.gsub(FirebaseGameCommandsURL, "%.json$", "/" .. tostring(LocalPlayer.UserId) .. ".json")
                local cr = request_func({Url = commandUrl, Method = "GET"})
                if cr and cr.StatusCode == 200 and cr.Body and cr.Body ~= "null" then
                    local cmd = HttpService:JSONDecode(cr.Body)
                    if type(cmd) == "table" then
                        local sender = tostring(cmd.ByName or "")
                        -- استخدم أسماء Roblox الفعلية لحسابات المطورين، مع قبول الأسماء المختصرة القديمة.
                        local allowedSenders = {
                            TOMETO_OFICIAL = true,
                            N_apoleon2 = true,
                            AHDBCBMF = true,
                            GERO = true,
                            ESKANOR = true
                        }
                        local allowed = allowedSenders[sender] == true
                        local fresh = tonumber(cmd.Time or 0) >= (os.time() - 20)
                        if allowed and fresh and cmd.Id and cmd.Id ~= lastGameCommandId
                            and tostring(cmd.SessionToken or "") == tostring(LocalChatSessionToken) then
                        lastGameCommandId = cmd.Id
                        local character = LocalPlayer.Character
                        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                        local root = character and character:FindFirstChild("HumanoidRootPart")
                        if cmd.Action == "kill" then
                            if humanoid then humanoid.Health = 0 end
                            if character then character:BreakJoints() end
                        elseif cmd.Action == "kick" then
                            LocalPlayer:Kick(tostring(cmd.Reason or "تم إخراجك بواسطة إدارة TAX CHAT"))
                        elseif cmd.Action == "jail" then
                            if humanoid and root and not adminJailSavedState then
                                adminJailSavedState = {
                                    WalkSpeed = humanoid.WalkSpeed,
                                    JumpPower = humanoid.JumpPower,
                                    JumpHeight = humanoid.JumpHeight,
                                    AutoRotate = humanoid.AutoRotate,
                                    Anchored = root.Anchored
                                }
                                humanoid.WalkSpeed = 0
                                humanoid.JumpPower = 0
                                humanoid.JumpHeight = 0
                                humanoid.AutoRotate = false
                                root.Anchored = true
                            end
                        elseif cmd.Action == "unjail" then
                            if humanoid and root and adminJailSavedState then
                                humanoid.WalkSpeed = adminJailSavedState.WalkSpeed or 16
                                humanoid.JumpPower = adminJailSavedState.JumpPower or 50
                                humanoid.JumpHeight = adminJailSavedState.JumpHeight or 7.2
                                humanoid.AutoRotate = adminJailSavedState.AutoRotate ~= false
                                root.Anchored = adminJailSavedState.Anchored == true
                                adminJailSavedState = nil
                            end
                        elseif cmd.Action == "bring" then
                            if cmd.JobId == game.JobId and root and tonumber(cmd.X) and tonumber(cmd.Y) and tonumber(cmd.Z) then
                                root.CFrame = CFrame.new(tonumber(cmd.X), tonumber(cmd.Y), tonumber(cmd.Z))
                            end
                        elseif cmd.Action == "dance" then
                            if activeAdminDanceTrack then pcall(function() activeAdminDanceTrack:Stop() end); activeAdminDanceTrack = nil end
                            if cmd.Off ~= true and humanoid then
                                local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
                                local animation = Instance.new("Animation")
                                animation.AnimationId = "rbxassetid://" .. TAX_DANCE_ANIMATION
                                local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
                                if ok and track then
                                    track.Looped = true
                                    track.Priority = Enum.AnimationPriority.Action
                                    track:Play()
                                    activeAdminDanceTrack = track
                                end
                            end
                        end
                        end -- type(cmd) == "table"
                    end
                end
            end)
        end
        if os.clock() - lastPresencePublish >= 4 then
            lastPresencePublish = os.clock()
            publishPresence()
        end
        if os.clock() - lastModerationRefresh >= 2.4 then
            lastModerationRefresh = os.clock()
            pcall(function()
                local moderationResponse = request_func({Url = FirebaseModerationURL, Method = "GET"})
                if moderationResponse and moderationResponse.StatusCode == 200 and moderationResponse.Body and moderationResponse.Body ~= "null" then
                    local moderationData = HttpService:JSONDecode(moderationResponse.Body)
                    if type(moderationData) == "table" then ModerationCache = moderationData end
                end
                local presenceResponse = request_func({Url = FirebasePresenceURL, Method = "GET"})
                if presenceResponse and presenceResponse.StatusCode == 200 and presenceResponse.Body and presenceResponse.Body ~= "null" then
                    local presenceData = HttpService:JSONDecode(presenceResponse.Body)
                    if type(presenceData) == "table" then
                        PresenceCache = presenceData
                        if PrivateContentFrame.Visible then refreshPrivatePlayers() end
                        if AdminContentFrame and AdminContentFrame.Visible and type(buildAdminPanel) == "function" then buildAdminPanel() end
                    end
                end
            end)
        end
        local localBlocked, localAction = isCurrentUserBlocked()
        local currentlyFrozen = isCurrentUserFrozen()
        if currentlyFrozen and not WasChatFrozen then
            WasChatFrozen = true
            addMessageToUI(nil, "تم تجميدك في TAX CHAT؛ يمكنك قراءة الرسائل لكن لا يمكنك إرسالها.", nil, true)
        elseif not currentlyFrozen and WasChatFrozen then
            WasChatFrozen = false
            addMessageToUI(nil, "تم فك تجميدك ويمكنك إرسال الرسائل مجدداً.", nil, true)
        end
        if localBlocked and localAction == "KICK" and not IsChatKicked then
            IsChatKicked = true
            addMessageToUI(nil, "تم منعك من استخدام TAX CHAT في هذه الجلسة.", nil, true)
            MainFrame.Visible = false
            VerticalToggle.Visible = false
        end
        if not messageFetchRunning then
            messageFetchRunning = true
            task.spawn(function()
                pcall(function()
                    local res = request_func({ Url = FirebaseURL, Method = "GET" })
                    if res and res.StatusCode == 200 and res.Body and res.Body ~= "null" then
                        local allMessages = HttpService:JSONDecode(res.Body)
                        if type(allMessages) == "table" then
                            local newMessages = {}
                            for id, msg in pairs(allMessages) do
                                -- Ignore malformed entries and reserve each ID before rendering.
                                if type(msg) == "table"
                                    and type(msg.Sender) == "string"
                                    and type(msg.Text) == "string"
                                    and not renderedMessageIds[tostring(id)] then
                                    local moderation = ModerationCache[tostring(msg.UserId or "")]
                                    local blockedForSession = moderationApplies(moderation, msg.SessionToken)
                                    if not blockedForSession then
                                        msg.FirebaseID = tostring(id)
                                        table.insert(newMessages, msg)
                                    else
                                        renderedMessageIds[tostring(id)] = true
                                    end
                                end
                            end
                            table.sort(newMessages, function(a, b)
                                return (tonumber(a.Timestamp) or 0) < (tonumber(b.Timestamp) or 0)
                            end)
                            for _, msg in ipairs(newMessages) do
                                local isJoinEvent = msg.IsSystem == true or msg.EventType == "PlayerJoined"
                                local wasRendered
                                if isJoinEvent then
                                    wasRendered = addMessageToUI(nil, msg.Text, nil, true, nil, msg.FirebaseID)
                                else
                                    wasRendered = addMessageToUI(
                                        msg.Sender, msg.Text, msg.UserId, false, msg.Username, msg.FirebaseID
                                    )
                                    if wasRendered and tostring(msg.UserId) ~= tostring(LocalPlayer.UserId) then
                                        if not uiToggled then
                                            unreadMessageCount = unreadMessageCount + 1
                                            updateUnreadBadge()
                                        end
                                        sendNotification(msg.Sender, msg.Text, msg.UserId)
                                    end
                                end
                            end
                        end
                    end
                end)
                messageFetchRunning = false
            end)
        end

        task.spawn(function()
            local success, t_res = pcall(function() return request_func({ Url = FirebaseTypingURL, Method = "GET" }) end)
            if success and t_res and t_res.StatusCode == 200 and t_res.Body ~= "null" then
                local typers = HttpService:JSONDecode(t_res.Body)
                local currentTypers = {}
                for uid, data in pairs(typers) do
                    if tostring(uid) ~= tostring(LocalPlayer.UserId) and (os.time() - (data.Time or 0)) <= 4 then
                        table.insert(currentTypers, data.Name)
                    end
                end
                TypingLabel.Text = #currentTypers > 0 and (table.concat(currentTypers, ", ") .. (#currentTypers > 1 and " يكتبون الآن..." or " يكتب الآن...")) or ""
            end
        end)
    end
end)

-- تحديث قائمة اللاعبين داخل صفحة المطورين تلقائياً.
task.spawn(function()
    while task.wait(6) do
        if isDeveloper() and TopContentFrame.Visible then
            buildLeaderboard()
        end
    end
end)

task.spawn(function()
    startSamuraiGlow()
    local bgm = Instance.new("Sound")
    bgm.SoundId = "rbxassetid://" .. PHONK_ID
    bgm.Volume = MUSIC_VOLUME
    bgm.Looped = true
    bgm.Parent = LoadScreenGui
    bgm:Play()
    
    TweenService:Create(Blur, TweenInfo.new(1.2), {Size = 24}):Play()
    TweenService:Create(Overlay, TweenInfo.new(1.2), {BackgroundTransparency = 0.8}):Play()
    TweenService:Create(AvatarImage, TweenInfo.new(1.2), {ImageTransparency = 0}):Play()
    playCoreSfx("rbxasset://sounds/switch.mp3", 0.3, 1)
    
    typeWrite(Status, "جارٍ تشغيل النظام...", 0.03)
    task.wait(0.2)
    typeWrite(Status, "جارٍ التحقق...", 0.03)
    task.wait(0.2)
    typeWrite(Status, "جارٍ تحميل الرسائل...", 0.03)
    task.wait(0.2)
    typeWrite(Status, "مرحباً، " .. PlayerName:upper() .. " ⚔️", 0.02)
    playCoreSfx("rbxasset://sounds/switch.mp3", 0.4, 1)
    task.wait(0.5)
    
    local fadeInfo = TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    if rgbConnection then rgbConnection:Disconnect() end
    
    TweenService:Create(bgm, fadeInfo, {Volume = 0}):Play()
    TweenService:Create(LoadingFrame, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(BackGlow, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(AvatarFrame, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(AvatarImage, fadeInfo, {ImageTransparency = 1}):Play()
    TweenService:Create(LoadingStroke, fadeInfo, {Transparency = 1}):Play()
    TweenService:Create(InnerGlassBorder, fadeInfo, {Transparency = 1}):Play()
    TweenService:Create(GlowStroke, fadeInfo, {Transparency = 1}):Play()
    TweenService:Create(AvatarStroke, fadeInfo, {Transparency = 1}):Play()
    TweenService:Create(LoadTitle, fadeInfo, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
    TweenService:Create(Status, fadeInfo, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
    TweenService:Create(Blur, fadeInfo, {Size = 0}):Play()
    TweenService:Create(Overlay, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(HaxCredits, fadeInfo, {TextTransparency = 1}):Play()
    task.wait(1.4)
    
    LoadScreenGui:Destroy()
    Blur:Destroy()
    buildLeaderboard()
    
    ScreenGui.Enabled = true
    addMessageToUI(nil, "تم الاتصال بـ TAX CHAT بنجاح! 💬", nil, true)
    startModernBackgroundBubbles()
end)
