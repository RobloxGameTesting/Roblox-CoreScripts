local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useCountdownBinding = require(parent.InterventionShared).Hooks.useCountdownBinding

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Interactable = UIBlox.Core.Control.Interactable

local v = {
	bodyText = "Chat Disabled",
	defaultCountdownString = "",
	onActivated = function() end,
	contentVerticalAlignment = Enum.VerticalAlignment.Top,
}

local function ChatInputBoxDisabled(input)
	local union = Cryo.Dictionary.union(v, input)
	local tokens = Foundation.Hooks.useTokens()
	local text = useCountdownBinding(union.endTimestamp, union.defaultCountdownString)
	local textYAlignment
	if union.contentVerticalAlignment == Enum.VerticalAlignment.Center then
		textYAlignment = Enum.TextYAlignment.Center
	elseif union.contentVerticalAlignment == Enum.VerticalAlignment.Bottom then
		textYAlignment = Enum.TextYAlignment.Bottom
	else
		textYAlignment = Enum.TextYAlignment.Top
	end

	return React.createElement(Interactable, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		[React.Event.Activated] = union.onActivated,
		ref = union.navigationTargetRef,
	}, {
		uiListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, tokens.Gap.Small),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = union.contentVerticalAlignment,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		disabledText = React.createElement(Foundation.Text, {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 1, 0),
			Text = union.bodyText,
			fontStyle = Cryo.Dictionary.join(tokens.Typography.BodyLarge, { FontSize = union.contentSize }),
			TextSize = union.contentSize,
			textStyle = tokens.Color.System.Alert,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = textYAlignment,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
			tag = "fill",
			LayoutOrder = 1,
		}),

		countdownText = if union.endTimestamp ~= nil
			then React.createElement(Foundation.Text, {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				Text = text,
				fontStyle = Cryo.Dictionary.join(tokens.Typography.BodyLarge, { FontSize = union.contentSize }),
				TextSize = union.contentSize,
				textStyle = tokens.Color.Content.Emphasis,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = textYAlignment,
				TextWrapped = false,
				LayoutOrder = 2,
			})
			else nil,

		icon = React.createElement(ImageSetLabel, {
			Size = UDim2.new(0, union.contentSize, 0, union.contentSize),
			BackgroundTransparency = 1,
			ImageColor3 = tokens.Color.System.Alert.Color3,
			ImageTransparency = tokens.Color.System.Alert.Transparency,
			Image = Images["icons/status/error_large"],
			LayoutOrder = 3,
		}),
	})
end

return ChatInputBoxDisabled