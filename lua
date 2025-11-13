local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

-- Rayfield Key System Configuration
local Window = Rayfield:CreateWindow({
    Name = "KFC Hub",
    LoadingTitle = "Loading ScriptHub...",
    LoadingSubtitle = "by @DudesCreations",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "ScriptHubConfigs",
        FileName = "KFC_Hub_Settings"
    },
    KeySystem = true, -- Enable key system
    KeySettings = {
        Title = "KFC Hub - Authentication",
        Subtitle = "Enter your key to access the hub",
        Note = "Please Enter (iamnotabot) to access this hub.",
        FileName = "KFC_Hub_Key",
        SaveKey = true,
        GrabKeyFromSite = false, -- Set to true if you have a key site
        Key = {"iamnotabot", "KFC-HUB-2024", "PREMIUM-ACCESS"} -- Multiple valid keys
    }
})

-- Only execute the main script if key is valid
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

-- Globals
getgenv().AimbotEnabled = false
getgenv().AimbotLocking = false
getgenv().ESPEnabled = false
getgenv().TracersEnabled = false
getgenv().ChamsEnabled = false
getgenv().ESPColor = Color3.fromRGB(120, 81, 169)
getgenv().FOVRadius = 150
getgenv().FOVEnabled = false
getgenv().LockedPlayer = nil

-- Gameplay globals
getgenv().BhopEnabled = false
getgenv().InfJumpEnabled = false
getgenv().WalkSpeedValue = 16
getgenv().JumpPowerValue = 50

-- Utility globals
getgenv().ShowPing = false
getgenv().ShowFPS = false

-- Fun globals
getgenv().RainbowESP = false

-- Protection globals
getgenv().AntiAFK = false
getgenv().SafeMode = false
getgenv().AntiAFKConn = nil

-- Cosmetic globals
getgenv().CrosshairEnabled = false
getgenv().CrosshairColor = Color3.fromRGB(255, 255, 255)

-- Stats globals
getgenv().ShowPlayerStats = false

local ESPObjects = {}
local StatDraw = {FPS = nil, PING = nil}
local Crosshair = {H = nil, V = nil}

-- FOV Circle
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Radius = getgenv().FOVRadius
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Thickness = 1
FOVCircle.Filled = false
FOVCircle.Transparency = 1

RunService.RenderStepped:Connect(function()
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
	FOVCircle.Position = center
	FOVCircle.Radius = getgenv().FOVRadius
	FOVCircle.Visible = getgenv().FOVEnabled
end)

local function getClosestPlayerInFOV()
	local closest, shortest = nil, math.huge
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LP and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local rootPos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
			if onScreen then
				local screenPos = Vector2.new(rootPos.X, rootPos.Y)
				local dist = (screenPos - center).Magnitude
				if dist < shortest and dist <= getgenv().FOVRadius then
					shortest = dist
					closest = player
				end
			end
		end
	end

	return closest
end

-- Aimbot
RunService.RenderStepped:Connect(function()
	if getgenv().SafeMode then return end
	if getgenv().AimbotEnabled and getgenv().FOVEnabled and getgenv().AimbotLocking then
		local target = getgenv().LockedPlayer or getClosestPlayerInFOV()
		if target and target.Character and target.Character:FindFirstChild("Head") then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
		end
	end
end)

-- Lock key
UIS.InputBegan:Connect(function(input, gp)
	if input.KeyCode == Enum.KeyCode.Q then
		getgenv().AimbotLocking = true
	end
end)
UIS.InputEnded:Connect(function(input, gp)
	if input.KeyCode == Enum.KeyCode.Q then
		getgenv().AimbotLocking = false
	end
end)

-- Rainbow ESP
task.spawn(function()
	while true do
		task.wait(0.05)
		if getgenv().RainbowESP then
			local t = tick() * 0.5
			local r = math.clamp(math.sin(t) * 0.5 + 0.5, 0, 1)
			local g = math.clamp(math.sin(t + 2) * 0.5 + 0.5, 0, 1)
			local b = math.clamp(math.sin(t + 4) * 0.5 + 0.5, 0, 1)
			getgenv().ESPColor = Color3.new(r, g, b)
		end
	end
end)

