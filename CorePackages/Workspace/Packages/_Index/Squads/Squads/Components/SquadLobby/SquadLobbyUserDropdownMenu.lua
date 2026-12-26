local Squads = script:FindFirstAncestor("Squads")
local dependencies = require(Squads.dependencies)

local parent = Squads.Parent
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local ExperienceService = require(parent.ExperienceService)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local UIBlox = require(parent.UIBlox)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local SquadPartySheetActionEnum = require(Squads.Enums.SquadPartySheetActionEnum)
local ModelTypes = require(Squads.Common.ModelTypes)
local Cryo = dependencies.Cryo
local React = dependencies.React
local SharedFlags = dependencies.SharedFlags
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceType = require(parent.DataHydration).Presence.PresenceEnums.PresenceType

local Images = UIBlox.App.ImageSet.Images

local ModalBottomSheet = UIBlox.ModalBottomSheet
local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization
local useStore = dependencies.Hooks.useStore
local useBackgroundExperience = CrossExperienceVoice.Hooks.useBackgroundExperience
local useParticipants = CrossExperienceVoice.Hooks.useParticipants
local useVoiceStatus = CrossExperienceVoice.Hooks.useVoiceStatus
local useSquadUserDropdownMenuButtons = require(Squads.Hooks.useSquadUserDropdownMenuButtons)

local GameParams = ExperienceService.GameParams
local experienceService = ExperienceService.ExperienceService

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadLocationEnum = require(parent.SquadsCore.Enums).SquadLocationEnum
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local FFlagSquadLaunchExperienceMobileFix = SharedFlags.FFlagSquadLaunchExperienceMobileFix

local useIsParticipantMutedLocally = CrossExperienceVoice.Hooks.useIsParticipantMutedLocally
local default = CrossExperienceVoice.CrossExperienceVoiceManager.default

local iconscommonplay = Images["icons/common/play"]
local iconsmenuprofile = Images["icons/menu/profile"]
local iconsactionsfeedback = Images["icons/actions/feedback"]
local iconsactionsleave = Images["icons/actions/leave"]
local iconscontrolsheadphoneDeafen_small = Images["icons/controls/headphoneDeafen_small"]
local iconscontrolsmicrophoneMute = Images["icons/controls/microphoneMute"]
local iconscontrolsmicrophone = Images["icons/controls/microphone"]

local v = {
	isInExperience = false,
	onDismiss = function() end,
	openViewProfile = function() end,
	openVoiceAbuseReport = function() end,
	parentChannelId = "",
	userId = "",
}

