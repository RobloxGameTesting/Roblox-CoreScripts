local DiscoveryHeroUnit = script:FindFirstAncestor("DiscoveryHeroUnit")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local parent = DiscoveryHeroUnit.Parent
local ArgCheck = require(parent.ArgCheck)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Image = Foundation.Image
local React = require(parent.React)
local Responsive = require(parent.Responsive)

local HeroImages = require(DiscoveryHeroUnit.HeroImages)
local HeroUnitTypes = require(DiscoveryHeroUnit.HeroUnitTypes)
local HeroNarrowLayout = HeroUnitTypes.HeroNarrowLayout

local CollectionViews = require(parent.CollectionViews)
local CollectionHeader = CollectionViews.CollectionHeader
local maybeForceDarkTheme = CollectionViews.maybeForceDarkTheme

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableHeroUnitV2 = SharedFlags.FFlagLuaAppEnableHeroUnitV2
local FFlagLuaAppHomePageFirstImageLoadObserver = SharedFlags.FFlagLuaAppHomePageFirstImageLoadObserver

local aspectRatios = {
	Compact = 0.5625,
	Square = 1,
	Tall = 1.25,
}

local v = {
	Color3 = Color3.new(1, 1, 1),
	Transparency = 0,
}

local function scaleSizeForPlatform(p: number, tokens) -- 3 equivalent calls inferred from this helper
	return p * tokens.Stroke.Standard
end

local function useHeroConfiguration(props, tokens)
	local responsive = Responsive.useResponsive({
		{
			Key = "Small",
			maxWidth = 413,
		},
		{
			Key = "Medium",
			maxWidth = 600,
		},
	})

	local aspectRatio
	local backgroundImageFrameHeight
	local titleTypography, subtitleTypography, hideSubtitle, large, large2
	local titleImageHeightPercentage

	if responsive == "Small" or responsive == "Medium" then
		local narrowLayout = props.narrowLayout or HeroNarrowLayout.Compact
		aspectRatio = aspectRatios[narrowLayout] or aspectRatios[HeroNarrowLayout.Compact]

		if responsive == "Small" then
			titleTypography = tokens.Typography.HeadingMedium
		else
			titleTypography = tokens.Typography.HeadingLarge
		end

		subtitleTypography = tokens.Typography.BodyMedium
		hideSubtitle = props.titleImage == nil and narrowLayout == HeroNarrowLayout.Compact or props.subtitle == nil
		large = tokens.Padding.Large
		large2 = tokens.Gap.Large
		if FFlagLuaAppEnableHeroUnitV2 then
			titleImageHeightPercentage = 0.16
			if props.titleImageAspectRatio == 1 then
				titleImageHeightPercentage = 0.26
			end
		else
			titleImageHeightPercentage = 0.25
		end
	else
		backgroundImageFrameHeight = scaleSizeForPlatform(336, tokens) -- inferred equivalent call

		titleTypography = tokens.Typography.DisplaySmall
		subtitleTypography = tokens.Typography.BodyLarge
		hideSubtitle = props.subtitle == nil
		large = tokens.Padding.XLarge
		large2 = tokens.Gap.XXLarge
		if FFlagLuaAppEnableHeroUnitV2 then
			titleImageHeightPercentage = 0.2
			if props.titleImageAspectRatio == 1 then
				titleImageHeightPercentage = 0.3
			end
		else
			titleImageHeightPercentage = 0.3
		end
	end

	local gradientWidthPercent, gradientHeightPercent

	if props.gradient ~= nil then
		if props.gradient.degree == 270 then
			gradientHeightPercent = 0.5
			gradientWidthPercent = 1
		elseif props.gradient.degree == 0 then
			gradientHeightPercent = 1
			gradientWidthPercent = 0.5
		else
			gradientHeightPercent = 0.5
			gradientWidthPercent = 1
		end
	else
		gradientHeightPercent = 0.5
		gradientWidthPercent = 1
	end

	return Cryo.Dictionary.join({
		cornerRadius = tokens.Radius.Medium,
		titleTypography = titleTypography,
		subtitleTypography = subtitleTypography,
		aspectRatio = aspectRatio,
		backgroundImageFrameHeight = backgroundImageFrameHeight,
		hideSubtitle = hideSubtitle,
		foregroundOverflow = large2,
		backgroundOverflow = scaleSizeForPlatform(50, tokens), -- inferred equivalent call
		foregroundAspectRatio = 1,
		gradientWidthPercent = gradientWidthPercent,
		gradientHeightPercent = gradientHeightPercent,
		contentPadding = large,
		enableBackgroundAnimation = not UserGameSettings.ReducedMotion,
		enableForegroundAnimation = not UserGameSettings.ReducedMotion,
		sideMargin = 0,
		titleImageAspectRatio = 3,
		titleImageHeightPercentage = titleImageHeightPercentage,
		minCardHeight = scaleSizeForPlatform(262, tokens), -- inferred equivalent call
	}, props)
end

