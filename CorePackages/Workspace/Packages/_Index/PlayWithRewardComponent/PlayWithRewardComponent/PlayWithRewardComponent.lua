local AdService = game:GetService("AdService")
local Players = game:GetService("Players")

local playWithRewardComponent = script:FindFirstAncestor("PlayWithRewardComponent")
local PlayWithRewardBlackoutCurtain = require(playWithRewardComponent.PlayWithRewardBlackoutCurtain)
local PlayWithRewardCoachmark = require(playWithRewardComponent.PlayWithRewardCoachmark)
local PlayWithRewardTelemetry = require(playWithRewardComponent.PlayWithRewardTelemetry)
local shouldRenderPlayWithRewardBanner = require(playWithRewardComponent.shouldRenderPlayWithRewardBanner)

local parent = playWithRewardComponent.Parent
local PlayWithRewardState = require(parent.PlayWithRewardState)
local Foundation = require(parent.Foundation)
local GamePlayButton = require(parent.GamePlayButton)
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppUpdate = require(parent.RobloxAppUpdate)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)

local SetPlayWithRewardState = PlayWithRewardState.SetPlayWithRewardState

local Button = Foundation.Button
local Enums = Foundation.Enums
local Icon = Foundation.Icon
local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local PlayButtonReferralSource = GamePlayButton.PlayButtonReferralSource
local usePlayButtonLaunchGame = GamePlayButton.usePlayButtonLaunchGame
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local AppUpdateService = RoactServiceTags.AppUpdateService
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useRoactService = RobloxAppHooks.useRoactService
local HandleUpdate = RobloxAppUpdate.HandleUpdate

local canPerformBinaryUpdateEnabled = game:GetEngineFeature("CanPerformBinaryUpdateEnabled")

local FIntPlayWithRewardFallbackBannerProductImageAssetId = SharedFlags.FIntPlayWithRewardFallbackBannerProductImageAssetId
local defineFastInt = game:DefineFastInt("LuaAppPlayWithRewardMobileEdpLayoutOrder", 120)
local FFlagEnablePlayWithRewardNonPeekviewEdp = SharedFlags.FFlagEnablePlayWithRewardNonPeekviewEdp
local FFlagSduiPlayWithReward = SharedFlags.FFlagSduiPlayWithReward
local FFlagLuaAppEnableContainedRewardUi = PlayWithRewardState.FFlagLuaAppEnableContainedRewardUi

