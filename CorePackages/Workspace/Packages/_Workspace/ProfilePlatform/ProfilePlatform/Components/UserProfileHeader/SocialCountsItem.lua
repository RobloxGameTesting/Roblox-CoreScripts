local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Interactable = UIBlox.Core.Control.Interactable
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function NOOP() end

local function SocialCountsItem(props)
	local tokens = useTokens()
	local active = not props.isDisabled and props.count ~= "0"

	local textStyle = active and tokens.Color.Content.Emphasis or tokens.Color.Content.Muted

	return React.createElement(Interactable, {
		Size = UDim2.fromScale(0.25, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		[React.Event.Activated] = if active then props.onActivated else NOOP,
		onStateChanged = NOOP,
		LayoutOrder = props.layoutOrder,
		Active = active,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Count = React.createElement(Text, {
			Text = props.count,
			tag = "text-align-y-bottom auto-xy",
			fontStyle = tokens.Typography.HeadingSmall,
			textStyle = textStyle,
			LayoutOrder = 1,
		}),
		Text = React.createElement(Text, {
			Text = props.text,
			tag = "text-align-y-top auto-xy",
			fontStyle = tokens.Typography.CaptionMedium,
			textStyle = textStyle,
			LayoutOrder = 2,
		}),
	})
end

return SocialCountsItem