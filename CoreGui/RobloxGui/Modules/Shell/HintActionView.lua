local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:FindFirstChild("RobloxGui")
local Modules = RobloxGui:FindFirstChild("Modules")
local Shell = Modules:FindFirstChild("Shell")

local ContextActionService = game:GetService("ContextActionService")
local TextService = game:GetService("TextService")

local GlobalSettings = require(Shell:FindFirstChild("GlobalSettings"))
local Utility = require(Shell:FindFirstChild("Utility"))
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local getFFlagDebugLuaAppAlwaysUseGamepad = require(CorePackages.Workspace.Packages.SharedFlags).getFFlagDebugLuaAppAlwaysUseGamepad

local function createHintActionView(parent, list, vector)
	if vector == nil then
		vector = UDim2.new(1, -1, 1, -1)
	end

	local hintActionView = {}

	if list == nil or #list == 0 then
		list = "DefaultHintAction"
	end

	local frame = Create("Frame")(
		{
			Name = "HintActionContainer",
			Size = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Parent = parent,
		}
	)
	local textLabel = Create("TextLabel")(
		{
			Name = "HintActionText",
			BackgroundTransparency = 1,
			Font = GlobalSettings.RegularFont,
			FontSize = GlobalSettings.TitleSize,
			TextColor3 = GlobalSettings.WhiteTextColor,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "",
			ZIndex = 10,
			Parent = frame,
		}
	)
	local imageLabel = Create("ImageLabel")(
		{
			Name = "HintActionImage",
			Size = UDim2.new(0, 83, 0, 83),
			BackgroundTransparency = 1,
			Image = "",
			ZIndex = 10,
			Parent = frame,
		}
	)
	local function updateLayout()
		local xOffset = TextService:GetTextSize(
			textLabel.Text,
			Utility.ConvertFontSizeEnumToInt(textLabel.FontSize),
			textLabel.Font,
			Vector2.new(0, 0)
		)
		textLabel.Size = UDim2.new(0, xOffset.x, 0, imageLabel.Size.Y.Offset)
		textLabel.Position = UDim2.new(1, -xOffset.x, 0, -4)

		xOffset = xOffset.x + imageLabel.Size.X.Offset + 8

		frame.Size = UDim2.new(0, xOffset, 0, imageLabel.Size.Y.Offset)

		frame.Position = UDim2.new(
			vector.X.Scale,
			vector.X.Offset * frame.Size.X.Offset,
			vector.Y.Scale,
			vector.Y.Offset * frame.Size.Y.Offset
		)
	end

	function hintActionView:BindAction(p, key)
		if not p then
			return
		end

		ContextActionService:UnbindCoreAction(list)
		if getFFlagDebugLuaAppAlwaysUseGamepad() and RoactGamepad.Config.DebugKeyboardBindings then
			local debugKeyboardBinding = RoactGamepad.Config.DebugKeyboardBindings[key] or {}
			ContextActionService:BindCoreAction(list, p, false, key, table.unpack(debugKeyboardBinding))
		else
			ContextActionService:BindCoreAction(list, p, false, key)
		end
	end

	function hintActionView:UnbindAction()
		ContextActionService:UnbindCoreAction(list)
	end

	function hintActionView:SetParent(parent)
		frame.Parent = parent
	end

	function hintActionView:SetVisible(visible)
		frame.Visible = visible
	end

	function hintActionView:SetTransparency(transparency)
		textLabel.TextTransparency = transparency
		imageLabel.ImageTransparency = transparency
	end

	function hintActionView:SetVisibleWithTween(visibleWithTween)
		Utility.PropertyTweener(
			textLabel, "TextTransparency", textLabel.TextTransparency, visibleWithTween, 0.25, Utility.EaseOutQuad,
			true
		)
		Utility.PropertyTweener(
			imageLabel, "ImageTransparency", imageLabel.ImageTransparency, visibleWithTween, 0.25, Utility.EaseOutQuad,
			true
		)
	end

	function hintActionView:SetText(text)
		if text == textLabel.Text then
			return
		end

		textLabel.Text = text
		updateLayout()
	end

	function hintActionView:SetImage(image)
		if image == imageLabel.Image then
			return
		end

		imageLabel.Image = image
	end

	return hintActionView
end

return createHintActionView