function PlayWithRewardComponent(props)
	local tokens = useTokens()
	local roactService = useRoactService(RoactAnalytics)
	local roactService2 = useRoactService(AppUpdateService)
	local dispatch = useDispatch()
	local localPlayer = Players.LocalPlayer
	local ref = React.useRef(nil)

	local ref2 = React.useRef(false)

	local playWithRewardAdData = props.playWithRewardAdData
	local productId = playWithRewardAdData and playWithRewardAdData.productId or ""

	local variantId = playWithRewardAdData
		and playWithRewardAdData.experimentVariantData
		and playWithRewardAdData.experimentVariantData.variantId
		or ""

	local isAdDataExpected = props.flowId ~= "" and props.isAdDataExpected

	local v = if FFlagEnablePlayWithRewardNonPeekviewEdp
		then shouldRenderPlayWithRewardBanner(
			props.universeId,
			props.flowId,
			props.fetchedUniverseId,
			props.playWithRewardAdData
		)
		else localPlayer ~= nil and props.flowId ~= "" and props.fetchedUniverseId ~= nil and props.fetchedUniverseId == props.universeId and playWithRewardAdData ~= nil and playWithRewardAdData.adAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable and playWithRewardAdData.experimentVariantData ~= nil and (playWithRewardAdData.experimentVariantData.titleText ~= "" or playWithRewardAdData.experimentVariantData.subtitleText ~= "") and (tonumber(productId) or 0) ~= 0

	local placeIdOverride = props.placeIdOverride or props.placeId
	local playButtonLaunchGame = usePlayButtonLaunchGame(
		props.universeId,
		placeIdOverride,
		props.placeId,
		PlayButtonReferralSource.PlayWithReward,
		"PlayWithRewardGameDetails",
		"PlayWithRewardButton",
		props.experienceJoinData
	)

	React.useEffect(function()
		if v then
			ref2.current = true
			PlayWithRewardTelemetry.logPlayWithRewardBannerShown(
				props.flowId,
				props.universeId,
				"startShow",
				productId,
				variantId
			)
		end

		return function()
			if ref2.current then
				ref2.current = false
				PlayWithRewardTelemetry.logPlayWithRewardBannerShown(
					props.flowId,
					props.universeId,
					"endShow",
					productId,
					variantId
				)
			end
		end
	end, { v, props.flowId, props.universeId, productId, variantId })

	local productName = if playWithRewardAdData then playWithRewardAdData.productName else ""
	local productImageAssetId = if playWithRewardAdData then playWithRewardAdData.productImageAssetId else ""
	local flag = productImageAssetId == ""

	local onActivated = React.useCallback(
		function()
			local function showAdThenLaunch()
				PlayWithRewardTelemetry.logPlayWithRewardBlackoutCurtainAction(
					props.flowId,
					props.universeId,
					"shown",
					productId
				)
				PlayWithRewardBlackoutCurtain.show()

				PlayWithRewardTelemetry.logPlayWithRewardButtonClicked(props.flowId, props.universeId, productId)

				local success, result = pcall(function()
					dispatch(SetPlayWithRewardState(props.flowId, props.universeId, false, nil))
					PlayWithRewardTelemetry.logPlayWithRewardAdPlaybackAttempted(
						props.flowId,
						props.universeId,
						productId
					)
					return AdService:ShowRewardedVideoAdAtClientAsync(props.universeId)
				end)

				pcall(function()
					PlayWithRewardTelemetry.logPlayWithRewardAdPlaybackStopped(
						props.flowId,
						props.universeId,
						tostring(result),
						productId
					)

					AdService:SubmitAdNotification(
						tonumber(props.universeId) or 0,
						success and result ~= nil,
						result == Enum.ShowAdResult.ShowCompleted,
						productName,
						if flag then FIntPlayWithRewardFallbackBannerProductImageAssetId else tonumber(productImageAssetId) or FIntPlayWithRewardFallbackBannerProductImageAssetId
					)
				end)

				PlayWithRewardTelemetry.logPlayWithRewardBlackoutCurtainAction(
					props.flowId,
					props.universeId,
					"hidden",
					productId
				)
				PlayWithRewardBlackoutCurtain.hide()

				if playButtonLaunchGame then
					PlayWithRewardTelemetry.logPlayWithRewardGameJoinInitiated(
						props.flowId,
						props.universeId,
						productId
					)
					playButtonLaunchGame(nil)
				end
			end

			HandleUpdate(
				dispatch, roactService2, canPerformBinaryUpdateEnabled, roactService, "PlayWithRewardGameDetails",
				showAdThenLaunch
			)
		end,
		{
			props.flowId,
			props.universeId,
			dispatch,
			roactService2,
			roactService,
			playButtonLaunchGame,
			productImageAssetId,
			productName,
			flag,
			productId,
		}
	)

	local size
	local offset
	local xOffset
	local v2

	local text
	local text2
	local text3
	local text4
	local flag2
	local text5

	local size_
	local offset2
	local v3 = if FFlagLuaAppEnableContainedRewardUi then (if props.useLargerStyles then 108 else 76) else nil

	if not FFlagLuaAppEnableContainedRewardUi then
		local v4

		if props.useLargerStyles then
			size = 98
			offset = tokens.Padding.XLarge
			xOffset = tokens.Padding.XLarge
			v2 = tokens.Padding.XLarge
			v4 = tokens.Gap.XLarge
			text = "padding-top-large"
			text2 = "text-heading-small"
			text3 = "text-body-medium"
			text4 = "gap-xxsmall"
			flag2 = true
			text5 = "size-1000-1200"
			size_ = tokens.Size.Size_1200
		else
			size = 66
			offset = tokens.Padding.Medium
			xOffset = tokens.Padding.Small
			v2 = tokens.Padding.Medium
			v4 = tokens.Gap.Medium
			text = "padding-top-medium"
			text2 = "text-title-medium"
			text3 = "text-body-small"
			text4 = ""
			flag2 = false
			text5 = "size-800-1000"
			size_ = tokens.Size.Size_1000
		end

		offset2 = xOffset + size + v4
	end

	local layoutOrder = FFlagSduiPlayWithReward and props.layoutOrder or defineFastInt

	if isAdDataExpected then
		return React.createElement(Skeleton, {
			tag = if FFlagLuaAppEnableContainedRewardUi then nil else text,
			Size = UDim2.new(
				1,
				0,
				0,
				if FFlagLuaAppEnableContainedRewardUi then v3 else size_ + offset * 2 + v2
			),
			LayoutOrder = layoutOrder,
		})
	end

	if not v then
		return nil
	end

	local titleText = playWithRewardAdData.experimentVariantData.titleText
	local subtitleText = playWithRewardAdData.experimentVariantData.subtitleText
	local buttonText = playWithRewardAdData.experimentVariantData.buttonText
	local coachmarkTitleText = playWithRewardAdData.experimentVariantData.coachmarkTitleText
	local coachmarkSubtitleText = playWithRewardAdData.experimentVariantData.coachmarkSubtitleText
	local showButton = playWithRewardAdData.experimentVariantData.showButton

	local keepRewardContained = FFlagLuaAppEnableContainedRewardUi
		and playWithRewardAdData.experimentVariantData.keepRewardContained
	local userId = if localPlayer then localPlayer.UserId else 0
	local flag3 = coachmarkTitleText ~= "" and coachmarkSubtitleText ~= ""

	if FFlagLuaAppEnableContainedRewardUi then
		local v4

		if props.useLargerStyles then
			size = if keepRewardContained then 76 else 98
			offset = if keepRewardContained then tokens.Padding.Large else tokens.Padding.XLarge
			xOffset = tokens.Padding.XLarge
			v2 = tokens.Padding.XLarge
			v4 = tokens.Gap.XLarge
			text = "padding-top-large"
			text2 = keepRewardContained and "text-title-large" or "text-heading-small"
			text3 = "text-body-medium"
			text4 = "gap-xxsmall"
			flag2 = true
			text5 = "size-1000-1200"
		else
			size = if keepRewardContained then 60 else 66
			offset = if keepRewardContained then tokens.Padding.Small else tokens.Padding.Medium
			xOffset = tokens.Padding.Small
			v2 = tokens.Padding.Medium
			v4 = tokens.Gap.Medium
			text = "padding-top-medium"
			text2 = "text-title-medium"
			text3 = "text-body-small"
			text4 = ""
			flag2 = false
			text5 = "size-800-1000"
		end

		offset2 = xOffset + size + v4
	end

	local element
	if flag then
		element = React.createElement(Icon, {
			name = Enums.IconName.GiftBox,
			size = size,
			Position = if keepRewardContained then nil else UDim2.fromOffset(xOffset, -v2),
			ZIndex = 2,
		})
	else
		element = React.createElement(Image, {
			Size = UDim2.fromOffset(size, size),
			Position = if keepRewardContained then nil else UDim2.fromOffset(xOffset, -v2),
			Image = "rbxassetid://" .. productImageAssetId,
			BackgroundTransparency = 1,
			ZIndex = 2,
		})
	end

	return React.createElement(View, {
		tag = keepRewardContained and "size-full-0 auto-y" or `size-full-0 auto-y {text}`,
		LayoutOrder = layoutOrder,
	}, {
		Banner = React.createElement(View, {
			tag = "size-full-0 auto-y radius-medium no-clip bg-shift-300",
			onActivated = if showButton then nil else onActivated,
			ref = ref,
		}, {
			ProductImage = if keepRewardContained then nil else element,
			ContentView = React.createElement(View, {
				tag = "row align-y-center gap-medium size-full-0 auto-y",
				padding = if keepRewardContained
					then offset
					else {
						left = UDim.new(0, offset2),
						top = UDim.new(0, offset),
						right = UDim.new(0, offset),
						bottom = UDim.new(0, offset),
					},
			}, {
				ContainedProductImage = if keepRewardContained then element else nil,
				TextContainer = React.createElement(View, {
					tag = `col fill auto-y {text4}`,
					LayoutOrder = 1,
				}, {
					RewardTitle = if titleText ~= ""
						then React.createElement(Text, {
							tag = `auto-xy text-wrap text-align-x-left content-emphasis {text2}`,
							Text = titleText,
							LayoutOrder = 1,
						})
						else nil,

					RewardDescription = if subtitleText ~= ""
						then React.createElement(Text, {
							tag = `auto-xy text-wrap text-align-x-left content-emphasis {text3}`,
							Text = subtitleText,
							LayoutOrder = 2,
						})
						else nil,
				}),

				ClickableIndicator = if showButton
					then React.createElement(Button, {
						text = buttonText,
						onActivated = onActivated,
						variant = Enums.ButtonVariant.SoftEmphasis,
						size = if flag2 then Enums.InputSize.Large else Enums.InputSize.Medium,
						LayoutOrder = 2,
					})
					else React.createElement(View, {
						tag = `align-x-center align-y-center {text5}`,
						LayoutOrder = 2,
					}, {
						Icon = React.createElement(Icon, {
							name = Enums.IconName.ChevronLargeRight,
							style = tokens.Color.Content.Emphasis,
							size = if flag2 then Enums.IconSize.Large else Enums.IconSize.Medium,
						}),
					}),
			}),
		}),
		PlayWithRewardCoachmark = if flag3
			then React.createElement(PlayWithRewardCoachmark, {
				anchorRef = ref,
				flowId = props.flowId,
				localUserId = userId,
				productId = productId,
				title = coachmarkTitleText,
				text = coachmarkSubtitleText,
				universeId = props.universeId,
			})
			else nil,
	})
end

return PlayWithRewardComponent