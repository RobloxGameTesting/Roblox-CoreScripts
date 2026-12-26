local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local Button = Foundation.Button
local Radius = Foundation.Enums.Radius
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local DataHydration = require(parent.DataHydration)
local SignalsReact = require(parent.SignalsReact)
local CompositionTags = require(parent.AppComposition).CompositionTags

local ExperienceDetailsFallbackAttributionRow = require(script.Parent.ExperienceDetailsFallbackAttributionRow)
local useGameInfo = require(script.Parent.Parent.useGameInfo)

local FFlagLuaAppSduiEdpFallbackAttributionFromCache = require(parent.SharedFlags).FFlagLuaAppSduiEdpFallbackAttributionFromCache

local function ExperienceDetailsFeedSkeleton(props)
	local universeId = props.universeId
	local tokens = useTokens()
	local isSmallScreen = props.isSmallScreen

	local gameInfo
	if FFlagLuaAppSduiEdpFallbackAttributionFromCache then
		gameInfo = useGameInfo(universeId)
	end

	return React.createElement(View, {
		tag = {
			["col size-full auto-y"] = true,
			["gap-xlarge"] = isSmallScreen,
			["gap-xxlarge"] = not isSmallScreen,
			["padding-x-xlarge"] = isSmallScreen,
			["align-x-left"] = not isSmallScreen,
			[CompositionTags.ContentRegion.Body] = true,
		},
		testId = "--edp-fallback-feed-skeleton",
	}, {
		AttributionRow = React.createElement(ExperienceDetailsFallbackAttributionRow, {
			universeId = universeId,
			isLoading = true,
			gameName = gameInfo and gameInfo.name,
			isSmallScreen = isSmallScreen,
			launchSource = props.launchSource,
			referralSource = props.referralSource,
			experienceJoinData = props.experienceJoinData,
			placeIdOverride = props.placeIdOverride,
		}),
		MediaGallerySkeleton = React.createElement(View, {
			tag = "size-full-0",
			LayoutOrder = if isSmallScreen then 2 else 3,
			aspectRatio = {
				AspectRatio = 16 / 9,
				AspectType = Enum.AspectType.ScaleWithParentSize,
				DominantAxis = Enum.DominantAxis.Width,
			},
		}, {
			Skeleton = React.createElement(Skeleton, {
				Size = UDim2.fromScale(1, 1),
				radius = Radius.Medium,
			}),
		}),
		ActionModuleSkeleton = React.createElement(View, {
			tag = "row gap-small size-full-0 auto-y",
			LayoutOrder = if isSmallScreen then 3 else 2,
		}, {
			Chip1 = React.createElement(Skeleton, {
				Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_800),
				radius = Radius.Large,
				LayoutOrder = 1,
			}),
			Chip2 = React.createElement(Skeleton, {
				Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_800),
				radius = Radius.Large,
				LayoutOrder = 2,
			}),
			Chip3 = React.createElement(Skeleton, {
				Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_800),
				radius = Radius.Large,
				LayoutOrder = 3,
			}),
			Chip4 = React.createElement(Skeleton, {
				Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_800),
				radius = Radius.Large,
				LayoutOrder = 4,
			}),
			Chip5 = React.createElement(Skeleton, {
				Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_800),
				radius = Radius.Large,
				LayoutOrder = 5,
			}),
		}),
		DescriptionSkeleton = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 4 },
			{
				HeaderSkeleton = React.createElement(Skeleton, {
					Size = UDim2.fromOffset(
						tokens.Size.Size_2800 * 2,
						tokens.Typography.HeadingSmall.LineHeight * tokens.Typography.HeadingSmall.FontSize
					),
					radius = Radius.Small,
					LayoutOrder = 1,
				}),
				TextSkeleton = React.createElement(Skeleton, {
					Size = UDim2.new(
						1,
						0,
						0,
						tokens.Typography.BodyLarge.LineHeight * tokens.Typography.BodyLarge.FontSize * 3
					),
					radius = Radius.Small,
					LayoutOrder = 2,
				}),
			}
		),
	})
