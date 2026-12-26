local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local TiltKeyart = require(TiltLoadingScreen.Components.TiltKeyart)
local VerifiedBadge = require(parent2.VerifiedBadges.VerifiedBadge)
local Constants = require(TiltLoadingScreen.Constants)
local FFlagLoadingScreenMilestones = require(parent2.SharedFlags).FFlagLoadingScreenMilestones

local FFlagTiltLoadingScreenCompactLandscapeKeyart = require(parent.Flags.FFlagTiltLoadingScreenCompactLandscapeKeyart)

local Types = require(TiltLoadingScreen.Types)

local TILT_DEGREES = Constants.KEYART.TILT_DEGREES

local v = {
	keyart = {
		rotation = React.createBinding(TILT_DEGREES),
		sizeScale = React.createBinding(1),
		coverTransparency = React.createBinding(1),
	},
	frame = {
		rotation = React.createBinding(-TILT_DEGREES),
		sizeScale = React.createBinding(1),
		groupTransparency = React.createBinding(0),
	},
	title = {
		reveal = React.createBinding(1),
		slide = React.createBinding(UDim.new(0, 0)),
	},
	creator = {
		reveal = React.createBinding(1),
		slide = React.createBinding(UDim.new(0, 0)),
	},
	verified = { reveal = React.createBinding(1) },
}

local function clamp01(x: number): number -- 4 equivalent calls inferred from this helper
	return math.clamp(x, 0, 1)
end

local function clipWindowHeight(p): number -- 2 equivalent calls inferred from this helper
	return math.ceil(p.FontSize * p.LineHeight)
end

local function clippingFromReveal(reveal) -- 2 equivalent calls inferred from this helper
	return reveal:map(function(value: number)
		return value < 0.999
	end)
end

local function TiltLockup(props)
	local tokens = useTokens()
	local animation = props.animation or v

	local color3 = tokens.Color.Content.Emphasis.Color3
	local defaultColor3 = tokens.Color.Content.Default.Color3
	local emphasisColor3 = tokens.Color.System.Emphasis.Color3
	local yOffset = clipWindowHeight(tokens.Typography.HeadingLarge) -- inferred equivalent call
	local yOffset2 = clipWindowHeight(tokens.Typography.BodyMedium) -- inferred equivalent call

	local clipsDescendants = clippingFromReveal(animation.title.reveal) -- inferred equivalent call
	local clipsDescendants2 = clippingFromReveal(animation.creator.reveal) -- inferred equivalent call

	local textStyle = animation.title.reveal:map(function(value: number)
		return { Color3 = color3, Transparency = 1 - clamp01(value) } -- inferred equivalent call
	end)

	local revealTextStyle = animation.creator.reveal:map(function(value: number)
		return { Color3 = defaultColor3, Transparency = 1 - clamp01(value) * 0.6 } -- inferred equivalent call
	end)

	local backplateStyle = animation.verified.reveal:map(function(value: number)
		return { Color3 = emphasisColor3, Transparency = 1 - clamp01(value) } -- inferred equivalent call
	end)

	local checkStyle = animation.verified.reveal:map(function(value: number)
		return { Color3 = tokens.Color.Content.Emphasis.Color3, Transparency = 1 - clamp01(value) } -- inferred equivalent call
	end)
	local thumbnailUrl = props.thumbnailUrl or ""

	local key = if FFlagLoadingScreenMilestones then "Card_" .. thumbnailUrl else "Card"
	local textWidthScale = props.textWidthScale or 0.8

	return React.createElement(
		View,
		{ tag = "col align-x-center gap-large size-full-0 auto-y", testId = "tilt-lockup" },
		{
			ArtTitle = React.createElement(
				View,
				{ tag = "col align-x-center gap-small size-full-0 auto-y", LayoutOrder = 1 },
				{
					Card = React.createElement(TiltKeyart, {
						key = key,
						thumbnailUrl = thumbnailUrl,
						onThumbnailLoaded = props.onThumbnailLoaded,
						keyart = animation.keyart,
						frame = animation.frame,
						compact = if FFlagTiltLoadingScreenCompactLandscapeKeyart then props.compactKeyart else nil,
					}),
					TitleCreator = React.createElement(View, {
						tag = "col align-x-center gap-xsmall auto-y padding-y-xsmall",
						Size = UDim2.new(textWidthScale, 0, 0, 0),
						LayoutOrder = 2,
					}, {
						TitleWrap = React.createElement(View, {
							ClipsDescendants = clipsDescendants,
							Size = UDim2.new(1, 0, 0, yOffset),
							padding = { top = animation.title.slide },
							LayoutOrder = 1,
						}, {
							Title = React.createElement(Text, {
								tag = "size-full text-heading-large text-no-wrap text-align-x-center text-align-y-center text-truncate-end",
								Text = props.gameName or "",
								textStyle = textStyle,
							}),
						}),
						SubWrap = React.createElement(View, {
							tag = "col align-x-center align-y-center",
							ClipsDescendants = clipsDescendants2,
							Size = UDim2.new(1, 0, 0, yOffset2),
							padding = { top = animation.creator.slide },
							LayoutOrder = 2,
						}, {
							Row = React.createElement(
								View,
								{ tag = "row align-x-center align-y-center gap-xsmall size-full-0 auto-y" },
								{
									Author = React.createElement(Text, {
										tag = "shrink auto-xy text-body-medium text-no-wrap text-truncate-end",
										Text = props.creatorName or "",
										textStyle = revealTextStyle,
										LayoutOrder = 1,
									}),
									Verified = if props.isCreatorVerified
										then React.createElement(VerifiedBadge, {
											backplateStyle = backplateStyle,
											checkStyle = checkStyle,
											LayoutOrder = 2,
											testId = "tilt-verified-badge",
										})
										else nil,
								}
							),
						}),
					}),
				}
			),
		}
	)
end

return React.memo(TiltLockup)