-- ESP / Tracers / Chams refresh every 0.1s
task.spawn(function()
	while true do
		task.wait(0.1)
		if getgenv().SafeMode then
			for _, objs in pairs(ESPObjects) do
				if objs.Highlight then objs.Highlight.Enabled = false end
				if objs.TracerLine then objs.TracerLine.Visible = false end
			end
		else
			for _, player in pairs(Players:GetPlayers()) do
				if player ~= LP and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
					local char = player.Character

					-- ESP Highlight
					if getgenv().ESPEnabled then
						if not ESPObjects[player] then ESPObjects[player] = {} end
						if not ESPObjects[player].Highlight then
							local highlight = Instance.new("Highlight")
							highlight.Name = "ESPHighlight"
							highlight.FillColor = getgenv().ESPColor
							highlight.FillTransparency = 0.5
							highlight.OutlineTransparency = 1
							highlight.Adornee = char
							highlight.Parent = CoreGui
							ESPObjects[player].Highlight = highlight
						else
							local h = ESPObjects[player].Highlight
							h.Enabled = true
							h.FillColor = getgenv().ESPColor
							h.Adornee = char
						end
					else
						if ESPObjects[player] and ESPObjects[player].Highlight then
							ESPObjects[player].Highlight.Enabled = false
						end
					end

					-- Tracers
					if getgenv().TracersEnabled then
						if not ESPObjects[player] then ESPObjects[player] = {} end
						if not ESPObjects[player].TracerLine then
							local line = Drawing.new("Line")
							ESPObjects[player].TracerLine = line
						end
						local rootPos, onScreen = Camera:WorldToViewportPoint(char.HumanoidRootPart.Position)
						if onScreen then
							local line = ESPObjects[player].TracerLine
							line.Visible = true
							line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
							line.To = Vector2.new(rootPos.X, rootPos.Y)
							line.Color = getgenv().ESPColor
							line.Thickness = 1
						else
							ESPObjects[player].TracerLine.Visible = false
						end
					else
						if ESPObjects[player] and ESPObjects[player].TracerLine then
							ESPObjects[player].TracerLine.Visible = false
						end
					end

					-- Chams
					if getgenv().ChamsEnabled then
						for _, part in pairs(char:GetChildren()) do
							if part:IsA("BasePart") and not part:FindFirstChild("ChamBox") then
								local box = Instance.new("BoxHandleAdornment")
								box.Name = "ChamBox"
								box.Adornee = part
								box.Size = part.Size
								box.Color3 = getgenv().ESPColor
								box.Transparency = 0.5
								box.AlwaysOnTop = true
								box.ZIndex = 5
								box.Parent = part
							elseif part:IsA("BasePart") and part:FindFirstChild("ChamBox") then
								part.ChamBox.Color3 = getgenv().ESPColor
							end
						end
					else
						for _, part in pairs(char:GetChildren()) do
							if part:IsA("BasePart") and part:FindFirstChild("ChamBox") then
								part.ChamBox:Destroy()
							end
						end
					end
				end
			end
		end

		-- Cleanup for players who left
		for trackedPlayer, objs in pairs(ESPObjects) do
			if typeof(trackedPlayer) ~= "Instance" or trackedPlayer.Parent == nil then
				if objs.Highlight then objs.Highlight:Destroy() end
				if objs.TracerLine then objs.TracerLine.Visible = false end
				ESPObjects[trackedPlayer] = nil
			end
		end
	end
end)

-- Crosshair draw
local function ensureCrosshair()
	if not Crosshair.H then
		Crosshair.H = Drawing.new("Line")
		Crosshair.H.Thickness = 1
	end
	if not Crosshair.V then
		Crosshair.V = Drawing.new("Line")
		Crosshair.V.Thickness = 1
	end
