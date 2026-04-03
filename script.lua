-- ⚠️ IMPORTANT: Put this code at the VERY TOP of your Main Script (before obfuscating) ⚠️

local ProtectionConfig = {
    -- 🔴 CRITICAL: This MUST exactly match the 'Secret' value in your Key System's Config!
    -- If your Key System has: Secret = "Test"
    -- Then this must also be: SecretKey = "Test"
    SecretKey = "Test",
    
    -- The name of your Hub (shown in the kick message if they try to bypass)
    HubName = "OYB HUB"
}

-- Anti-Bypass Logic: Checks if the Key System successfully set the global variable
if not _G[ProtectionConfig.SecretKey] then
    local player = game:GetService("Players").LocalPlayer
    if player then
        player:Kick("\n🛡️ Unauthorized Execution 🛡️\n\nPlease use the official Key System to run " .. ProtectionConfig.HubName)
    end
    return -- Stops the rest of the script from loading!
end

-------------------------------------------------------------------------------
-- 👇 YOUR MAIN SCRIPT CODE STARTS HERE 👇
-------------------------------------------------------------------------------

print(ProtectionConfig.HubName .. " Loaded Successfully!")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "Penaek X cheats",
    Icon = "rbxassetid://129155250838331",
    Author = "Make By Ping💰",
    Folder = "ping",

    Size = UDim2.fromOffset(580, 460),
    MinSize = Vector2.new(560, 350),
    MaxSize = Vector2.new(850, 560),
    Transparent = true,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 200,
    BackgroundImageTransparency = 0.42,
    HideSearchBar = true,
    ScrollBarEnabled = false,

    User = {
        Enabled = true,
        Anonymous = false,
        Name = LocalPlayer.Name,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
        Callback = function()
            print("User Profile Clicked")
        end,
    },

    KeySystem = { 
        Key = { 
            "Penaek",
            "Ping"
        },
        Note = "กรุณาใส่ Key เพื่อเข้าใช้งาน",
        URL = "https://discord.gg/UkWyRQ2cXs",
        SaveKey = true,
    },
})

Window:EditOpenButton({
    Enabled = false
})
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WindUI_Toggle"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local ToggleBtn = Instance.new("ImageButton")
ToggleBtn.Parent = ScreenGui
ToggleBtn.Size = UDim2.fromOffset(50, 50)
ToggleBtn.Position = UDim2.new(0, 20, 0.5, -25)
ToggleBtn.BackgroundTransparency = 1
ToggleBtn.Image = "rbxassetid://129155250838331"
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.AutoButtonColor = false

ToggleBtn.MouseButton1Click:Connect(function()
    ToggleBtn:TweenSize(
        UDim2.fromOffset(56, 56),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.12,
        true,
        function()
            ToggleBtn:TweenSize(
                UDim2.fromOffset(50, 50),
                Enum.EasingDirection.Out,
                Enum.EasingStyle.Quad,
                0.12,
                true
            )
        end
    )

    Window:Toggle()
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.T then
        Window:Toggle()
    end
end)

local CombatTab = Window:Tab({Title = "Main", Icon = "Star"})

CombatTab:Section(
    {
        Title = "Aimbot"
    }
)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

-- SETTINGS
local AimbotEnabled = false
local FOV = 350
local FOVEnabled = true
local RainbowFOV = false
local AimPart = "Head"

local hue = 0
local function GetRainbowColor()
    hue = (hue + 0.01) % 1
    return Color3.fromHSV(hue, 1, 1)
end

-- FOV Circle
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 2
fovCircle.Filled = false
fovCircle.Visible = false

-- Right click
local RightClickHeld = false

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightClickHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightClickHeld = false
    end
end)

-- Aim Part
local function GetAimPart(character)
    if AimPart == "Head" then
        return character:FindFirstChild("Head")
    elseif AimPart == "Torso" then
        return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso")
    elseif AimPart == "Neck" then
        return character:FindFirstChild("Head")
    end
end

-- Target
local function GetClosestTarget()
    local closest = nil
    local shortest = math.huge
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local part = GetAimPart(plr.Character)

            if part then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)

                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude

                    if dist < shortest and dist < FOV then
                        shortest = dist
                        closest = plr
                    end
                end
            end
        end
    end

    return closest
