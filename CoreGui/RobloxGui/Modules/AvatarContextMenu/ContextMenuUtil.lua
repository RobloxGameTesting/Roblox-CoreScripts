local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local CorePackages = game:GetService("CorePackages")

local isTenFootInterface = require(CorePackages.Workspace.Packages.AppCommonLib).isTenFootInterface

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local AvatarContextMenu = Modules:WaitForChild("AvatarContextMenu")
local ThemeHandler = require(AvatarContextMenu.ThemeHandler)
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.PlayerAdded:Wait()
	localPlayer = Players.LocalPlayer
end

local class = {}
class.__index = class

function class:GetHeadshotForPlayer(player)
	return "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
end

function class.HasOrGettingHeadShot(p, key): boolean
	return p.HeadShotUrlCache[key] ~= nil
end

function class:FindPlayerFromPart(part): Player?
	if part and part.Parent then
		local model = part
		while model and not model:IsA("Model") do
			model = model.Parent
		end
		if model then
			return Players:GetPlayerFromCharacter(model)
		end
	end
	return nil
end

function class:GetPlayerPosition(player)
	if player.Character then
		local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			return humanoidRootPart.Position
		end
	end
	return nil
end

local flag = true

function class:DisablePlayerMovement()
	if not flag then return end
	flag = false

	local function fn(_, userInputState)
		if userInputState == Enum.UserInputState.End then
			return Enum.ContextActionResult.Pass
		end
		return Enum.ContextActionResult.Sink
	end

	ContextActionService:BindCoreActionAtPriority(
		"AvatarContextMenuStopInput",
		fn,
		false,
		Enum.ContextActionPriority.Low.Value,
		Enum.PlayerActions.CharacterForward,
		Enum.PlayerActions.CharacterBackward,
		Enum.PlayerActions.CharacterLeft,
		Enum.PlayerActions.CharacterRight,
		Enum.PlayerActions.CharacterJump,
		Enum.UserInputType.Gamepad1,
		Enum.UserInputType.Gamepad2,
		Enum.UserInputType.Gamepad3,
		Enum.UserInputType.Gamepad4
	)
end

function class:EnablePlayerMovement()
	if flag then return end
	flag = true

	ContextActionService:UnbindCoreAction("AvatarContextMenuStopInput")
end

function class:GetFriendStatus(p)
	local success, result = pcall(function()
		return localPlayer:GetFriendStatus(p)
	end)
	if success then
		return result
	end
	return Enum.FriendStatus.NotFriend
end

local dict = {}
coroutine.wrap(function()
	local canChatWith = RobloxReplicatedStorage:WaitForChild("CanChatWith", math.huge)

	canChatWith.OnClientEvent:Connect(function(...)
		local args = { ... }

		if #args == 1 then
			local arg = args[1]

			for k, v in pairs(arg) do
				dict[k] = v
			end
		elseif #args == 2 then
			local arg = args[1]
			dict[arg] = args[2]
		end
	end)
end)()
function class:GetCanChatWith(player)
	if BlockingUtility:IsPlayerBlockedByUserId(player.UserId) then
		return false
	end
	if dict[player.UserId] ~= nil then
		return dict[player.UserId]
	end

	return true
end

local imageLabel = Instance.new("ImageLabel")
imageLabel.Image = ""
imageLabel.BackgroundTransparency = 1

