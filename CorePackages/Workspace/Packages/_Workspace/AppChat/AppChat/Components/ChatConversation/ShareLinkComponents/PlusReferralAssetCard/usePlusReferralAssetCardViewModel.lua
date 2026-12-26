local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AssetCardTypes = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardTypes)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)
local loadFoundationCloudAsset = require(AppChat.Utils.loadFoundationCloudAsset)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local FIntPlusReferralRewardRobux = require(parent.SharedFlags).FIntPlusReferralRewardRobux

local FFlagEnablePlusReferralEntrypointTelemetry = require(parent.SharedFlags).FFlagEnablePlusReferralEntrypointTelemetry
local FFlagAppChatPlusReferralHideSenderJoin = require(AppChat.Flags.FFlagAppChatPlusReferralHideSenderJoin)
local FFlagAppChatPlusReferralLargerPictogram = require(AppChat.Flags.FFlagAppChatPlusReferralLargerPictogram)

local function usePlusReferralAssetCardViewModel(data)
	local content = React.useMemo(function()
		local foundationCloudAsset = loadFoundationCloudAsset("pictograms/plus_robux")
		return Content.fromUri(foundationCloudAsset)
	end, {})

	local localization = useLocalization({
		title = {
			"Feature.RobloxSubscription.Heading.ReferralRecipientEntry",
			amount = tostring(FIntPlusReferralRewardRobux),
		},
		join = "Feature.Chat.Drawer.Join",
	})

	local isInExperience = useIsInExperience()
	local localUserId = if FFlagAppChatPlusReferralHideSenderJoin then useLocalUserId() else nil
	local v = FFlagAppChatPlusReferralHideSenderJoin and tostring(localUserId) == data.referrerId
	local referrerId = data.referrerId
	local onActivated = React.useCallback(function()
		local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
		RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
			nil,
			nil,
			nil,
			RobloxSubscriptionPurchaseApp.SurfaceName.PlusReferralLandingSheet,
			if isInExperience then RobloxSubscriptionPurchaseApp.SurfaceContext.InGame else RobloxSubscriptionPurchaseApp.SurfaceContext.InApp,
			nil,
			if FFlagEnablePlusReferralEntrypointTelemetry then {
				entrypoint = RobloxSubscriptionPurchaseApp.Entrypoint.AppChat,
			} else nil,
			tonumber(referrerId)
		)
	end, { referrerId, isInExperience })

	local onActivated2 = if v then nil else onActivated
	return React.useMemo(
		function()
			return {
				status = AssetCardTypes.Status.Ready,
				groupShape = data.groupShape,
				mediaRef = data.mediaRef,
				media = {
					image = content,
					aspectRatio = 1,
					isPictogram = true,
					pictogramScale = if FFlagAppChatPlusReferralLargerPictogram then 1 else nil,
					onActivated = onActivated2,
					isSelectable = not v,
				},
				footer = {
					titleText = localization.title,
					titleMaxLines = 2,
					onActivated = onActivated2,
					action = if v
						then nil
						else {
							label = localization.join,
							onActivated = onActivated,
							isSelectable = false,
						},
				},
			}
		end,
		{
			data.groupShape,
			data.mediaRef,
			content,
			localization.title,
			localization.join,
			onActivated,
			v,
			onActivated2,
		}
	)
end

return usePlusReferralAssetCardViewModel