local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local FFlagEditProfileFramesEnabled = require(parent.SharedFlags).FFlagEditProfileFramesEnabled
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local Localization = require(parent.Localization)
local RoactUtils = require(parent.RoactUtils)

local useProfileFrames = require(AvatarExperienceProfilePictureEditor.Hooks.useProfileFrames)
local useUserAvatarConfigurations = require(AvatarExperienceProfilePictureEditor.Hooks.useUserAvatarConfigurations)
local useProfileFramesGating = require(AvatarExperienceProfilePictureEditor.Hooks.useProfileFramesGating)
local useEditProfileImageDraft = require(AvatarExperienceProfilePictureEditor.Hooks.useEditProfileImageDraft)
local useEditProfileImageEmotes = require(AvatarExperienceProfilePictureEditor.Hooks.useEditProfileImageEmotes)
local useEditProfileImageNavigation = require(AvatarExperienceProfilePictureEditor.Hooks.useEditProfileImageNavigation)
local useEditProfileImageSave = require(AvatarExperienceProfilePictureEditor.Hooks.useEditProfileImageSave)
local useFocusOnMountEffect = require(parent.AvatarExperienceCommon).Hooks.useFocusOnMountEffect

local openProfileFramesSubscriptionUpsell = require(AvatarExperienceProfilePictureEditor.Utils.openProfileFramesSubscriptionUpsell)
local editProfileImageHelpers = require(AvatarExperienceProfilePictureEditor.Utils.editProfileImageHelpers)
local buildEditProfileImageAssetItems = require(AvatarExperienceProfilePictureEditor.Utils.buildEditProfileImageAssetItems)
local AssetPickerTile = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.AssetPickerTile)
local EditProfileImageAnalytics = require(AvatarExperienceProfilePictureEditor.Analytics.EditProfileImageAnalytics)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)
local Constants = require(AvatarExperienceProfilePictureEditor.Constants)
local TextKeys = require(AvatarExperienceProfilePictureEditor.Common.TextKeys)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization

