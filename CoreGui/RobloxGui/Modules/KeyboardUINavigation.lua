local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local SendNotificationInfo = RobloxGui:WaitForChild("SendNotificationInfo")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local playerGui

local function LocalizedGetString(p, p2) -- 2 equivalent calls inferred from this helper
	pcall(function()
		p2 = RobloxTranslator:FormatByKey(p)
	end)
	return p2
end

local function ScrollSelectedElement(_, userInputState, input)
	if userInputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	local selectedObject = GuiService.SelectedObject

	if selectedObject == nil then
		return Enum.ContextActionResult.Pass
	end

	local scrollingFrame
	if selectedObject.ClassName == "ScrollingFrame" then
		scrollingFrame = selectedObject
	else
		local scrollingFrame2 = selectedObject:FindFirstAncestorOfClass("ScrollingFrame")
		if scrollingFrame2 ~= nil then
			scrollingFrame = scrollingFrame2
		end
	end

	if scrollingFrame == nil then
		return Enum.ContextActionResult.Pass
	end

	local v = 0
	if input.KeyCode == Enum.KeyCode.PageUp or input.KeyCode == Enum.KeyCode.Home then
		v = -100
	elseif input.KeyCode == Enum.KeyCode.PageDown or input.KeyCode == Enum.KeyCode.End then
		v = 100
	end

	local x = scrollingFrame.CanvasPosition.X
	local y = scrollingFrame.CanvasPosition.Y
	if input.KeyCode == Enum.KeyCode.PageUp or input.KeyCode == Enum.KeyCode.PageDown then
		y = math.max(0, math.min(y + v, scrollingFrame.AbsoluteCanvasSize.Y))
	elseif input.KeyCode == Enum.KeyCode.Home or input.KeyCode == Enum.KeyCode.End then
		x = math.max(0, math.min(x + v, scrollingFrame.AbsoluteCanvasSize.X))
	end
	scrollingFrame.CanvasPosition = Vector2.new(x, y)

	return Enum.ContextActionResult.Pass
end

local function EnableKeyboardNavigation(_, userInputState, _)
	if not gameSettings.UiNavigationKeyBindEnabled then
		return Enum.ContextActionResult.Pass
	end

	if userInputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	if not GuiService.AutoSelectGuiEnabled then
		return Enum.ContextActionResult.Pass
	end

	if GuiService.SelectedObject then
		GuiService.SelectedObject = nil
		return Enum.ContextActionResult.Sink
	end

	if playerGui == nil then
		local localPlayer = Players.LocalPlayer
		playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	end
	GuiService:Select(playerGui)

	if GuiService.SelectedObject then
		local title = LocalizedGetString("InGame.NotificationScript2.UINavigation.Title") -- inferred equivalent call
		local text = LocalizedGetString("InGame.NotificationScript2.UINavigation.Text") -- inferred equivalent call
		SendNotificationInfo:Fire({
			Title = title,
			Text = text,
			Duration = 3,
		})
	end

	return Enum.ContextActionResult.Sink
end

local class = {}
class.__index = class
function class.new()
	local self = setmetatable({}, class)
	ContextActionService:BindAction(
		"EnableKeyboardUINavigation",
		EnableKeyboardNavigation,
		false,
		Enum.KeyCode.BackSlash
	)
	ContextActionService:BindAction(
		"ScrollSelectedElement", ScrollSelectedElement, false, Enum.KeyCode.PageUp, Enum.KeyCode.PageDown,
		Enum.KeyCode.Home, Enum.KeyCode.End
	)

	gameSettings:GetPropertyChangedSignal("UiNavigationKeyBindEnabled"):Connect(function()
		if not gameSettings.UiNavigationKeyBindEnabled then
			GuiService.SelectedObject = nil
		end
	end)
	return self
end
return class.new()