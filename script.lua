--// Optimized Hitbox Expander by zx & vcsk0 | Combined Version

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

getgenv().Walkspeed = game:GetService("Players").LocalPlayer.Character.Humanoid.WalkSpeed
getgenv().Jumppower = game:GetService("Players").LocalPlayer.Character.Humanoid.JumpPower

local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Lighting = game:GetService("Lighting")

--// Globals
getgenv().HitboxEnabled = false
getgenv().TeamCheck = false
getgenv().HitboxSize = 15
getgenv().HitboxTransparency = 0.9
getgenv().HitboxVisible = true

getgenv().LoopFOVEnabled = false
getgenv().TargetFOV = 90

getgenv().CFrameWalkEnabled = false
getgenv().CFrameWalkSpeed = 3

--// Cache
local hrpCache = {}

local function updateHitbox(player, hrp)
	if not hrp then return end
	if not getgenv().HitboxEnabled then
		hrp.Size = Vector3.new(2,2,1)
		hrp.Transparency = 1
		hrp.Material = Enum.Material.Plastic
		hrp.CanCollide = false
		return
	end

	local apply = true
	if getgenv().TeamCheck and player.Team == LocalPlayer.Team then
		apply = false
	end

	if apply then
		hrp.Size = Vector3.new(getgenv().HitboxSize, getgenv().HitboxSize, getgenv().HitboxSize)
		hrp.Transparency = getgenv().HitboxVisible and getgenv().HitboxTransparency or 1
		hrp.Material = getgenv().HitboxVisible and Enum.Material.Neon or Enum.Material.Plastic
		hrp.BrickColor = BrickColor.new("Really black")
		hrp.CanCollide = false
	else
		hrp.Size = Vector3.new(2,2,1)
		hrp.Transparency = 1
		hrp.Material = Enum.Material.Plastic
	end
end

local function updateAllHitboxes()
	for player, hrp in pairs(hrpCache) do
		updateHitbox(player, hrp)
	end
end

local function cachePlayerHRP(player)
	if player == LocalPlayer then return end
	local function setup(char)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		if hrp then
			hrpCache[player] = hrp
			updateHitbox(player, hrp)
		end
	end
	if player.Character then
		setup(player.Character)
	end
	player.CharacterAdded:Connect(setup)
	player.CharacterRemoving:Connect(function()
		hrpCache[player] = nil
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	cachePlayerHRP(p)
end
Players.PlayerAdded:Connect(cachePlayerHRP)
Players.PlayerRemoving:Connect(function(p)
	hrpCache[p] = nil
end)

--// UI Setup
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Vcsk/UI-Library/main/Source/MyUILib(Unamed).lua"))()
local Window = Library:Create("Hitbox Expander")

local HomeTab = Window:Tab("Home","rbxassetid://10888331510")
local PlayerTab = Window:Tab("Self","rbxassetid://12296135476")
local MiscTab = Window:Tab("Misc","rbxassetid://12308581351")

HomeTab:InfoLabel("Reworked with Optimized Hitbox Logic")

HomeTab:Section("Settings")

HomeTab:TextBox("Hitbox Size", function(value)
	local num = tonumber(value)
	if num and num > 0 then
		getgenv().HitboxSize = num
		updateAllHitboxes()
	end
end)

HomeTab:TextBox("Hitbox Transparency", function(number)
	local num = tonumber(number)
	if num and num >= 0 and num <= 1 then
		getgenv().HitboxTransparency = num
		updateAllHitboxes()
	end
end)

HomeTab:Section("Main")

HomeTab:Toggle("Hitbox Enabled", function(state)
	getgenv().HitboxEnabled = state
	updateAllHitboxes()
end)

HomeTab:Toggle("Hitbox Visibility", function(state)
	getgenv().HitboxVisible = state
	updateAllHitboxes()
end)

HomeTab:Toggle("Team Check", function(state)
	getgenv().TeamCheck = state
	updateAllHitboxes()
end)

--// Player Tab
PlayerTab:Section("Reg Movement")

PlayerTab:TextBox("WalkSpeed", function(value)
    getgenv().Walkspeed = value
    pcall(function()
        LocalPlayer.Character.Humanoid.WalkSpeed = value
    end)
end)

PlayerTab:Toggle("Loop WalkSpeed", function(state)
    getgenv().loopW = state
    RunService.Heartbeat:Connect(function()
        if loopW == true then
            pcall(function()
                LocalPlayer.Character.Humanoid.WalkSpeed = Walkspeed
            end)
        end
    end)
end)

--// CFrame Walk Section
PlayerTab:Section("CF Movement")

local cframeConn

PlayerTab:Slider("CFrame Speed", 1, 10, function(v)
	getgenv().CFrameWalkSpeed = v
end)

PlayerTab:Toggle("CFrame Walk", function(state)
	getgenv().CFrameWalkEnabled = state

	if state then
		if cframeConn then cframeConn:Disconnect() end
		cframeConn = RunService.Heartbeat:Connect(function()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.MoveDirection.Magnitude > 0 then
				root.CFrame = root.CFrame + hum.MoveDirection * getgenv().CFrameWalkSpeed / 10
			end
		end)
	else
		if cframeConn then
			cframeConn:Disconnect()
			cframeConn = nil
		end
	end
end)

--// FOV Section
PlayerTab:Section("FOV")

local loopConn

PlayerTab:Slider("FOV", 70, 120, function(v)
	getgenv().TargetFOV = v
	if not getgenv().LoopFOVEnabled then
		Camera.FieldOfView = v
	end
end)

PlayerTab:Toggle("Loop FOV", function(state)
	getgenv().LoopFOVEnabled = state

	if state then
		if loopConn then loopConn:Disconnect() end
		loopConn = RunService.Heartbeat:Connect(function()
			pcall(function()
				Camera.FieldOfView = getgenv().TargetFOV
			end)
		end)
	else
		if loopConn then
			loopConn:Disconnect()
			loopConn = nil
		end
	end
end)

--// Misc Tab
MiscTab:Button("Rejoin", function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
end)

MiscTab:InfoLabel("Wait 3-10 seconds")

MiscTab:Toggle("Character Highlight", function(state)
getgenv().enabled = state --Toggle on/off
getgenv().filluseteamcolor = true --Toggle fill color using player team color on/off
getgenv().outlineuseteamcolor = true --Toggle outline color using player team color on/off
getgenv().fillcolor = Color3.new(0, 0, 0) --Change fill color, no need to edit if using team color
getgenv().outlinecolor = Color3.new(1, 1, 1) --Change outline color, no need to edit if using team color
getgenv().filltrans = 0.5 --Change fill transparency
getgenv().outlinetrans = 0.5 --Change outline transparency

loadstring(game:HttpGet("https://raw.githubusercontent.com/Vcsk/RobloxScripts/main/Highlight-ESP.lua"))()
end)

MiscTab:Keybind("Toggle GUI", Enum.KeyCode.Insert, function()
	Library:ToggleUI()
end)

MiscTab:InfoLabel("Use Insert to toggle UI visibility.")

print("[Hitbox Expander] Optimized version with CFrame Walk loaded successfully.")