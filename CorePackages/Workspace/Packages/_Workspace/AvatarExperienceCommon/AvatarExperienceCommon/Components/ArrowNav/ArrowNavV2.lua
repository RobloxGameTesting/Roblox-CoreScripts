local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local Enums = Foundation.Enums

local Constants = require(AvatarExperienceCommon.Constants)
local useArrowNavScrollBehavior = require(AvatarExperienceCommon.Hooks.useArrowNavScrollBehavior)

local function ArrowNavV2(props)
	local arrowNavScrollBehavior = useArrowNavScrollBehavior({
		navDirection = props.navDirection,
		onPressHoldInputBegan = props.onPressHoldInputBegan,
		onPressHoldInputEnded = props.onPressHoldInputEnded,
		defaultUseProps = props.defaultUseProps,
	})

	local handleInputBegan = arrowNavScrollBehavior.handleInputBegan
	local handleInputEnded = arrowNavScrollBehavior.handleInputEnded

	local onActivated = React.useCallback(function() end, {})

	local name = "chevron-small-right"
	if props.navDirection == Constants.NAVIGATION_DIRECTION.IS_LEFT then
		name = "chevron-small-left"
	end

	local actionStandard = props.tokens.Color.ActionStandard

	local color3 = props.tokens.Color.Surface.Surface_0.Color3
	local transparency = props.tokens.Color.Surface.Surface_0.Transparency

	local size_900 = props.tokens.Size.Size_900
	local medium = props.tokens.Padding.Medium
	local size_700 = props.tokens.Size.Size_700
	local size_100 = props.tokens.Size.Size_100

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Visible = props.Visible,
		Size = UDim2.fromOffset(size_900, size_900 + medium),
		BackgroundColor3 = color3,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
	}, {
		GradientFrame = React.createElement("Frame", {
			AnchorPoint = if props.navDirection == Constants.NAVIGATION_DIRECTION.IS_LEFT
				then Vector2.new(0, 0.5)
				else Vector2.new(1, 0.5),
			Position = if props.navDirection == Constants.NAVIGATION_DIRECTION.IS_LEFT
				then UDim2.new(1, 0, 0.5, 0)
				else UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(size_700, size_900 + medium),
			BackgroundColor3 = color3,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, {
			UIGradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 0),
				}),
				Rotation = if props.navDirection == Constants.NAVIGATION_DIRECTION.IS_LEFT then 180 else 0,
			}),
		}),
		InnerFrame = React.createElement(Foundation.View, {
			AnchorPoint = if props.navDirection == Constants.NAVIGATION_DIRECTION.IS_LEFT
				then Vector2.new(0, 0.5)
				else Vector2.new(1, 0.5),
			Position = if props.navDirection == Constants.NAVIGATION_DIRECTION.IS_LEFT
				then UDim2.new(0, size_100, 0.5, 0)
				else UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(size_900, size_900),
			backgroundStyle = actionStandard.Background,
			cornerRadius = UDim.new(0.5, 0),
			onActivated = onActivated,
		}, {
			ArrowIcon = React.createElement(Icon, {
				name = name,
				size = Enums.IconSize.Medium,
				style = actionStandard.Foreground,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),

			StopPropagationOverlay = React.createElement("TextButton", {
				Active = false,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Selectable = false,
				Size = UDim2.new(1, 0, 1, 0),
				Text = "",
				ZIndex = 0,
				[React.Event.InputBegan] = handleInputBegan,
				[React.Event.InputEnded] = handleInputEnded,
			}),
		}),
	})
end

return ArrowNavV2