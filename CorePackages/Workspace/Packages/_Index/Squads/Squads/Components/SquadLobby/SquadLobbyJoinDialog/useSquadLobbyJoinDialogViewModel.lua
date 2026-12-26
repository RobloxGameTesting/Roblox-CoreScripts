local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ExperienceService = require(parent.ExperienceService)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local UserProfiles = require(parent.UserProfiles)
local useVoiceStatus = require(parent.CrossExperienceVoice).Hooks.useVoiceStatus

local dependencies = require(Squads.dependencies)
local SquadPartySheetActionEnum = require(Squads.Enums.SquadPartySheetActionEnum)

local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadLocationEnum = require(parent.SquadsCore.Enums).SquadLocationEnum
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId

local SquadLobbyJoinDialogView = require(script.Parent.SquadLobbyJoinDialogView)
local SquadLobbyRatingIcon = require(script.Parent.SquadLobbyRatingIcon)
local isPresenceJoinable = require(Squads.Common.isPresenceJoinable)

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local useGetRatingDisplayByUniverseId = if FFlagExperienceGuidelinesRatingDisplayStore
	then require(parent.SocialCommon).Hooks.useGetRatingDisplayByUniverseId
	else nil

local fFlagSquadLaunchExperienceMobileFix = dependencies.SharedFlags.FFlagSquadLaunchExperienceMobileFix
local fFlagGameJoinRatingContextParams = dependencies.SharedFlags.FFlagGameJoinRatingContextParams
local useLocalization = dependencies.Hooks.useLocalization
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local GameParams = ExperienceService.GameParams
local experienceService = ExperienceService.ExperienceService
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ThumbnailType = Foundation.Enums.ThumbnailType

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function nonEmpty(kind: string?): string? -- 7 equivalent calls inferred from this helper
	if kind == nil or kind == "" then
		return nil
	end
	return tostring(kind)
end

local function useSquadLobbyJoinDialogViewModel(props)
	local userId = props.userId
	local onClose = props.onClose
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local voiceStatus = useVoiceStatus()
	local parentChannelId = useCurrentSquadParentChannelId() or ""

	local getPresenceByUserId = useGetPresenceByUserId(userId)

	local placeId =
		if getPresenceByUserId and nonEmpty(getPresenceByUserId.placeId) then getPresenceByUserId.placeId else nil -- inferred equivalent call
	local presenceJoinable = isPresenceJoinable(getPresenceByUserId)
	local v = getPresenceByUserId
		and (nonEmpty(getPresenceByUserId.rootPlaceId) or nonEmpty(getPresenceByUserId.placeId)) -- inferred equivalent call
	local experienceName = getPresenceByUserId and nonEmpty(getPresenceByUserId.lastLocation) -- inferred equivalent call

	local universeId = if fFlagGameJoinRatingContextParams
		then getPresenceByUserId and nonEmpty(getPresenceByUserId.universeId) -- inferred equivalent call
		else nil

	local getRatingDisplayByUniverseId
	if FFlagExperienceGuidelinesRatingDisplayStore then
		getRatingDisplayByUniverseId = useGetRatingDisplayByUniverseId(
			getPresenceByUserId and nonEmpty(getPresenceByUserId.universeId) -- inferred equivalent call
		)
	end

	local fullIconVariant
	if type(getRatingDisplayByUniverseId) == "table" then
		fullIconVariant = getRatingDisplayByUniverseId.fullIconVariant
	end

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { userId },
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})
	local combinedName
	if userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, userId)
	end

	local localization = useLocalization({
		inExperience = "Common.Presence.Label.InExperience",
		isPlaying = "Feature.Friends.Text.IsPlaying",
		join = "Feature.Profile.Action.JoinGame",
		viewProfile = "Feature.Profile.Action.ViewProfile",
	})

	local ref = React.useRef(false)
	React.useEffect(function()
		if presenceJoinable then
			ref.current = true
		elseif ref.current then
			onClose()
		end
	end, { presenceJoinable, onClose })

	local onJoin = React.useCallback(function()
		onClose()
		if props.isInExperience and fFlagSquadLaunchExperienceMobileFix then
			game:Shutdown()
		end
		local text = "SquadLobby"
		if squadExternalContract.squadLocation == SquadLocationEnum.UniversalApp then
			text = "SquadLobbyFromUA"
		elseif squadExternalContract.squadLocation == SquadLocationEnum.InExperience then
			text = "SquadLobbyFromInExp"
		end
		local gameParams = GameParams.fromUserId(userId, placeId)
		if universeId then
			gameParams.universeId = universeId
		end
		experienceService:LaunchExperience(gameParams, text, nil)
	end, {
		placeId,
		onClose,
		props.isInExperience,
		squadExternalContract.squadLocation,
		userId,
		universeId,
	})

	local callback = React.useCallback(function()
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = parentChannelId,
			actionType = SquadPartySheetActionEnum.ViewProfileButtonClicked,
			voiceStatus = voiceStatus,
		})
		onClose()
		props.openViewProfile(userId)
	end, {
		squadExternalContract.fireSquadAnalytics,
		parentChannelId,
		voiceStatus,
		onClose,
		props.openViewProfile,
		userId,
	})

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			},
		}
	end, { onClose })

	local dialogRef = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
	local isFocus = useLastInputMode() == "Focus"

	return {
		userId = tonumber(userId) or 0,
		gameImage = if v then getRbxThumb(ThumbnailType.GameThumbnail, v, ThumbnailSize.Large) else nil,

		playerName = nonEmpty(combinedName), -- inferred equivalent call
		isPlayingText = localization.isPlaying,
		experienceName = experienceName or localization.inExperience,
		joinText = localization.join,
		onJoin = onJoin,
		viewProfileText = if props.isInExperience then nil else localization.viewProfile,
		onViewProfile = if props.isInExperience then nil else callback,
		onClose = if isFocus then nil else onClose,

		rating = if type(fullIconVariant) == "table" and type(fullIconVariant.contentId) == "string" and fullIconVariant.contentId ~= "" and type(fullIconVariant.aspectRatio) == "number" and fullIconVariant.aspectRatio > 0
			then React.createElement(SquadLobbyRatingIcon, {
				image = fullIconVariant.contentId,
				aspectRatio = fullIconVariant.aspectRatio,
			})
			else nil,

		isWideMode = props.isWideMode,
		dialogRef = dialogRef,
		testId = `--social-squad-lobby-join-dialog-{userId}`,
	}
end

return useSquadLobbyJoinDialogViewModel