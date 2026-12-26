local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local parent = VirtualEvents.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)
local useDesignTokens = Style.useDesignTokens
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FooterCornerButtonStyle = require(parent.GameTile).FooterCornerButtonStyle

return function(props)
	local designTokens = useDesignTokens()
	local tokens = useTokens()

	local localization = useLocalization({
		notifyMe = "Feature.VirtualEvents.NotifyMe",
		unfollowEvent = "Feature.VirtualEvents.UnfollowEvent",
		joinEvent = "Feature.VirtualEvents.JoinEvent",
	})

	local color3 = designTokens.Color.ActionEmphasis.Background.Color3
	local color3_2 = designTokens.Color.ActionEmphasis.Foreground.Color3
	local text = localization.joinEvent
	if props.buttonStyle == FooterCornerButtonStyle.Follow then
		color3 = tokens.Color.ActionSubEmphasis.Background.Color3
		color3_2 = tokens.Color.ActionSubEmphasis.Foreground.Color3
		text = localization.notifyMe
	elseif props.buttonStyle == FooterCornerButtonStyle.Following then
		color3_2 = tokens.Color.ActionStandard.Foreground.Color3
		text = localization.unfollowEvent
	end

	local isFollowing = props.buttonStyle == FooterCornerButtonStyle.Following
	local v = if props.disabled then 0.5 else 0

	return React.createElement("TextButton", {
		Size = UDim2.new(1, 0, 0, designTokens.Size.Size_700),
		Position = UDim2.new(0, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		TextSize = designTokens.Size.Size_350,
		FontFace = normalizeFontFace(tokens.Typography.HeadingSmall.Font),
		BackgroundColor3 = color3,
		TextColor3 = color3_2,
		AutoButtonColor = false,
		Text = text,
		BackgroundTransparency = if isFollowing then 1 else v,
		TextTransparency = v,
		[React.Event.Activated] = props.onActivated,
	}, {
		EventButtonCorners = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, designTokens.Size.Size_200),
		}),
		OutlineFrame = if isFollowing
			then React.createElement("Frame", {
				Size = UDim2.new(1, -2, 1, -2),
				Position = UDim2.new(0, 1, 0, 1),
				BackgroundTransparency = 1,
			}, {
				OutlineCorner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, designTokens.Size.Size_200 - 2),
				}),
				OutlineStroke = React.createElement("UIStroke", {
					Color = color3_2,
					Transparency = v,
					Thickness = 1,
				}),
			})
			else nil,
	})
end