end

-- LOOP
RunService.RenderStepped:Connect(function()
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

    -- FOV UI
    fovCircle.Position = center
    fovCircle.Radius = FOV
    fovCircle.Visible = FOVEnabled

    if RainbowFOV then
        fovCircle.Color = GetRainbowColor()
    else
        fovCircle.Color = Color3.fromRGB(255,255,255)
    end

    -- Aimbot
    if not AimbotEnabled or not RightClickHeld then return end

    local target = GetClosestTarget()
    if target and target.Character then
        local part = GetAimPart(target.Character)

        if part then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, part.Position)
        end
    end
end)

-- UI
CombatTab:Toggle({
    Title = "Enable Aimbot",
    Default = false,
    Callback = function(v)
        AimbotEnabled = v
    end
})

CombatTab:Dropdown({
    Title = "Aim Bone",
    Values = {"Head", "Neck", "Torso"},
    Default = "Head",
    Callback = function(v)
        AimPart = v
    end
})

CombatTab:Toggle({
    Title = "Show FOV Circle",
    Default = true,
    Callback = function(v)
        FOVEnabled = v
    end
})

CombatTab:Toggle({
    Title = "Rainbow FOV",
    Default = false,
    Callback = function(v)
        RainbowFOV = v
    end
})

CombatTab:Section(
    {
        Title = "ESP"
    }
)

--// SETTINGS
local ESP_ENABLED = false

local ESP_SETTINGS = {
	Box = false,
	Line = false,
	Fill = false,
	HealthBar = false,
	TeamCheck = false,
	Color = Color3.fromRGB(255,0,0),
	LinePosition = "Up"
}

local RainbowEnabled = false
local hue = 0

local function GetRainbowColor()
	hue = (hue + 0.01) % 1
	return Color3.fromHSV(hue, 1, 1)
end

--// UI CONTROLS
CombatTab:Toggle({
    Title = "Enable ESP",
    Value = false,
    Callback = function(state)
        ESP_ENABLED = state
    end
})

CombatTab:Toggle({
    Title = "Rainbow ESP",
    Value = false,
    Callback = function(state)
        RainbowEnabled = state
    end
})

CombatTab:Toggle({
    Title = "Esp Box",
    Value = false,
    Callback = function(state)
        if not ESP_ENABLED then return end
        ESP_SETTINGS.Box = state
    end
})

CombatTab:Toggle({
    Title = "Esp Line",
    Value = false,
    Callback = function(state)
        if not ESP_ENABLED then return end
        ESP_SETTINGS.Line = state
    end
})

CombatTab:Toggle({
    Title = "Fill Box",
    Value = false,
    Callback = function(state)
        if not ESP_ENABLED then return end
        ESP_SETTINGS.Fill = state
    end
})

CombatTab:Toggle({
    Title = "Health Bar",
    Value = false,
    Callback = function(state)
        if not ESP_ENABLED then return end
        ESP_SETTINGS.HealthBar = state
    end
})

CombatTab:Dropdown({
    Title = "Line Position",
    Values = { "Up", "Down" },
    Value = "Up",
    Callback = function(option)
        ESP_SETTINGS.LinePosition = option
    end
})

--// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// STORAGE
local ESP_CONTAINER = {}

local function CreateESP(player)
	local Box = Drawing.new("Square")
	Box.Thickness = 1
	Box.Filled = false
	Box.Visible = false

	local Fill = Drawing.new("Square")
	Fill.Filled = true
	Fill.Transparency = 0.3
	Fill.Visible = false

	local Line = Drawing.new("Line")
	Line.Thickness = 1
	Line.Visible = false

	local HPBar = Drawing.new("Square")
	HPBar.Filled = true
	HPBar.Color = Color3.fromRGB(0,255,0)
	HPBar.Visible = false

	ESP_CONTAINER[player] = {
		Box = Box,
		Fill = Fill,
		Line = Line,
		HPBar = HPBar
	}
end

local function RemoveESP(player)
	if ESP_CONTAINER[player] then
		for _,v in pairs(ESP_CONTAINER[player]) do
			v:Remove()
		end
		ESP_CONTAINER[player] = nil
	end
end

