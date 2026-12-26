local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local FIntCommsFAELockTimestamp = require(SocialUpsell.Flag.FIntCommsFAELockTimestamp)
local UpsellOverlay = require(SocialUpsell.Components.UpsellOverlay)
local createCommonOverlayProps = require(SocialUpsell.Utils.createCommonOverlayProps)
local startFacialAgeEstimation = require(SocialUpsell.Thunks.startFacialAgeEstimation)
local UpsellEntrySurfaceType = require(SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType)
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local UpsellComponent = require(SocialUpsell.Analytics.Enum.UpsellComponent)
local FFlagEnableCountdownBadge = require(SocialUpsell.Flag.FFlagEnableCountdownBadge)
local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset

preloadAsset("pictograms/chat_security")
local pictogramschat_security = Assets["pictograms/chat_security"]
local assetId = pictogramschat_security and pictogramschat_security.assetId or nil

local FFlagAddFriendsPageFAEUpsell = SharedFlags.FFlagAddFriendsPageFAEUpsell
local assetId2
if FFlagAddFriendsPageFAEUpsell then
	preloadAsset("pictograms/lock_closed")
	local pictogramslock_closed = Assets["pictograms/lock_closed"]
	assetId2 = pictogramslock_closed and pictogramslock_closed.assetId or nil
end
local useSocialUpsellOverlayController = require(SocialUpsell.Hooks.useSocialUpsellOverlayController)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local FFlagEnableAEGIS2CommsFAEUpsell = SharedFlags.FFlagEnableAEGIS2CommsFAEUpsell
local defineFastFlag = game:DefineFastFlag("AEGISPhase2ShowImageOnFAEOverlay", false)
local defineFastFlag2 = game:DefineFastFlag("ForceAegisPhase2Modal", false)

