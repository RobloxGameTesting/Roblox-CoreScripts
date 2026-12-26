local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local React = require(parent.React)
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local dependencies = require(Squads.dependencies)
local ModelTypes = require(Squads.Common.ModelTypes)
local SquadPartySheetActionEnum = require(Squads.Enums.SquadPartySheetActionEnum)
local useSquadUserDropdownMenuButtons = require(Squads.Hooks.useSquadUserDropdownMenuButtons)

local EventNames = require(parent.SquadsCore.EventNames)

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId

local SquadLobbyUserOverflowMenuView = require(script.Parent.SquadLobbyUserOverflowMenuView)

local useDispatch = dependencies.Hooks.useDispatch
local useLocalization = dependencies.Hooks.useLocalization
local useStore = dependencies.Hooks.useStore
local useBackgroundExperience = CrossExperienceVoice.Hooks.useBackgroundExperience
local useParticipants = CrossExperienceVoice.Hooks.useParticipants
local useVoiceStatus = CrossExperienceVoice.Hooks.useVoiceStatus
local useIsParticipantMutedLocally = CrossExperienceVoice.Hooks.useIsParticipantMutedLocally
local default = CrossExperienceVoice.CrossExperienceVoiceManager.default
local getFFlagEnableCrossExpVoice = dependencies.SharedFlags.GetFFlagEnableCrossExpVoice

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local squadUserDropdownMenuButtons = {
	"MuteVoiceButton",
	"ReportButton",
	"RemoveUserButton",
	"VoiceIneligibleButton",
}

local function useSquadLobbyUserOverflowMenuViewModel(data)
	local userId = data.userId
	local state, setState = React.useState(false)

	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local dispatch = useDispatch()
	local store = useStore()
	local submitterUserId = useLocalUserId()
	local voiceStatus = useVoiceStatus()
	local parentChannelId = useCurrentSquadParentChannelId() or ""
	local squadUserDropdownMenuButtons2 = useSquadUserDropdownMenuButtons(userId, data.isInExperience)
	local isParticipantMutedLocally = useIsParticipantMutedLocally(tonumber(userId) or -1)

	local localization = useLocalization({
		removeFromGroup = "Feature.Chat.Action.RemoveFromGroup",
		reportUser = "Feature.Chat.Action.ReportUser",
		muteVoice = "Feature.Chat.Action.MuteVoice",
		unmuteVoice = "Feature.Chat.Action.UnmuteVoice",
		voiceIneligible = "Feature.Squads.Label.UserDropdownMenuVoiceErrorUserIneligible",
	})

	local voiceChannelId, voiceSessionId
	local voiceUserIds = {}
	if getFFlagEnableCrossExpVoice() then
		local backgroundExperience = useBackgroundExperience()
		local participants = useParticipants() or {}
		voiceUserIds = React.useMemo(function()
			local userIds = {}
			for _, participant in pairs(participants) do
				table.insert(userIds, participant.userId)
			end
			return userIds
		end, { participants })
		voiceChannelId = if backgroundExperience then backgroundExperience.voiceChannelId else nil
		voiceSessionId = if backgroundExperience then backgroundExperience.voiceSessionId else nil
	end

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	local onTriggerActivated = React.useCallback(function()
		setState(function(flag)
			return not flag
		end)
	end, {})

	local callback = React.useCallback(function()
		squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
			parentChannelId = parentChannelId,
			actionType = SquadPartySheetActionEnum.RemoveUserDropDownButtonClicked,
			voiceStatus = voiceStatus,
		})
		squadExternalContract.setSquadPrompt(store, {
			promptType = SquadPromptType.RemoveFromChat,
			onConfirm = function()
				if userId == "" or parentChannelId == "" then
					return nil
				end
				squadExternalContract.fireSquadAnalytics(EventNames.PartySheetAction, {
					parentChannelId = parentChannelId,
					actionType = SquadPartySheetActionEnum.RemoveUserDialogButtonClicked,
					voiceStatus = voiceStatus,
				})
				return squadExternalContract.removeUserFromParentChannel(dispatch, parentChannelId, userId)
			end,
		})
	end, { squadExternalContract, store, dispatch, parentChannelId, userId, voiceStatus })

	local callback2 = React.useCallback(
		function()
			data.openSquadVoiceAbuseReport({
				submitterUserId = tostring(submitterUserId),
				abuserUserId = userId,
				reportBeginTimestampMs = workspace:GetServerTimeNow() * 1000,
				voiceChannelId = voiceChannelId,
				voiceSessionId = voiceSessionId,
				voiceUserIds = voiceUserIds,
				voiceUserCount = #voiceUserIds,
			})
		end,
		{
			data.openSquadVoiceAbuseReport,
			submitterUserId,
			userId,
			voiceChannelId,
			voiceSessionId,
			voiceUserIds,
		}
	)

	local callback3 = React.useCallback(function()
		local number = tonumber(userId)
		if not number then
			return
		end
		if isParticipantMutedLocally then
			default:unmuteVoiceParticipant(number)
		else
			default:muteVoiceParticipant(number)
		end
	end, { userId, isParticipantMutedLocally })

	local items = React.useMemo(function()
		local function closeThen(callback) -- 3 equivalent calls inferred from this helper
			return function()
				onClose()
				callback()
			end
		end

		local dict = {
			MuteVoiceButton = {
				id = "MuteVoiceButton",
				text = if isParticipantMutedLocally then localization.unmuteVoice else localization.muteVoice,
				onActivated = closeThen(callback3), -- inferred equivalent call
			},
			ReportButton = {
				id = "ReportButton",
				text = localization.reportUser,
				onActivated = closeThen(callback2), -- inferred equivalent call
			},
			RemoveUserButton = {
				id = "RemoveUserButton",
				text = localization.removeFromGroup,
				onActivated = closeThen(callback), -- inferred equivalent call
			},
			VoiceIneligibleButton = {
				id = "VoiceIneligibleButton",
				text = localization.voiceIneligible,
				isDisabled = true,
			},
		}

		local result = {}
		for _, squadUserDropdownMenuButton in squadUserDropdownMenuButtons do
			if table.find(squadUserDropdownMenuButtons2, squadUserDropdownMenuButton) then
				table.insert(result, dict[squadUserDropdownMenuButton])
			end
		end
		return result
	end, {
		squadUserDropdownMenuButtons2,
		localization,
		isParticipantMutedLocally,
		onClose,
		callback,
		callback2,
		callback3,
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

	local menuRef = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = state,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	return {
		isOpen = state,
		items = items,
		onTriggerActivated = onTriggerActivated,
		onClose = onClose,
		menuRef = menuRef,
		testId = `--social-squad-lobby-user-card-{userId}--overflow`,
	}
end

return useSquadLobbyUserOverflowMenuViewModel