local color = Color3.new(228 / 255, 236 / 255, 246 / 255)
local color2 = Color3.new(1, 28 / 255, 0)
local color3 = Color3.new(250 / 255, 235 / 255, 0)
local color4 = Color3.new(27 / 255, 252 / 255, 107 / 255)

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local healthbarContainer = Instance.new("Frame")
healthbarContainer.Name = "HealthbarContainer"
healthbarContainer.BackgroundTransparency = 1
healthbarContainer.Size = UDim2.new(1, 0, 1, 0)

local healthbarBack = Instance.new("ImageLabel")
healthbarBack.ImageColor3 = color
healthbarBack.BackgroundTransparency = 1
healthbarBack.ScaleType = Enum.ScaleType.Slice
healthbarBack.SliceCenter = Rect.new(10, 10, 10, 10)
healthbarBack.Name = "HealthbarBack"
healthbarBack.Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png"
healthbarBack.Size = UDim2.new(1, 0, 0.3, 0)
healthbarBack.Position = UDim2.new(0, 0, 0.7, 0)
healthbarBack.Parent = healthbarContainer

local healthbarFill = Instance.new("ImageLabel")
healthbarFill.ImageColor3 = color4
healthbarFill.BackgroundTransparency = 1
healthbarFill.ScaleType = Enum.ScaleType.Slice
healthbarFill.SliceCenter = Rect.new(10, 10, 10, 10)
healthbarFill.Size = UDim2.new(1, 0, 1, 0)
healthbarFill.Position = UDim2.new(0, 0, 0, 0)
healthbarFill.Name = "HealthbarFill"
healthbarFill.Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png"
healthbarFill.Parent = healthbarBack

local playerName = Instance.new("TextLabel")
playerName.Name = "PlayerName"
playerName.BackgroundTransparency = 1
playerName.TextColor3 = Color3.new(1, 1, 1)
playerName.Text = ""
playerName.Font = Enum.Font.SourceSansBold
playerName.FontSize = Enum.FontSize.Size24
playerName.TextXAlignment = Enum.TextXAlignment.Left
playerName.Size = UDim2.new(1, 0, 0, 14)
playerName.Parent = healthbarContainer

local function Color3ToVec3(color): Vector3 -- 3 equivalent calls inferred from this helper
	return Vector3.new(color.r, color.g, color.b)
end

local function FindChildOfType(character, className)
	for _, child in pairs(character:GetChildren()) do
		if child:IsA(className) then
			return child
		end
	end
end

local v = {
	[Color3ToVec3(color2)] = 0.1, -- inferred equivalent call
	[Color3ToVec3(color3)] = 0.5, -- inferred equivalent call
	[Color3ToVec3(color4)] = 0.8, -- inferred equivalent call
}

local function HealthbarColorTransferFunction(healthRatio): Color3
	if healthRatio <= 0.1 then
		return color2
	elseif healthRatio >= 0.8 then
		return color4
	end

	local sum = Vector3.zero
	local sum2 = 0
	for i, v2 in pairs(v) do
		local difference = healthRatio - v2
		if difference == 0 then
			return Color3.new(i.x, i.y, i.z)
		end
		local v3 = 1 / (difference * difference)
		sum += v3 * i
		sum2 += v3
	end

	local vector = sum / sum2
	return Color3.new(vector.x, vector.y, vector.z)
end

local function UpdateHealth(instance) -- 2 equivalent calls inferred from this helper
	local healthRatio = instance.Health / instance.MaxHealth
	if healthRatio ~= healthRatio then
		healthRatio = 1
	end
	healthbarFill.ImageColor3 = HealthbarColorTransferFunction(healthRatio)
	healthbarFill.Size = UDim2.new(healthRatio, 0, 1, 0)
end

local healthChangedConnection
local ancestryChangedConnection
local function RegisterHumanoid(instance)
	if ancestryChangedConnection then
		ancestryChangedConnection:disconnect()
		ancestryChangedConnection = nil
	end
	if healthChangedConnection then
		healthChangedConnection:disconnect()
		healthChangedConnection = nil
	end

	if instance then
		ancestryChangedConnection = instance.AncestryChanged:connect(function(instance2, parent)
			local localPlayer = Players.LocalPlayer
			if instance2 == instance and (not localPlayer or parent ~= localPlayer.Character) then
				RegisterHumanoid(nil)
			end
		end)
		healthChangedConnection = instance.HealthChanged:connect(function()
			UpdateHealth(instance) -- inferred equivalent call
		end)
		UpdateHealth(instance) -- inferred equivalent call
	end
end

local function OnCharacterChildAdded(humanoid)
	local localPlayer = Players.LocalPlayer
	if localPlayer and humanoid.Parent == localPlayer.Character and humanoid:IsA("Humanoid") then
		RegisterHumanoid(humanoid)
	end
