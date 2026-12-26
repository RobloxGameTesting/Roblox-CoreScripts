local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local Icon = BuilderIcons.Icon
local IconVariant = BuilderIcons.IconVariant

local CollectionViews = require(parent.CollectionViews)
local maybeForceDarkTheme = CollectionViews.maybeForceDarkTheme

local Foundation = require(parent.Foundation)
local IconButton = Foundation.IconButton
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local Responsive = require(parent.Responsive)
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller

local VideoProgressBar = require(script.Parent.VideoProgressBar)

local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen

local function VideoPlayerBottomOverlay(props)
	local tokens = useTokens()

	local hasMuteButtonConfig = props.muteButtonConfig ~= nil
		or FFlagLuaAppEdpMediaGalleryFullScreen and (props.playButtonConfig ~= nil or props.progressBarConfig ~= nil)

	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)

	local xxLarge = tokens.Padding.XXLarge
	local medium = if breakpointXOrSmaller then 0 else tokens.Padding.Medium
	local paddingMedium = tokens.Padding.Medium
	local size_1000 = tokens.Size.Size_1000
	local size_100 = tokens.Size.Size_100
	local xSmall = tokens.Padding.XSmall

	local element
	if props.muteButtonConfig then
		element = React.createElement(IconButton, {
			icon = {
				name = if props.muteButtonConfig.muted then Icon.SpeakerSlash else Icon.Speaker,
				variant = IconVariant.Filled,
			},
			iconSize = IconSize.Medium,
			onActivated = props.muteButtonConfig.onMuteButtonActivated or nil,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Selectable = false,
		})
	end

	local elements
	if FFlagLuaAppEdpMediaGalleryFullScreen then
		elements = {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, xSmall),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, xxLarge),
				PaddingBottom = UDim.new(0, medium),
				PaddingLeft = UDim.new(0, paddingMedium),
				PaddingRight = UDim.new(0, paddingMedium),
			}),

			ProgressBar = if props.progressBarConfig
				then React.createElement(VideoProgressBar, {
					progressBinding = props.progressBarConfig.progressBinding,
					Size = UDim2.new(1, 0, 0, size_100),
					LayoutOrder = 1,
				})
				else nil,

			ButtonsContainer = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, size_1000),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 2,
			}, {
				PlayButton = if props.playButtonConfig
					then React.createElement(IconButton, {
						icon = {
							name = if props.playButtonConfig.isVideoPlaying then Icon.PauseLarge else Icon.PlayLarge,
							variant = IconVariant.Filled,
						},
						iconSize = IconSize.Medium,
						onActivated = props.playButtonConfig.onPlayButtonActivated,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1),
						Selectable = false,
					})
					else nil,

				MuteButton = if props.muteButtonConfig then element else nil,
			}),
		}
	end

	local yOffset = React.useMemo(
		function()
			local v = xxLarge + medium

			if props.muteButtonConfig or FFlagLuaAppEdpMediaGalleryFullScreen and props.playButtonConfig then
				v += size_1000
			end

			if FFlagLuaAppEdpMediaGalleryFullScreen and props.progressBarConfig then
				v += size_100 + xSmall
			end

			return v
		end,
		{
			props.muteButtonConfig,
			if FFlagLuaAppEdpMediaGalleryFullScreen then props.playButtonConfig else nil,
			if FFlagLuaAppEdpMediaGalleryFullScreen then props.progressBarConfig else nil,
			xxLarge,
			medium,
			size_1000,
			size_100,
			xSmall,
		}
	)

	local createElement = React.createElement
	local props2 = {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, yOffset),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
	}
	local gradientOverlay = React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = tokens.Color.Extended.Black.Black_100.Color3,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, {
		Gradient = React.createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.2),
			}),
		}),
		UICorner = if props.cornerRadius
			then React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			})
			else nil,
	})

	local userControls

	if props.videoLoaded and hasMuteButtonConfig then
		local reactCreateElement = React.createElement

		local props3 = {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
		}
		local children

		if FFlagLuaAppEdpMediaGalleryFullScreen then
			children = elements
		else
			children = {
				Padding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, xxLarge),
					PaddingBottom = UDim.new(0, medium),
					PaddingLeft = UDim.new(0, paddingMedium),
					PaddingRight = UDim.new(0, paddingMedium),
				}),

				MuteButton = if props.muteButtonConfig then element else nil,
			}
		end

		userControls = maybeForceDarkTheme(
			reactCreateElement("Frame", props3, children),
			true
		)
	else
		userControls = nil
	end

	local children = {
		GradientOverlay = gradientOverlay,
		UserControls = userControls,
	}
	return createElement("Frame", props2, children)
end

return VideoPlayerBottomOverlay