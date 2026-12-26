local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local ReactUtils = require(CorePackages.Packages.ReactUtils)
local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local useEventConnection = ReactUtils.useEventConnection
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local useDesignTokens = require(CorePackages.Workspace.Packages.Style).useDesignTokens
local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent
local chrome = parent2.Chrome
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()

local GamepadConnector =
	if not FFlagEnableConsoleExpControls or enabled then require(parent.Components.GamepadConnector) else nil

local useObservableValue = require(chrome.ChromeShared.Hooks.useObservableValue)

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization

local function MenuNavigationToggleDialog(props)
	local designTokens = useDesignTokens()
	local captionMedium = designTokens.Typography.CaptionMedium
	local size_400 = designTokens.Size.Size_400
	local size_150 = designTokens.Size.Size_150
	local medium = designTokens.Radius.Medium
	local size_600 = designTokens.Size.Size_600
	local overMedia_0 = designTokens.Color.OverMedia.OverMedia_0
	local color3 = designTokens.Color.Content.Emphasis.Color3
	local size_100 = designTokens.Size.Size_100

	local image
	if game:GetEngineFeature("GetImageForKeyCode") then
		image = UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonSelect)
	else
		image = "rbxasset://textures/ui/Controls/DesignSystem/ButtonSelect@2x.png"
	end

	local state, setState = React.useState(LocalizationService.RobloxLocaleId)
	useEventConnection(LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"), function()
		setState(LocalizationService.RobloxLocaleId)
	end)

	local text, text2 = React.useMemo(function()
		local localization = Localization.new(state)

		local success, result = pcall(
			localization.Format,
			localization,
			"CoreScripts.InGameMenu.VirtualCursorHintPreIcon"
		)
		local success2, result2 = pcall(
			localization.Format,
			localization,
			"CoreScripts.InGameMenu.VirtualCursorHintPostIcon"
		)
		local result3 = if success then result else "Some experiences require pressing"
		local result4 = if success2 then result2 else "to toggle menu navigation"
		return result3, result4
	end, { state })

	local vector, vector_2 = React.useMemo(function()
		local textSize = GetTextSize(
			text,
			captionMedium.FontSize,
			captionMedium.Font,
			Vector2.new(math.huge, math.huge)
		)
		local textSize2 = GetTextSize(
			text2,
			captionMedium.FontSize,
			captionMedium.Font,
			Vector2.new(math.huge, math.huge)
		)

		return textSize, textSize2
	end, { captionMedium.FontSize, captionMedium.Font, text, text2 })

	local observableValue
	if enabled then
		if FFlagEnableConsoleExpControls then
			observableValue = useObservableValue(GamepadConnector:getSelectedCoreObject())
		end
	else
		observableValue = nil
	end

	return React.createElement("Frame", {
		BackgroundColor3 = overMedia_0.Color3,
		BackgroundTransparency = overMedia_0.Transparency,
		AutomaticSize = Enum.AutomaticSize.XY,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = props.Position,
		Visible = not enabled or not FFlagEnableConsoleExpControls or observableValue ~= nil,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, medium) }),
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, size_100),
		}),
		LeftText = React.createElement("TextLabel", {
			Size = UDim2.fromOffset(vector.X, vector.Y),
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextColor3 = color3,
			FontFace = normalizeFontFace(captionMedium.Font),
			TextSize = captionMedium.FontSize,
			TextWrapped = false,
			BackgroundTransparency = 1,
			LayoutOrder = 0,
		}),
		Icon = React.createElement("ImageLabel", {
			Size = UDim2.fromOffset(size_600, size_600),
			BackgroundTransparency = 1,
			LayoutOrder = 100,
			Image = image,
		}),
		RightText = React.createElement("TextLabel", {
			Size = UDim2.fromOffset(vector_2.X, vector_2.Y),
			Text = text2,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextColor3 = color3,
			FontFace = normalizeFontFace(captionMedium.Font),
			TextSize = captionMedium.FontSize,
			TextWrapped = false,
			BackgroundTransparency = 1,
			LayoutOrder = 200,
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, size_150),
			PaddingBottom = UDim.new(0, size_150),
			PaddingLeft = UDim.new(0, size_400),
			PaddingRight = UDim.new(0, size_400),
		}),
	})
end

return MenuNavigationToggleDialog