local function MakeDefaultButton(name, size, callback, data)
	local imageButton = Instance.new("ImageButton")
	imageButton.Name = name
	imageButton.Image = data.ButtonImage
	imageButton.ScaleType = data.ButtonImageScaleType
	imageButton.SliceCenter = data.ButtonImageSliceCenter
	imageButton.BackgroundColor3 = data.ButtonColor
	imageButton.BackgroundTransparency = data.ButtonTransparency
	imageButton.AutoButtonColor = false
	imageButton.Size = size
	imageButton.ZIndex = 2
	imageButton.SelectionImageObject = imageLabel
	imageButton.BorderSizePixel = 0

	local underline = Instance.new("Frame")
	underline.Name = "Underline"
	underline.BackgroundColor3 = data.ButtonUnderlineColor
	underline.AnchorPoint = Vector2.new(0.5, 1)
	underline.BorderSizePixel = 0
	underline.Position = UDim2.new(0.5, 0, 1, 0)
	underline.Size = UDim2.new(0.95, 0, 0, 1)
	underline.Parent = imageButton

	if callback then
		imageButton.MouseButton1Click:Connect(function()
			callback(UserInputService:GetLastInputType())
		end)
	end

	local function isPointerInput(input): boolean -- 2 equivalent calls inferred from this helper
		return input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
	end

	local function selectButton() -- 3 equivalent calls inferred from this helper
		imageButton.BackgroundColor3 = data.ButtonHoverColor
		imageButton.BackgroundTransparency = data.ButtonHoverTransparency
	end

	local function deselectButton() -- 4 equivalent calls inferred from this helper
		imageButton.BackgroundColor3 = data.ButtonColor
		imageButton.BackgroundTransparency = data.ButtonTransparency
	end

	imageButton.InputBegan:Connect(function(input)
		if imageButton.Selectable and isPointerInput(input) then -- inferred equivalent call
			selectButton() -- inferred equivalent call
			input:GetPropertyChangedSignal("UserInputState"):connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					deselectButton() -- inferred equivalent call
				end
			end)
		end
	end)
	imageButton.InputEnded:Connect(function(input)
		if imageButton.Selectable and GuiService.SelectedCoreObject ~= imageButton and isPointerInput(input) then -- inferred equivalent call
			deselectButton() -- inferred equivalent call
		end
	end)

	imageButton.SelectionGained:Connect(function()
		selectButton() -- inferred equivalent call
	end)
	imageButton.SelectionLost:Connect(function()
		deselectButton() -- inferred equivalent call
	end)

	local _changedConnection = GuiService.Changed:Connect(function(kind)
		if kind ~= "SelectedCoreObject" then return end

		if GuiService.SelectedCoreObject == nil or GuiService.SelectedCoreObject ~= imageButton then
			deselectButton() -- inferred equivalent call
		elseif imageButton.Selectable then
			selectButton() -- inferred equivalent call
		end
	end)

	return imageButton
end

local function getViewportSize()
	while not workspace.CurrentCamera do
		workspace.Changed:Wait()
	end
	assert(workspace.CurrentCamera, "")

	while
		workspace.CurrentCamera.ViewportSize == Vector2.new(0, 0)
		or workspace.CurrentCamera.ViewportSize == Vector2.new(1, 1)
	do
		workspace.CurrentCamera.Changed:Wait()
	end

	return workspace.CurrentCamera.ViewportSize
end

local function isSmallTouchScreen() -- 1 equivalent call inferred from this helper
	local viewportSize = getViewportSize()
	return UserInputService.TouchEnabled and (viewportSize.Y < 500 or viewportSize.X < 700)
end

function class:MakeStyledButton(name, text, size, callback, data)
	local defaultButton = MakeDefaultButton(name, size, callback, data)

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name .. "TextLabel"
	textLabel.BackgroundTransparency = 1
	textLabel.BorderSizePixel = 0
	textLabel.Size = UDim2.new(1, 0, 1, -8)
	textLabel.Position = UDim2.new(0, 0, 0, 0)
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	textLabel.Font = data.Font
	textLabel.TextSize = 24 * data.TextScale
	if isSmallTouchScreen() then -- inferred equivalent call
		textLabel.TextSize = 18 * data.TextScale
	elseif isTenFootInterface() then
		textLabel.TextSize = 36 * data.TextScale
	end
	textLabel.Text = text
	textLabel.TextScaled = true
	textLabel.TextWrapped = true
	textLabel.ZIndex = 2
	textLabel.Parent = defaultButton

	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint", textLabel)
	uiTextSizeConstraint.MaxTextSize = textLabel.TextSize

	return defaultButton, textLabel
end

function class.new()
	return setmetatable({}, class)
end

return class.new()