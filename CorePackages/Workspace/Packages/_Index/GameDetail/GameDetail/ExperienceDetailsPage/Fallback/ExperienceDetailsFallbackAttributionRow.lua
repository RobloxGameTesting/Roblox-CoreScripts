local defineFastInt = game:DefineFastInt("EdpFallbackActionBarPlayButtonWidth", 236)
local defineFastInt2 = game:DefineFastInt("EdpFallbackIconSize", 140)

local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Image = Foundation.Image
local Text = Foundation.Text
local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local ButtonSize = Foundation.Enums.ButtonSize
local useTokens = Foundation.Hooks.useTokens
local GamePlayButton = require(parent.GamePlayButton)
local PlayButton = GamePlayButton.PlayButton
local useImageLoadFade = require(script.Parent.Parent.useImageLoadFade)
local Responsive = require(parent.Responsive)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEdpFallbackPrimaryActivation = SharedFlags.FFlagLuaAppEdpFallbackPrimaryActivation
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppLaunchWhenLoadingEdp = SharedFlags.FFlagLuaAppLaunchWhenLoadingEdp
local FFlagLuaAppSduiEdpFallbackAttributionFromCache = SharedFlags.FFlagLuaAppSduiEdpFallbackAttributionFromCache
local FFlagSduiScalePlayButtonAndImageSizes = SharedFlags.FFlagSduiScalePlayButtonAndImageSizes
local FFlagEnableGameJoinEarlyAccess = SharedFlags.FFlagEnableGameJoinEarlyAccess

local function VerifiedBadgeIcon()
	local tokens = useTokens()
	return React.createElement(
		View,
		{ LayoutOrder = 2, tag = "auto-xy" },
		{
			Backplate = React.createElement(Icon, {
				name = Foundation.Enums.IconName.VerifiedBackplate,
				style = tokens.Color.System.Emphasis,
				size = Foundation.Enums.IconSize.Small,
				ZIndex = 1,
			}),
			Check = React.createElement(Icon, {
				name = Foundation.Enums.IconName.VerifiedCheck,
				size = Foundation.Enums.IconSize.Small,
				variant = Foundation.Enums.IconVariant.Filled,
				style = tokens.Color.Extended.White.White_100,
				ZIndex = 2,
			}),
		}
	)
end