local function HeroUnitContainer(props)
	local state, setState = React.useBinding(0)
	local ref = React.useCallback(function(guiObject)
		if guiObject then
			setState(guiObject.AbsoluteSize.X)
		end
	end, {})

	local tokens = useTokens()

	local heroConfiguration = useHeroConfiguration(props, tokens)

	local yOffset = if heroConfiguration.backgroundImageFrameHeight and heroConfiguration.foregroundOverflow
		then heroConfiguration.backgroundImageFrameHeight + heroConfiguration.foregroundOverflow
		else heroConfiguration.backgroundImageFrameHeight

	if FFlagLuaAppEnableHeroUnitV2 then
		assert(heroConfiguration.minCardHeight ~= nil, "minCardHeight is required")
		assert(heroConfiguration.titleImageAspectRatio ~= nil, "titleImageAspectRatio is required")
	end

	local callback = React.useCallback(function()
		if not props.titleImage then
			ArgCheck.assert(false, "The path should never be called")
			return React.createElement(React.Fragment)
		end

		return React.createElement(Image, {
			Image = props.titleImage,
			Size = state:map(function(xOffset: number): UDim2
				local currentYOffset = yOffset
				if heroConfiguration.aspectRatio then
					currentYOffset = math.max(
						heroConfiguration.minCardHeight,
						xOffset * heroConfiguration.aspectRatio + heroConfiguration.foregroundOverflow
					)
				end
				return UDim2.new(0, xOffset, 0, currentYOffset * heroConfiguration.titleImageHeightPercentage)
			end),
			aspectRatio = heroConfiguration.titleImageAspectRatio,
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			ZIndex = 0,
			tag = FFlagLuaAppHomePageFirstImageLoadObserver and "observed-image" or nil,
		})
	end, {
		state,
		yOffset,
		props.titleImage,
		heroConfiguration.titleImageAspectRatio,
		heroConfiguration.minCardHeight,
		heroConfiguration.aspectRatio,
		heroConfiguration.foregroundOverflow,
		heroConfiguration.titleImageHeightPercentage,
	})

	local headerComponent = props.headerComponent or React.createElement(CollectionHeader, {
		LayoutOrder = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		title = if FFlagLuaAppEnableHeroUnitV2 then props.title elseif props.titleImage then callback else props.title,
		AnchorPoint = Vector2.new(0, 0.5),
		subtitle = if heroConfiguration.hideSubtitle then nil else props.subtitle,
		hideButton = true,
		titleColor = v,
		subtitleColor = v,
		titleTypography = heroConfiguration.titleTypography,
		subtitleTypography = heroConfiguration.subtitleTypography,
		forceUpdatedHeader = true,
		Position = UDim2.new(0, 0, 0.5, 0),
	})

	return React.createElement("TextButton", {
		ref = ref,
		[React.Change.AbsoluteSize] = ref,
		Position = UDim2.new(0, heroConfiguration.sideMargin, 0, 0),
		Size = if heroConfiguration.aspectRatio
			then state:map(function(value: number)
				return UDim2.new(
					1,
					-2 * heroConfiguration.sideMargin,
					0,
					math.max(
						heroConfiguration.minCardHeight,
						value * heroConfiguration.aspectRatio + heroConfiguration.foregroundOverflow
					)
				)
			end)
			else UDim2.new(1, -2 * heroConfiguration.sideMargin, 0, yOffset),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		[React.Event.Activated] = props.onActivated,
		SelectionOrder = props.SelectionOrder,
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
	}, {
		HeroBackground = props.backgroundComponent or React.createElement(HeroImages, {
			ZIndex = 0,
			Size = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			verticalScrollingFrameRef = props.verticalScrollingFrameRef,
			foregroundImage = props.foregroundImage,
			backgroundImage = props.backgroundImage,
			foregroundAspectRatio = heroConfiguration.foregroundAspectRatio,
			foregroundOverflow = heroConfiguration.foregroundOverflow,
			backgroundOverflow = heroConfiguration.backgroundOverflow,
			cornerRadius = heroConfiguration.cornerRadius,
			enableBackgroundAnimation = heroConfiguration.enableBackgroundAnimation
				and not UserGameSettings.ReducedMotion,

			enableForegroundAnimation = heroConfiguration.enableForegroundAnimation
				and not UserGameSettings.ReducedMotion,

			gradient = heroConfiguration.gradient,
			gradientHeightPercent = heroConfiguration.gradientHeightPercent,
			gradientWidthPercent = heroConfiguration.gradientWidthPercent,
			tokens = tokens,
		}),
		HeroForeground = maybeForceDarkTheme(
			React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, -heroConfiguration.foregroundOverflow),
				Position = UDim2.new(0, 0, 0, heroConfiguration.foregroundOverflow),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				UIPadding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, heroConfiguration.contentPadding),
					PaddingRight = UDim.new(0, heroConfiguration.contentPadding),
					PaddingTop = UDim.new(0, heroConfiguration.contentPadding),
					PaddingBottom = UDim.new(0, heroConfiguration.contentPadding),
				}),
				HeroLogo = if FFlagLuaAppEnableHeroUnitV2 and props.titleImage
					then React.createElement(Image, {
						Image = props.titleImage,
						Size = state:map(function(xOffset: number): UDim2
							local v = yOffset or 0
							if heroConfiguration.aspectRatio then
								v = math.max(
									heroConfiguration.minCardHeight,
									xOffset * heroConfiguration.aspectRatio + heroConfiguration.foregroundOverflow
								)
							end

							return UDim2.new(
								0,
								xOffset,
								0,
								v * heroConfiguration.titleImageHeightPercentage
							)
						end),
						aspectRatio = heroConfiguration.titleImageAspectRatio,
						Position = UDim2.new(1, 0, 0, 0),
						AnchorPoint = Vector2.new(1, 0),
					})
					else nil,

				HeroHeaderFrame = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Position = UDim2.new(0, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, { HeroHeader = headerComponent }),

				HeroBottomRowFrame = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, { HeroBottomRow = props.bottomRowComponent }),

				HeroOverlay = props.overlayComponent,
			}),
			true
		),
	})
end

return React.memo(HeroUnitContainer)