end

RunService.RenderStepped:Connect(function()
	if getgenv().CrosshairEnabled and not getgenv().SafeMode then
		ensureCrosshair()
		local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
		local size = 10
		Crosshair.H.Visible = true
		Crosshair.H.Color = getgenv().CrosshairColor
		Crosshair.H.From = Vector2.new(center.X - size, center.Y)
		Crosshair.H.To = Vector2.new(center.X + size, center.Y)
		Crosshair.V.Visible = true
		Crosshair.V.Color = getgenv().CrosshairColor
		Crosshair.V.From = Vector2.new(center.X, center.Y - size)
		Crosshair.V.To = Vector2.new(center.X, center.Y + size)
	else
		if Crosshair.H then Crosshair.H.Visible = false end
		if Crosshair.V then Crosshair.V.Visible = false end
	end
end)

-- FPS & Ping display
local last = tick()
RunService.RenderStepped:Connect(function()
	if getgenv().ShowFPS or getgenv().ShowPing then
		local now = tick()
		local dt = now - last
		last = now
		local fps = math.max(1, math.floor(1 / math.max(dt, 1/120)))

		if getgenv().ShowFPS then
			if not StatDraw.FPS then
				StatDraw.FPS = Drawing.new("Text")
				StatDraw.FPS.Size = 16
				StatDraw.FPS.Color = Color3.new(1, 1, 1)
				StatDraw.FPS.Position = Vector2.new(10, 10)
			end
			StatDraw.FPS.Visible = true
			StatDraw.FPS.Text = "FPS: " .. fps
		else
			if StatDraw.FPS then StatDraw.FPS.Visible = false end
		end

		if getgenv().ShowPing then
			local ping = 0
			local statsSvc = stats and stats()
			if statsSvc and statsSvc.Network and statsSvc.Network.ServerStatsItem and statsSvc.Network.ServerStatsItem["Data Ping"] then
				local ok, val = pcall(function() return statsSvc.Network.ServerStatsItem["Data Ping"]:GetValue() end)
				if ok and val then ping = math.floor(val) end
			end
			if not StatDraw.PING then
				StatDraw.PING = Drawing.new("Text")
				StatDraw.PING.Size = 16
				StatDraw.PING.Color = Color3.new(1, 1, 1)
				StatDraw.PING.Position = Vector2.new(10, 30)
			end
			StatDraw.PING.Visible = true
			StatDraw.PING.Text = "Ping: " .. ping .. " ms"
		else
			if StatDraw.PING then StatDraw.PING.Visible = false end
		end
	else
		if StatDraw.FPS then StatDraw.FPS.Visible = false end
		if StatDraw.PING then StatDraw.PING.Visible = false end
	end
end)