-- init players
for _,player in pairs(Players:GetPlayers()) do
	if player ~= LocalPlayer then
		CreateESP(player)
	end
end

Players.PlayerAdded:Connect(function(player)
	if player ~= LocalPlayer then
		CreateESP(player)
	end
end)

Players.PlayerRemoving:Connect(RemoveESP)

RunService.RenderStepped:Connect(function()

	if not ESP_ENABLED then
		for _,esp in pairs(ESP_CONTAINER) do
			for _,v in pairs(esp) do
				v.Visible = false
			end
		end
		return
	end

	for player, esp in pairs(ESP_CONTAINER) do
		local char = player.Character

		if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") then

			local root = char.HumanoidRootPart
			local humanoid = char.Humanoid

			-- ❌ ไม่แสดงคนตาย
			if humanoid.Health <= 0 then
				for _,v in pairs(esp) do
					v.Visible = false
				end
			else

				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)

				if onScreen then
					local top = Camera:WorldToViewportPoint(root.Position + Vector3.new(0,3,0))
					local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))

					local height = math.abs(top.Y - bottom.Y)
					local width = height / 2

					-- Rainbow color
					local color = ESP_SETTINGS.Color
					if RainbowEnabled then
						color = GetRainbowColor()
					end

					-- BOX
					esp.Box.Color = color
					esp.Box.Size = Vector2.new(width, height)
					esp.Box.Position = Vector2.new(pos.X - width/2, pos.Y - height/2)
					esp.Box.Visible = ESP_SETTINGS.Box

					-- FILL
					esp.Fill.Color = color
					esp.Fill.Size = esp.Box.Size
					esp.Fill.Position = esp.Box.Position
					esp.Fill.Visible = ESP_SETTINGS.Fill

					-- LINE
					esp.Line.Color = color
					local fromY = (ESP_SETTINGS.LinePosition == "Up") and 0 or Camera.ViewportSize.Y
					esp.Line.From = Vector2.new(Camera.ViewportSize.X/2, fromY)
					esp.Line.To = Vector2.new(pos.X, pos.Y)
					esp.Line.Visible = ESP_SETTINGS.Line

					-- HEALTH BAR
					local healthPercent = humanoid.Health / humanoid.MaxHealth
					esp.HPBar.Size = Vector2.new(4, height * healthPercent)
					esp.HPBar.Position = Vector2.new(
						esp.Box.Position.X - 6,
						esp.Box.Position.Y + (height - height * healthPercent)
					)
					esp.HPBar.Visible = ESP_SETTINGS.HealthBar

				else
					for _,v in pairs(esp) do
						v.Visible = false
					end
				end
			end
		end
	end
end)

CombatTab:Section(
    {
        Title = "WALL HACK"
    }
)

local XrayEnabled = false
local SavedTransparency = {}

local function SetXray(state)
	XrayEnabled = state
	
	for _, obj in pairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			-- ไม่ทำกับตัวเรา
			if not obj:IsDescendantOf(LocalPlayer.Character) then
				
				if state then
					-- เปิด X-Ray
					if SavedTransparency[obj] == nil then
						SavedTransparency[obj] = obj.LocalTransparencyModifier
					end
					obj.LocalTransparencyModifier = 0.6
					
				else
					-- ปิด X-Ray
					if SavedTransparency[obj] ~= nil then
						obj.LocalTransparencyModifier = SavedTransparency[obj]
					end
				end
				
			end
		end
	end
end

-- ใส่ใน Toggle ของคุณ
CombatTab:Toggle({
    Title = "X-Ray Map",
    Desc = "",
    Value = false,
    Callback = function(v)
        SetXray(v)
    end
})

local Tab = Window:Tab({Title = "Other", Icon = "House"})

Tab:Section(
    {
        Title = "Boost"
    }
)

Tab:CreateButton({
    Name = "FPS Boost",
    Callback = function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Material = Enum.Material.Plastic
                v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end

        local lighting = game:GetService("Lighting")
        lighting.GlobalShadows = false
        lighting.FogEnd = 9e9
        lighting.Brightness = 0

        for _, v in pairs(lighting:GetChildren()) do
            if v:IsA("PostEffect") then
                v.Enabled = false
            end
        end

        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

        print("🚀 FPS Boost Enabled!")
    end
})