local function FallbackAttributionRow(props)
	local tokens = useTokens()
	local isSmallScreen = props.isSmallScreen
	local isLoading = props.isLoading == true

	local v = if FFlagLuaAppEdpFallbackPrimaryActivation
		then React.useCallback(function(callback)
			return SduiSharedUtilities.getSduiFocusActivationStore().register(
				SduiSharedUtilities.SduiFocusTags.PrimaryAction,
				callback
			)
		end, {})
		else nil

	local isDirectional
	if FFlagLuaAppMediaGalleryGamepadSupport then
		isDirectional = Responsive.useLastInput() == Responsive.Input.Directional
	else
		isDirectional = false
	end

	local v2
	if isSmallScreen then
		v2 = tokens.Size.Size_1400
	elseif FFlagLuaAppMediaGalleryGamepadSupport and isDirectional and defineFastInt2 > 0 then
		v2 = if FFlagSduiScalePlayButtonAndImageSizes then defineFastInt2 * tokens.Config.UI.Scale else defineFastInt2
	else
		v2 = tokens.Size.Size_2500 * 2
	end

	local v3 = if isSmallScreen then 150 elseif FFlagSduiScalePlayButtonAndImageSizes and v2 > 256 then 512 else 256

	local image = string.format("rbxthumb://type=GameIcon&id=%s&w=%d&h=%d", props.universeId, v3, v3)
	local imageLoadFade = useImageLoadFade()

	local icon = React.createElement(View, {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(v2, v2),
		testId = "--edp-fallback-attribution-icon",
	}, {
		GameIcon = React.createElement(Image, {
			tag = "radius-medium",
			Image = image,
			Size = UDim2.fromScale(1, 1),
			onLoaded = imageLoadFade.onLoaded,
		}),
		SkeletonOverlay = if imageLoadFade.skeletonVisible
			then React.createElement(View, {
				tag = "radius-medium",
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
				ClipsDescendants = true,
				GroupTransparency = imageLoadFade.overlayTransparency,
			}, {
				Skeleton = React.createElement(Skeleton, { Size = UDim2.fromScale(1, 1) }),
			})
			else nil,
	})

	local v4
	if isSmallScreen then
		v4 = tokens.Typography.CaptionLarge.LineHeight * tokens.Typography.CaptionLarge.FontSize
	else
		v4 = tokens.Typography.BodyMedium.LineHeight * tokens.Typography.BodyMedium.FontSize
	end

	local title
	if props.gameName then
		title = React.createElement(Text, {
			tag = {
				["auto-xy text-wrap text-align-x-left text-truncate-none"] = true,
				["text-heading-small"] = isSmallScreen,
				["text-heading-large"] = not isSmallScreen,
			},
			Text = props.gameName,
			LayoutOrder = 1,
			testId = "--edp-fallback-attribution-title",
		})
	elseif isLoading then
		local yOffset
		if isSmallScreen then
			yOffset = v4
		else
			yOffset = tokens.Typography.HeadingMedium.LineHeight * tokens.Typography.HeadingMedium.FontSize
		end
		title = React.createElement(Skeleton, {
			Size = UDim2.fromOffset(tokens.Size.Size_2800 * 2, yOffset),
			radius = Radius.Small,
			LayoutOrder = 1,
		})
	end

	local creator
	if props.creatorName then
		creator = React.createElement(
			View,
			{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 2 },
			{
				CreatorName = React.createElement(Text, {
					tag = "auto-xy text-body-medium content-default",
					Text = props.creatorName,
					TextTruncate = Enum.TextTruncate.None,
					LayoutOrder = 1,
					testId = "--edp-fallback-attribution-creator",
				}),
				Badge = if props.hasVerifiedBadge then React.createElement(VerifiedBadgeIcon) else nil,
			}
		)
	elseif isLoading then
		local yOffset
		if FFlagLuaAppSduiEdpFallbackAttributionFromCache then
			yOffset = tokens.Typography.BodyLarge.FontSize * tokens.Typography.BodyLarge.LineHeight
		else
			yOffset = v4
		end

		creator = React.createElement(Skeleton, {
			Size = UDim2.fromOffset(tokens.Size.Size_2800 * 2, yOffset),
			radius = Radius.Small,
			LayoutOrder = 2,
			testId = "--edp-fallback-attribution-creator-skeleton",
		})
	end

	local ageRating
	if props.ageRecDisplayName then
		ageRating = React.createElement(Text, {
			tag = "auto-xy text-body-medium content-default",
			Text = props.ageRecDisplayName,
			LayoutOrder = 3,
			testId = "--edp-fallback-attribution-age-rating",
		})
	elseif isLoading then
		local yOffset

		if FFlagLuaAppSduiEdpFallbackAttributionFromCache then
			yOffset = tokens.Typography.BodyMedium.FontSize
			if not isSmallScreen then
				yOffset += tokens.Padding.XSmall
			end
		else
			yOffset = v4
		end
		ageRating = React.createElement(Skeleton, {
			Size = UDim2.fromOffset(
				if isSmallScreen then tokens.Size.Size_2400 else tokens.Size.Size_2800,
				yOffset
			),
			radius = Radius.Small,
			LayoutOrder = 3,
			testId = "--edp-fallback-attribution-age-rating-skeleton",
		})
	end

	local actionRow
	if not isSmallScreen then
		actionRow = React.createElement(
			View,
			{ tag = "row align-y-center gap-small auto-xy", LayoutOrder = 4 },
			{
				PlayBtn = React.createElement(PlayButton, {
					universeId = props.universeId,
					referralSource = props.referralSource,
					launchSource = props.launchSource,
					experienceJoinData = props.experienceJoinData,
					placeId = props.placeIdOverride,
					useUIBloxButton = true,
					buttonSize = ButtonSize.Large,
					width = UDim.new(
						0,
						if FFlagSduiScalePlayButtonAndImageSizes then defineFastInt * tokens.Config.UI.Scale else defineFastInt
					),

					launchWhenLoading = if FFlagLuaAppLaunchWhenLoadingEdp then true else nil,
					launchOnReleaseAfterUnmount = true,
					onRegisterActivation = if FFlagLuaAppEdpFallbackPrimaryActivation then v else nil,
					enableEarlyAccessPlusTooltip = if FFlagEnableGameJoinEarlyAccess then true else nil,
					expandWidthForSecondaryPlayButton = true,
					LayoutOrder = 1,
					testId = "--edp-fallback-feed-play-button",
				}),
				OverflowSkeleton1 = if isLoading
					then React.createElement(Skeleton, {
						Size = UDim2.fromOffset(tokens.Size.Size_1200, tokens.Size.Size_1200),
						radius = Radius.Medium,
						LayoutOrder = 2,
					})
					else nil,

				OverflowSkeleton2 = if isLoading
					then React.createElement(Skeleton, {
						Size = UDim2.fromOffset(tokens.Size.Size_1200, tokens.Size.Size_1200),
						radius = Radius.Medium,
						LayoutOrder = 3,
					})
					else nil,
			}
		)
	end

	return React.createElement(View, {
		tag = {
			["row size-full-0 auto-y"] = true,
			["gap-medium"] = isSmallScreen,
			["gap-xlarge"] = not isSmallScreen,
			["align-y-center"] = isSmallScreen,
			["align-y-bottom"] = not isSmallScreen,
		},
		LayoutOrder = 1,
	}, {
		Icon = icon,
		ContentColumn = React.createElement(View, {
			tag = {
				["col fill gap-xsmall auto-xy"] = FFlagLuaAppSduiEdpFallbackAttributionFromCache,
				["col fill gap-small auto-xy"] = not FFlagLuaAppSduiEdpFallbackAttributionFromCache,
			},
			LayoutOrder = 2,
			testId = "--edp-fallback-attribution-content-column",
		}, {
			Title = title,
			Creator = creator,
			AgeRating = ageRating,
			ActionRow = actionRow,
		}),
	})
end

return React.memo(FallbackAttributionRow)