-- Bunny hop & Infinite jump
UIS.JumpRequest:Connect(function()
	if getgenv().InfJumpEnabled and not getgenv().SafeMode then
		local hum = LP.Character and LP.Character:FindFirstChildWhichIsA("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

RunService.RenderStepped:Connect(function()
	if getgenv().BhopEnabled and not getgenv().SafeMode then
		local hum = LP.Character and LP.Character:FindFirstChildWhichIsA("Humanoid")
		if hum and hum.FloorMaterial ~= Enum.Material.Air then
			hum.Jump = true
		end
	end
end)

-- WalkSpeed & JumpPower applier
task.spawn(function()
	while true do
		task.wait(0.2)
		local hum = LP.Character and LP.Character:FindFirstChildWhichIsA("Humanoid")
		if hum then
			if not getgenv().SafeMode then
				hum.WalkSpeed = getgenv().WalkSpeedValue
				hum.JumpPower = getgenv().JumpPowerValue
			else
				hum.WalkSpeed = 16
				hum.JumpPower = 50
			end
		end
	end
end)

-- UI Tabs (only created after successful key authentication)

-- Main
local MainTab = Window:CreateTab("Main", 4483362458)
MainTab:CreateToggle({Name = "Enable Aimbot", CurrentValue = false, Flag = "AimbotToggle", Callback = function(s) getgenv().AimbotEnabled = s end})
MainTab:CreateToggle({Name = "Toggle FOV (Required for Aimbot)", CurrentValue = false, Flag = "FOVToggle", Callback = function(s) getgenv().FOVEnabled = s end})
MainTab:CreateSlider({Name = "FOV Radius", Range = {50, 500}, Increment = 10, CurrentValue = getgenv().FOVRadius, Callback = function(v) getgenv().FOVRadius = v end})

-- Visuals
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
VisualsTab:CreateToggle({Name = "Enable ESP", CurrentValue = false, Flag = "ESPToggle", Callback = function(s) getgenv().ESPEnabled = s end})
VisualsTab:CreateColorPicker({Name = "ESP Color", Flag = "ESPColor", Color = getgenv().ESPColor, Callback = function(c) getgenv().ESPColor = c end})
VisualsTab:CreateToggle({Name = "Enable Tracers", CurrentValue = false, Flag = "TracersToggle", Callback = function(s) getgenv().TracersEnabled = s end})
VisualsTab:CreateToggle({Name = "Enable Chams", CurrentValue = false, Flag = "ChamsToggle", Callback = function(s) getgenv().ChamsEnabled = s end})
VisualsTab:CreateToggle({Name = "Rainbow ESP", CurrentValue = false, Flag = "RainbowESPToggle", Callback = function(s) getgenv().RainbowESP = s end})

-- Other
local OtherTab = Window:CreateTab("Other", 4483362458)
OtherTab:CreateParagraph({Title = "Note", Content = "Aimbot only works when FOV is toggled ON. Hold Q to lock."})

local function getPlayerNames()
	local names = {}
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LP then table.insert(names, p.Name) end
	end
	table.sort(names)
	return names
end

local PlayerDropdown = OtherTab:CreateDropdown({
	Name = "Lock onto Player",
	Options = getPlayerNames(),
	CurrentOption = nil,
	MultipleOptions = false,
	Flag = "PlayerLock",
	Callback = function(selected)
		getgenv().LockedPlayer = nil
		for _, p in pairs(Players:GetPlayers()) do
			if p.Name == selected then getgenv().LockedPlayer = p break end
		end
	end
})

local function refreshDropdown()
	if PlayerDropdown and PlayerDropdown.Set then
		PlayerDropdown:Set(getPlayerNames())
	end
	if getgenv().LockedPlayer and (not getgenv().LockedPlayer.Parent) then
		getgenv().LockedPlayer = nil
	end
end
Players.PlayerAdded:Connect(refreshDropdown)
Players.PlayerRemoving:Connect(function(p)
	refreshDropdown()
	if ESPObjects[p] then
		if ESPObjects[p].Highlight then ESPObjects[p].Highlight:Destroy() end
		if ESPObjects[p].TracerLine then ESPObjects[p].TracerLine.Visible = false end
		ESPObjects[p] = nil
	end
end)
refreshDropdown()

-- Gameplay
local GameplayTab = Window:CreateTab("Gameplay", 4483362458)
GameplayTab:CreateToggle({Name = "Bunny Hop", CurrentValue = false, Flag = "BhopToggle", Callback = function(s) getgenv().BhopEnabled = s end})
GameplayTab:CreateToggle({Name = "Infinite Jump", CurrentValue = false, Flag = "InfJumpToggle", Callback = function(s) getgenv().InfJumpEnabled = s end})
GameplayTab:CreateSlider({Name = "WalkSpeed", Range = {16, 100}, Increment = 1, CurrentValue = getgenv().WalkSpeedValue, Callback = function(v) getgenv().WalkSpeedValue = v end})
GameplayTab:CreateSlider({Name = "JumpPower", Range = {50, 150}, Increment = 1, CurrentValue = getgenv().JumpPowerValue, Callback = function(v) getgenv().JumpPowerValue = v end})

-- Utility
local UtilityTab = Window:CreateTab("Utility", 4483362458)
UtilityTab:CreateButton({Name = "Rejoin Server", Callback = function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end})
UtilityTab:CreateButton({Name = "Server Hop (Random)", Callback = function()
	TeleportService:Teleport(game.PlaceId, LP)
end})
UtilityTab:CreateToggle({Name = "Show FPS", CurrentValue = false, Flag = "ShowFPS", Callback = function(s) getgenv().ShowFPS = s end})
UtilityTab:CreateToggle({Name = "Show Ping", CurrentValue = false, Flag = "ShowPing", Callback = function(s) getgenv().ShowPing = s end})

-- Fun
local FunTab = Window:CreateTab("Fun", 4483362458)
FunTab:CreateToggle({Name = "Rainbow ESP (mirror)", CurrentValue = false, Flag = "RainbowESPToggle2", Callback = function(s) getgenv().RainbowESP = s end})
FunTab:CreateParagraph({Title = "Effects", Content = "Add your own effects here (trails, animations, scaling). Placeholder for customization."})

-- Protection
local ProtectionTab = Window:CreateTab("Protection", 4483362458)
ProtectionTab:CreateToggle({Name = "Anti-AFK", CurrentValue = false, Flag = "AntiAFKToggle", Callback = function(s)
	getgenv().AntiAFK = s
	if s then
		if getgenv().AntiAFKConn then getgenv().AntiAFKConn:Disconnect() end
		getgenv().AntiAFKConn = LP.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			task.wait(0.1)
			vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		end)
	else
		if getgenv().AntiAFKConn then getgenv().AntiAFKConn:Disconnect() getgenv().AntiAFKConn = nil end
	end
end})
ProtectionTab:CreateToggle({Name = "Safe Mode (disable features quickly)", CurrentValue = false, Flag = "SafeModeToggle", Callback = function(s) getgenv().SafeMode = s end})

-- Cosmetic
local CosmeticTab = Window:CreateTab("Cosmetic", 4483362458)
CosmeticTab:CreateToggle({Name = "Custom Crosshair", CurrentValue = false, Flag = "CrosshairToggle", Callback = function(s) getgenv().CrosshairEnabled = s end})
CosmeticTab:CreateColorPicker({Name = "Crosshair Color", Flag = "CrosshairColor", Color = getgenv().CrosshairColor, Callback = function(c) getgenv().CrosshairColor = c end})
CosmeticTab:CreateParagraph({Title = "Screen Effects", Content = "Add night vision / thermal / blur effects here. Placeholder for future."})

-- Stats
local StatsTab = Window:CreateTab("Stats", 4483362458)
StatsTab:CreateToggle({Name = "Show Player Stats (experimental)", CurrentValue = false, Flag = "PlayerStatsToggle", Callback = function(s) getgenv().ShowPlayerStats = s end})
StatsTab:CreateParagraph({Title = "Info", Content = "FPS and Ping toggles are in Utility. Player stats can be expanded with team/health readouts."})

-- 🔥 AUTO KFC THEME (no pickers / no dropdowns)

-- Accent Color
getgenv().AccentColor = Color3.fromRGB(220, 38, 38) -- KFC Red

-- Apply it across visuals
getgenv().ESPColor = getgenv().AccentColor
getgenv().CrosshairColor = getgenv().AccentColor
FOVCircle.Color = getgenv().AccentColor

-- Try to brand Rayfield UI
pcall(function()
	Window:SetTitle("🍗 KFC Hub")
	Window:SetLoadingTitle("Frying Scripts...")
	Window:SetLoadingSubtitle("Taste The Aim Difference™")
end)

-- Optional: toast message on load
Rayfield:Notify({
	Title = "KFC Mode Loaded 🍗",
	Content = "Welcome to the Colonel’s favorite script hub.",
	Duration = 4
})