local function useEditProfileImageViewModel(data)
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()
	local savedCloseupConfig, savedFrameAssetId, isSavedConfigLoading = useUserAvatarConfigurations(localUserId)
	local profileFrames = useProfileFrames()
	local profileFramesGating = useProfileFramesGating()
	local shouldShowFrames = profileFramesGating.shouldShowFrames == true
	local isInitialFrameAvailable = React.useMemo(function(): boolean
		if data.initialFrameAssetId == nil then
			return false
		end
		for _, frameItem in profileFrames.frameItems do
			if frameItem.id == data.initialFrameAssetId then
				return true
			end
		end
		return false
	end, { data.initialFrameAssetId, profileFrames.frameItems })

	local editProfileImageDraft = useEditProfileImageDraft({
		savedCloseupConfig = savedCloseupConfig,
		savedFrameAssetId = savedFrameAssetId,
		isSavedConfigLoading = isSavedConfigLoading,
		showFrames = shouldShowFrames,
		initialFrameAssetId = data.initialFrameAssetId,
		initialFrameSelectionRequestId = data.initialFrameSelectionRequestId,
		isInitialFrameSelectionLoading = data.initialFrameAssetId ~= nil and profileFrames.isLoading,
		isInitialFrameAvailable = isInitialFrameAvailable,
	})
	local editProfileImageNavigation = useEditProfileImageNavigation({ mode = data.mode })
	local editProfileImageEmotes = useEditProfileImageEmotes({
		selectedEmoteId = editProfileImageDraft.selectedEmoteId,
	})

	local state, setState = React.useState(false)
	local canEquipFrame = profileFramesGating.canEquipFrame or state
	local shouldShowUpsell = profileFramesGating.shouldShowUpsell and not state
	local onGranted = React.useCallback(function()
		setState(true)
		profileFramesGating.refetchAmpAccess()
	end, { profileFramesGating.refetchAmpAccess })
	local onOpenSubscriptionUpsell = React.useCallback(function(source)
		local purchaseFlowUuid = HttpService:GenerateGUID(false)
		local selectedFrameId
		if
			editProfileImageDraft.selectedFrameId ~= nil
			and editProfileImageDraft.selectedFrameId ~= Constants.ProfileFrameNoneId
		then
			selectedFrameId = tonumber(editProfileImageDraft.selectedFrameId)
		end

		EditProfileImageAnalytics.logSubscribe({
			mode = data.mode,
			purchaseFlowUuid = purchaseFlowUuid,
			frameAssetId = selectedFrameId,
			source = source,
		})

		openProfileFramesSubscriptionUpsell({
			dispatch = dispatch,
			onGranted = onGranted,
			purchaseFlowUuid = purchaseFlowUuid,
		})
	end, { dispatch, editProfileImageDraft.selectedFrameId, onGranted, data.mode })

	local previewImage = React.useMemo(function()
		if
			not editProfileImageDraft.selectedFrameId
			or editProfileImageDraft.selectedFrameId == Constants.ProfileFrameNoneId
		then
			return nil
		end
		for _, frameItem in profileFrames.frameItems do
			if frameItem.id == editProfileImageDraft.selectedFrameId then
				return frameItem.previewImage or frameItem.image
			end
		end
		return nil
	end, { editProfileImageDraft.selectedFrameId, profileFrames.frameItems })

	local localization = useLocalization({
		frames = TextKeys.Frames,
		subscribe = TextKeys.Subscribe,
		save = TextKeys.Save,
	})
	local editProfileImageAssetItems = React.useMemo(
		function()
			return buildEditProfileImageAssetItems({
				ownedEmotes = editProfileImageEmotes.ownedEmotes,
				recommendedEmotes = editProfileImageEmotes.recommendedEmotes,
				frameItems = profileFrames.frameItems,
				freeLabel = editProfileImageEmotes.freeLabel,
			})
		end,
		{
			editProfileImageEmotes.ownedEmotes,
			editProfileImageEmotes.recommendedEmotes,
			profileFrames.frameItems,
			editProfileImageEmotes.freeLabel,
		}
	)

	local editProfileImageSave = useEditProfileImageSave({
		mode = data.mode,
		activeView = editProfileImageNavigation.activeView,
		titleBackAvailable = editProfileImageNavigation.titleBackAvailable,
		selectedEmoteId = editProfileImageDraft.selectedEmoteId,
		savedEmoteAssetId = savedCloseupConfig.emoteAssetId,
		selectedFrameId = editProfileImageDraft.selectedFrameId,
		showFrames = shouldShowFrames,
		distanceScale = editProfileImageDraft.distanceScale,
		yRotDeg = editProfileImageDraft.yRotDeg,
		cutoutFieldOfViewDeg = data.cutoutFieldOfViewDeg,
		localUserId = localUserId,
		isPlusSubscriber = if profileFramesGating.ampAccess then profileFramesGating.ampAccess.granted else false,
		dispatch = dispatch,
		onReturnToCombined = editProfileImageNavigation.onReturnToCombined,
		onClose = data.onClose,
		onSaveSuccess = data.onSaveSuccess,
	})

	local onLeaveScreen = React.useCallback(function()
		editProfileImageDraft.resetFromSavedConfig()
		editProfileImageSave.resetTransientState()
		data.onClose()
	end, { editProfileImageDraft.resetFromSavedConfig, editProfileImageSave.resetTransientState, data.onClose })

	local onBack = React.useCallback(
		function()
			local outcome, fn

			if editProfileImageNavigation.isFramesOnlyEntry then
				outcome = "exit"
				fn = onLeaveScreen
			elseif editProfileImageNavigation.activeView == "emotes" and not FFlagEditProfileFramesEnabled then
				if editProfileImageEmotes.isRecommendedEmoteSelected then
					outcome = "clear_emote"
					fn = editProfileImageDraft.clearSelectedEmote
				else
					outcome = "exit"
					fn = onLeaveScreen
				end
			elseif editProfileImageNavigation.titleBackAvailable then
				outcome = "return_to_combined"
				fn = editProfileImageNavigation.onReturnToCombined
			elseif editProfileImageEmotes.isRecommendedEmoteSelected then
				outcome = "clear_emote"
				fn = editProfileImageDraft.clearSelectedEmote
			else
				outcome = "exit"
				fn = onLeaveScreen
			end

			EditProfileImageAnalytics.logBack({
				mode = data.mode,
				activeView = editProfileImageNavigation.activeView,
				outcome = outcome,
			})
			fn()
		end,
		{
			data.mode,
			editProfileImageNavigation.isFramesOnlyEntry,
			editProfileImageNavigation.activeView,
			editProfileImageNavigation.titleBackAvailable,
			editProfileImageNavigation.onReturnToCombined,
			editProfileImageEmotes.isRecommendedEmoteSelected,
			onLeaveScreen,
			editProfileImageDraft.clearSelectedEmote,
		}
	)

	local onRetry = React.useCallback(function()
		EditProfileImageAnalytics.logRetry({
			mode = data.mode,
			assetType = "emotes",
		})
		editProfileImageEmotes.onRetry()
	end, { data.mode, editProfileImageEmotes.onRetry })

	local onRetry2 = React.useCallback(function()
		EditProfileImageAnalytics.logRetry({
			mode = data.mode,
			assetType = "frames",
		})
		profileFrames.refetch()
	end, { data.mode, profileFrames.refetch })

	local isEquipRestrictedFrameSelected = FFlagEditProfileFramesEnabled
		and shouldShowFrames
		and not canEquipFrame
		and editProfileImageDraft.selectedFrameId ~= nil
		and editProfileImageDraft.selectedFrameId ~= Constants.ProfileFrameNoneId
	local footerCta = editProfileImageHelpers.resolveFooterCta({
		isFramesOnlyEntry = editProfileImageNavigation.isFramesOnlyEntry,
		isRecommendedEmoteSelected = editProfileImageEmotes.isRecommendedEmoteSelected,
		isEquipRestrictedFrameSelected = isEquipRestrictedFrameSelected,
	})

	local ref = React.useRef(nil)
	useFocusOnMountEffect(ref, 0)

	return {
		navigation = {
			activeView = editProfileImageNavigation.activeView,
			closeButtonRef = ref,
			onExpandEmotes = editProfileImageNavigation.onExpandEmotes,
			onExpandFrames = editProfileImageNavigation.onExpandFrames,
			onTitleBack = editProfileImageNavigation.onTitleBack,
			onBack = onBack,
			onLeaveScreen = onLeaveScreen,
			onDidFocus = editProfileImageSave.resetTransientState,
		},
		emotes = {
			selectedEmoteId = editProfileImageDraft.selectedEmoteId,
			ownedItems = editProfileImageAssetItems.ownedEmoteItems,
			recommendedItems = editProfileImageAssetItems.recommendedEmoteItems,
			items = editProfileImageAssetItems.combinedEmoteItems,
			isLoading = editProfileImageEmotes.isLoading,
			hasError = editProfileImageEmotes.hasError,
			hasMore = editProfileImageEmotes.hasMoreEmotes,
			isLoadingMore = editProfileImageEmotes.isLoadingMoreEmotes,
			hasLoadMoreError = editProfileImageEmotes.hasLoadMoreError,
			onSelect = editProfileImageDraft.onSelectEmote,
			onRetry = onRetry,
			onMore = editProfileImageEmotes.onMoreEmotes,
		},
		frames = {
			show = shouldShowFrames,
			shouldShowUpsell = shouldShowUpsell,
			selectedFrameId = editProfileImageDraft.selectedFrameId,
			items = editProfileImageAssetItems.frameAssetItems,
			isLoading = profileFrames.isLoading,
			hasError = profileFrames.hasError,
			selectedImage = previewImage,
			localizedTitle = localization.frames,
			onSelect = editProfileImageDraft.onSelectFrame,
			onRetry = onRetry2,
			onOpenSubscriptionUpsell = onOpenSubscriptionUpsell,
		},
		preview = {
			localUserId = localUserId,
			yRotDeg = editProfileImageDraft.yRotDeg,
			distanceScale = editProfileImageDraft.distanceScale,
			onYRotDegChanged = editProfileImageDraft.onYRotDegChanged,
			onDistanceScaleChanged = editProfileImageDraft.onDistanceScaleChanged,
		},
		footer = {
			isSaving = editProfileImageSave.isSaving,
			cta = footerCta,
			subscribeLabel = localization.subscribe,
			saveLabel = localization.save,
			onSave = editProfileImageSave.onSave,
		},
	}
end

return useEditProfileImageViewModel