end

local function ExperienceDetailsFeedError(props)
	local universeId = props.universeId
	local isSmallScreen = props.isSmallScreen
	local tokens = useTokens()

	local gameInfo = useGameInfo(universeId)
	local signalState = SignalsReact.useSignalState(
		DataHydration.Game.getAgeRecommendationStore(false).getAgeRecommendation(universeId).data
	)

	local localization = useLocalization({
		somethingWentWrongMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
		experienceUnavailableMessage = "Feature.GamePage.QuickLaunch.LaunchError.TemporarilyUnavailable",
		retryButtonText = "InGame.CommonUI.Button.Retry",
	})

	if gameInfo == nil then
		return React.createElement(ExperienceDetailsFeedSkeleton, {
			universeId = universeId,
			isSmallScreen = isSmallScreen,
			launchSource = props.launchSource,
			referralSource = props.referralSource,
			experienceJoinData = props.experienceJoinData,
			placeIdOverride = props.placeIdOverride,
		})
	end

	local creator = gameInfo.creator
	local name = gameInfo.name
	local creatorName = creator and creator.name
	local hasVerifiedBadge = if creator then creator.hasVerifiedBadge == true else false
	local displayNameWithHeaderShort = signalState and signalState.displayNameWithHeaderShort
	local isUnavailable = gameInfo.isUnavailable == true

	if isUnavailable then
		return React.createElement(
			View,
			{ tag = "col align-x-center align-y-center size-full-0 auto-y", testId = "--edp-fallback-feed-unavailable" },
			{
				ErrorIcon = React.createElement(Icon, {
					size = tokens.Size.Size_2500,
					name = Foundation.Enums.IconName.TriangleExclamation,
					LayoutOrder = 1,
				}),
				ErrorText = React.createElement(Text, {
					tag = "auto-xy padding-top-medium text-body-large text-align-x-center content-default",
					Text = localization.experienceUnavailableMessage,
					LayoutOrder = 2,
				}),
			}
		)
	end

	return React.createElement(View, {
		tag = {
			["col size-full auto-y"] = true,
			["gap-xlarge"] = isSmallScreen,
			["gap-xxlarge"] = not isSmallScreen,
			["padding-x-xlarge"] = isSmallScreen,
			["align-x-left"] = not isSmallScreen,
			[CompositionTags.ContentRegion.Body] = true,
		},
		testId = "--edp-fallback-feed-error",
	}, {
		AttributionRow = React.createElement(ExperienceDetailsFallbackAttributionRow, {
			universeId = universeId,
			gameName = name,
			creatorName = creatorName,
			hasVerifiedBadge = hasVerifiedBadge,
			ageRecDisplayName = displayNameWithHeaderShort,
			isSmallScreen = isSmallScreen,
			launchSource = props.launchSource,
			referralSource = props.referralSource,
			experienceJoinData = props.experienceJoinData,
			placeIdOverride = props.placeIdOverride,
		}),
		ErrorBlock = React.createElement(
			View,
			{
				tag = "col align-x-center size-full-0 auto-y padding-top-xxlarge",
				LayoutOrder = 2,
				testId = "--edp-fallback-error-state",
			},
			{
				ErrorIcon = React.createElement(Icon, {
					size = tokens.Size.Size_2500,
					name = Foundation.Enums.IconName.TriangleExclamation,
					LayoutOrder = 1,
				}),
				ErrorText = React.createElement(Text, {
					tag = "auto-xy padding-bottom-medium text-body-large text-align-x-center content-default",
					Text = localization.somethingWentWrongMessage,
					LayoutOrder = 2,
				}),
				RetryButton = React.createElement(Button, {
					text = localization.retryButtonText,
					onActivated = props.refresh,
					variant = ButtonVariant.Standard,
					LayoutOrder = 3,
					testId = "--edp-fallback-error-state-retry",
				}),
			}
		),
	})
end

return {
	Skeleton = React.memo(ExperienceDetailsFeedSkeleton),
	Error = React.memo(ExperienceDetailsFeedError),
}