local function SquadLobbyUserDropdownMenu(p)
	local union = Cryo.Dictionary.union(v, p)

	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local dispatch = useDispatch()
	local submitterUserId = useLocalUserId()
	local store = useStore()
	local voiceStatus = useVoiceStatus()
	local squadUserDropdownMenuButtons = useSquadUserDropdownMenuButtons(union.userId, union.isInExperience)
	local isParticipantMutedLocally = useIsParticipantMutedLocally(tonumber(union.userId) or -1)

	local localization = useLocalization({
		joinButtonText = "Common.VisitGame.Label.Play",
		viewProfileText = "Feature.Chat.Label.ViewProfile",
		reportUserText = "Feature.Chat.Action.ReportUser",
		removeFromGroupText = "Feature.Chat.Action.RemoveFromGroup",
		voiceIneligibleText = "Feature.Squads.Label.UserDropdownMenuVoiceErrorUserIneligible",
		muteVoiceButtonText = "Feature.Chat.Action.MuteVoice",
		unmuteVoiceButtonText = "Feature.Chat.Action.UnmuteVoice",
	})

	local onActivated = React.useCallback(function()
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = union.parentChannelId,
			actionType = SquadPartySheetActionEnum.ViewProfileButtonClicked,
			voiceStatus = voiceStatus,
		})
		union.openViewProfile()
	end, {
		union.parentChannelId,
		union.openViewProfile,
		squadExternalContract.fireSquadAnalytics,
		voiceStatus,
	})

	local onActivated2 = React.useCallback(function()
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = union.parentChannelId,
			actionType = SquadPartySheetActionEnum.RemoveUserDropDownButtonClicked,
			voiceStatus = voiceStatus,
		})

		squadExternalContract.setSquadPrompt(store, {
			promptType = SquadPromptType.RemoveFromChat,
			onConfirm = function()
				if union.userId ~= "" and union.parentChannelId ~= "" then
					squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
						parentChannelId = union.parentChannelId,
						actionType = SquadPartySheetActionEnum.RemoveUserDialogButtonClicked,
						voiceStatus = voiceStatus,
					})
					return squadExternalContract.removeUserFromParentChannel(
						dispatch,
						union.parentChannelId,
						union.userId
					)
				end
				return nil
			end,
		})
	end, {
		dispatch,
		union.userId,
		union.parentChannelId,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.removeUserFromParentChannel,
		voiceStatus,
	})

	local voiceUserIds = {}
	local voiceChannelId
	local voiceSessionId
	if GetFFlagEnableCrossExpVoice() then
		local backgroundExperience = useBackgroundExperience()
		local participants = useParticipants() or {}
		voiceUserIds = React.useMemo(function()
			local userIds = {}
			for _, participant in pairs(participants) do
				table.insert(userIds, participant.userId)
			end
			return userIds
		end, { participants })
		voiceChannelId = React.useMemo(function()
			return if backgroundExperience then backgroundExperience.voiceChannelId else nil
		end, { backgroundExperience })
		voiceSessionId = React.useMemo(function()
			return if backgroundExperience then backgroundExperience.voiceSessionId else nil
		end, { backgroundExperience })
	end

	local getPresenceByUserId = useGetPresenceByUserId(tostring(union.userId))

	local result = React.useMemo(function()
		return table.find(squadUserDropdownMenuButtons, "JoinButton") ~= nil
			and getPresenceByUserId
			and getPresenceByUserId.userPresenceType == presenceType.InGame
			and getPresenceByUserId.placeId ~= ""
	end, { getPresenceByUserId, squadUserDropdownMenuButtons })

	local onActivated3 = React.useCallback(function()
		if result then
			local gameParams = GameParams.fromUserId(union.userId, getPresenceByUserId and getPresenceByUserId.placeId)
			if union.isInExperience and FFlagSquadLaunchExperienceMobileFix then
				game:Shutdown()
			end
			local text = "SquadLobby"
			if squadExternalContract.squadLocation == SquadLocationEnum.UniversalApp then
				text = "SquadLobbyFromUA"
			elseif squadExternalContract.squadLocation == SquadLocationEnum.InExperience then
				text = "SquadLobbyFromInExp"
			end
			experienceService:LaunchExperience(gameParams, text, nil)
		end
	end, {
		result,
		squadExternalContract.squadLocation,
		union.isInExperience,
		union.userId,
		getPresenceByUserId,
	})

	local buttonModels = React.useMemo(function()
		local dict = {
			VoiceIneligibleButton = {
				icon = iconscontrolsheadphoneDeafen_small,
				text = localization.voiceIneligibleText,
				stayOnActivated = true,
			},
			JoinButton = {
				icon = iconscommonplay,
				text = localization.joinButtonText,
				onActivated = onActivated3,
			},
			RemoveUserButton = {
				icon = iconsactionsleave,
				text = localization.removeFromGroupText,
				onActivated = onActivated2,
			},
			ViewProfileButton = {
				icon = iconsmenuprofile,
				text = localization.viewProfileText,
				onActivated = onActivated,
			},
			ReportButton = {
				icon = iconsactionsfeedback,
				text = localization.reportUserText,
				onActivated = function()
					local v = {
						submitterUserId = tostring(submitterUserId),
						abuserUserId = union.userId,
						reportBeginTimestampMs = workspace:GetServerTimeNow() * 1000,
						voiceChannelId = voiceChannelId,
						voiceSessionId = voiceSessionId,
						voiceUserIds = voiceUserIds,
						voiceUserCount = #voiceUserIds,
					}
					union.openSquadVoiceAbuseReport(v)
				end,
			},
			MuteVoiceButton = {
				icon = if isParticipantMutedLocally then iconscontrolsmicrophoneMute else iconscontrolsmicrophone,
				text = if isParticipantMutedLocally
					then localization.unmuteVoiceButtonText
					else localization.muteVoiceButtonText,
				onActivated = function()
					local userId = tonumber(union.userId)
					if userId then
						if isParticipantMutedLocally then
							default:unmuteVoiceParticipant(userId)
						else
							default:muteVoiceParticipant(userId)
						end
					else
						warn("Invalid userId: " .. tostring(union.userId))
					end
				end,
			},
		}

		local result = {}

		for _, squadUserDropdownMenuButton in squadUserDropdownMenuButtons do
			local entry = dict[squadUserDropdownMenuButton]

			if entry then
				table.insert(result, entry)
			end
		end

		return result
	end, {
		union.userId,
		union.openSquadVoiceAbuseReport,
		localization.joinButtonText,
		localization.removeFromGroupText,
		localization.reportUserText,
		localization.viewProfileText,
		localization.voiceIneligibleText,
		localization.muteVoiceButtonText,
		localization.unmuteVoiceButtonText,
		submitterUserId,
		voiceChannelId,
		voiceSessionId,
		voiceUserIds,
		onActivated2,
		squadUserDropdownMenuButtons,
		onActivated3,
		onActivated,
		isParticipantMutedLocally,
	})

	if #buttonModels > 0 then
		return React.createElement(FocusNavigableSurfaceWrapper, {
			customEventHandlers = {
				[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(function(object)
						union.onDismiss()
						object:cancel()
					end),
				},
			},
			isAutoFocusRoot = true,
			isFocusable = true,
			isIsolated = true,
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		}, {
			React.createElement(ModalBottomSheet, {
				bottomGap = 20,
				buttonModels = buttonModels,
				onDismiss = function()
					union.onDismiss()
				end,
				screenWidth = 400,
				showImages = true,
			}),
		})
	end

	union.onDismiss()
	return nil
end

return SquadLobbyUserDropdownMenu