end

local childAddedConnection
local function OnCharacterAdded(character) -- 1 equivalent call inferred from this helper
	local childOfType = FindChildOfType(character, "Humanoid")
	if childOfType then
		RegisterHumanoid(childOfType)
	end

	if childAddedConnection then
		childAddedConnection:disconnect()
		childAddedConnection = nil
	end
	childAddedConnection = character.ChildAdded:connect(OnCharacterChildAdded)
end

local function OnPlayerAdded(player) -- 2 equivalent calls inferred from this helper
	playerName.Text = player.Name

	player.CharacterAdded:connect(OnCharacterAdded)
	if player.Character then
		OnCharacterAdded(player.Character) -- inferred equivalent call
	end
end

if Players.LocalPlayer then
	OnPlayerAdded(Players.LocalPlayer) -- inferred equivalent call
else
	spawn(function()
		while not Players.LocalPlayer do
			Players.ChildAdded:wait()
		end
		OnPlayerAdded(Players.LocalPlayer) -- inferred equivalent call
	end)
end

local Healthbar3D = {
	ModuleName = "Healthbar",
	KeepVRTopbarOpen = false,
	VRIsExclusive = false,
	VRClosesNonExclusive = false,
}
local coreGuiChangedSignalConnection, eventConnection, eventConnection2
local function OnVREnabled(kind: string)
	if kind == "VREnabled" then
		if UserInputService.VREnabled then
			local vrHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
			local panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D

			local healthbar = panel3D.Get("Healthbar")
			healthbar:ResizeStuds(1.5, 0.25, 128)
			healthbar:SetType(panel3D.Type.Fixed, { CFrame = CFrame.new(0, 0, -5) })
			healthbar:SetVisible(true)

			function healthbar:PreUpdate(_, _, _, _)
				local backpack = panel3D.Get("Backpack") or panel3D.Get("Topbar3D")
				local topbar3D = panel3D.Get("Topbar3D")
				if backpack and topbar3D then
					self.localCF = (backpack.localCF or CFrame.new())
						* CFrame.new(
							math.max(topbar3D.width, backpack.width) / 2 - healthbar.width / 2 - 0.11,
							0.25,
							0.1
						)
				end
			end

			function healthbar:CalculateTransparency(): number
				local backpack = panel3D.Get("Backpack")
				local topbar3D = panel3D.Get("Topbar3D")
				local minTransparency = math.min(
					backpack and backpack:IsVisible() and backpack:CalculateTransparency() or 1,
					topbar3D and topbar3D:IsVisible() and topbar3D:CalculateTransparency() or 1
				)

				healthbarBack.ImageTransparency = minTransparency
				healthbarFill.ImageTransparency = minTransparency
				playerName.TextTransparency = minTransparency

				return minTransparency
			end

			local flag = false
			local function UpdateExclusivePanelOpen() -- 3 equivalent calls inferred from this helper
				for _, openedModule in pairs(vrHub:GetOpenedModules()) do
					if openedModule.VRIsExclusive then
						flag = true
						return
					end
				end
				flag = false
			end

			local function CalculateVisibility() -- 4 equivalent calls inferred from this helper
				return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Health) and not flag
			end

			coreGuiChangedSignalConnection = StarterGui.CoreGuiChangedSignal:connect(function()
				healthbar:SetVisible(CalculateVisibility()) -- inferred equivalent call
			end)

			eventConnection = vrHub.ModuleOpened.Event:connect(function(_)
				UpdateExclusivePanelOpen() -- inferred equivalent call
				healthbar:SetVisible(CalculateVisibility()) -- inferred equivalent call
			end)
			eventConnection2 = vrHub.ModuleClosed.Event:connect(function(_)
				UpdateExclusivePanelOpen() -- inferred equivalent call
				healthbar:SetVisible(CalculateVisibility()) -- inferred equivalent call
			end)

			UpdateExclusivePanelOpen() -- inferred equivalent call

			healthbar:SetVisible(CalculateVisibility()) -- inferred equivalent call
			healthbarContainer.Parent = healthbar:GetGUI()

			vrHub:RegisterModule(Healthbar3D)
			return
		end
		if coreGuiChangedSignalConnection then
			coreGuiChangedSignalConnection:disconnect()
			coreGuiChangedSignalConnection = nil
		end
		if eventConnection then
			eventConnection:disconnect()
			eventConnection = nil
		end
		if eventConnection2 then
			eventConnection2:disconnect()
			eventConnection2 = nil
		end
		healthbarContainer.Parent = nil
	end
end

UserInputService.Changed:connect(OnVREnabled)
if UserInputService.VREnabled then
	OnVREnabled("VREnabled")
end

return Healthbar3D