return function(options)
	local options2 = options or {}
	local dispatch = useDispatch()
	local socialUpsellOverlayController = useSocialUpsellOverlayController(options2.isInExperience)
	local localization = useLocalization({
		ToKeepChattingLetsCheckYourAge = "Feature.FAE.Label.ToKeepChattingLetsCheckYourAge",
		ModalBodyInApp = "Feature.FAE.Label.ModalBodyInApp",
		LetsCheckYourAgeSoYouCanUseChat = "Feature.FAE.Label.LetsCheckYourAgeSoYouCanUseChat",
		ModalBodyInAppV3 = "Feature.FAE.Label.ModalBodyInAppV3",
		YourSafetyMattersLetsCheckYourAge = "Feature.FAE.Label.YourSafetyMattersLetsCheckYourAge",
		YouNeedAnAgeCheckToUseChatThisMakesChatSafer = "Feature.FAE.Label.YouNeedAnAgeCheckToUseChatThisMakesChatSafer",
		ChatWithFriends = FFlagAddFriendsPageFAEUpsell and "Feature.FAE.Label.ChatWithFriends" or nil,
		GetASecureAgeCheckToUnlockChatAndAddTrustedFriends = FFlagAddFriendsPageFAEUpsell
			and "Feature.FAE.Label.GetASecureAgeCheckToUnlockChatAndAddTrustedFriends"
			or nil,

		Unlock = FFlagAddFriendsPageFAEUpsell and "Feature.FAE.Action.Unlock" or nil,
		Continue = "Feature.FAE.Action.Continue",
		ThisAllowsYouToChatSafelyItOnlyTakesAMoment = FFlagEnableAEGIS2CommsFAEUpsell
			and "Feature.FAE.Label.ThisAllowsYouToChatSafelyItOnlyTakesAMoment"
			or nil,

		UnlockChat = FFlagEnableAEGIS2CommsFAEUpsell and "Feature.FAE.Action.UnlockChat" or nil,
		ThisHelpsYouToChatSafelyItOnlyTakesAMoment = "Feature.FAE.Label.ThisHelpsYouToChatSafelyItOnlyTakesAMoment",
		LetsCheckYourAge = "Feature.FAE.Label.LetsCheckYourAge",
		ToAddTrustedFriendDoAgeCheck = "Feature.FAE.Label.ModalBodyTFUnlock",
	})

	local ref = React.useRef(false)

	local title, bodyText = React.useMemo(
		function()
			if FFlagEnableAEGIS2CommsFAEUpsell and (defineFastFlag2 or options2.isPhase2) then
				return
					localization.LetsCheckYourAgeSoYouCanUseChat,
					localization.ThisHelpsYouToChatSafelyItOnlyTakesAMoment
			end

			if
				options2.upsellEntrySurface == UpsellEntrySurfaceType.Homepage
				and options2.upsellEntryComponent == UpsellComponent.Modal
				or options2.upsellEntrySurface == UpsellEntrySurfaceType.NotifPush
			then
				return
					localization.YourSafetyMattersLetsCheckYourAge,
					localization.YouNeedAnAgeCheckToUseChatThisMakesChatSafer
			end

			if
				FFlagAddFriendsPageFAEUpsell
				and options2.upsellEntrySurface == UpsellEntrySurfaceType.AddFriendsPage
			then
				return localization.ChatWithFriends, localization.GetASecureAgeCheckToUnlockChatAndAddTrustedFriends
			end
			if
				options2.upsellEntrySurface == UpsellEntrySurfaceType.TrustedFriends
				or options2.upsellEntrySurface == UpsellEntrySurfaceType.TrustedFriendsInExperience
			then
				return localization.LetsCheckYourAge, localization.ToAddTrustedFriendDoAgeCheck
			end

			return localization.LetsCheckYourAgeSoYouCanUseChat, localization.ModalBodyInAppV3
		end,
		{
			if FFlagEnableAEGIS2CommsFAEUpsell then options2.isPhase2 else nil,
			options2.upsellEntrySurface,
			localization,
			if FFlagAddFriendsPageFAEUpsell then options2.upsellEntryComponent else nil,
		}
	)

	local onActivated = React.useCallback(
		function()
			socialUpsellOverlayController.closeSocialOverlay()

			if options2.onAccept then
				options2.onAccept()
			end

			if game.JobId ~= "" and not FFlagEnableAEGIS2CommsFAEUpsell then
				return
			end

			dispatch(startFacialAgeEstimation(
				if options2.shouldIncludeVPC then options2.entryPointEventCtx or SocialUpsellType.FacialAgeEstimation .. (options2.upsellEntrySurface or "") else options2.entryPointEventCtx,
				options2.onSuccess,
				options2.onFailure,
				options2.upsellEntrySurface,
				if FFlagEnableAEGIS2CommsFAEUpsell then options2.isInExperience else nil,
				options2.shouldIncludeVPC
			))
		end,
		{
			dispatch,
			socialUpsellOverlayController.closeSocialOverlay,
			options2.upsellEntrySurface,
			options2.entryPointEventCtx,
			options2.onAccept,
			options2.onSuccess,
			options2.onFailure,
			options2.isInExperience,
			options2.shouldIncludeVPC,
		}
	)

	local onClose = React.useCallback(function()
		if options2.onDismiss then
			options2.onDismiss()
		end
	end, { options2.onDismiss })

	local countDownBadge = React.useMemo(function()
		if FFlagEnableCountdownBadge and options2.countDownBadgeText then
			return {
				text = options2.countDownBadgeText,
				deadlineUtcTimestamp = FIntCommsFAELockTimestamp,
			}
		end
		return nil
	end, { options2.countDownBadgeText })

	local primaryAction = React.useMemo(
		function()
			local text
			if
				FFlagAddFriendsPageFAEUpsell
				and options2.upsellEntrySurface == UpsellEntrySurfaceType.AddFriendsPage
			then
				text = localization.Unlock
			elseif
				FFlagEnableAEGIS2CommsFAEUpsell
				and (defineFastFlag2 or options2.isPhase2)
				and not options2.isInExperience
			then
				text = localization.UnlockChat
			else
				text = localization.Continue
			end
			return {
				text = text,
				onActivated = onActivated,
			}
		end,
		{
			if FFlagEnableAEGIS2CommsFAEUpsell then options2.isPhase2 else nil,
			options2.isInExperience,
			localization,
			onActivated,
			if FFlagAddFriendsPageFAEUpsell then options2.upsellEntrySurface else nil,
		}
	)

	React.useEffect(function()
		if not ref.current and options2.onMounted then
			options2.onMounted()
		end

		ref.current = true
	end, { options2.onMounted })

	return React.createElement(
		UpsellOverlay,
		createCommonOverlayProps({
			onClose = onClose,
			countDownBadge = countDownBadge,
			bodyText = bodyText,
			title = title,
			imageId = if FFlagAddFriendsPageFAEUpsell and options2.upsellEntrySurface == UpsellEntrySurfaceType.AddFriendsPage
				then assetId2
				elseif FFlagEnableAEGIS2CommsFAEUpsell and (defineFastFlag2 or options2.isPhase2) and not defineFastFlag and options2.isInExperience
				then nil
				else assetId,

			primaryAction = primaryAction,
			impressionId = options2.impressionId,
			upsellEntryComponent = options2.upsellEntryComponent,
			upsellEntrySurface = options2.upsellEntrySurface,
			upsellPurpose = SocialUpsellType.FacialAgeEstimation,
			containerRef = options2.containerRef,
		}, options2)
	)
end