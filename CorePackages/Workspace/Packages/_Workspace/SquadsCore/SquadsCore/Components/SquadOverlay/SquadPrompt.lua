local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)
local EventNames = require(SquadsCore.Analytics.EventNames)
local useCurrentSquadId = require(SquadsCore.Hooks.useCurrentSquadId)

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)
local Cryo = require(parent.Cryo)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local defineFastFlag = game:DefineFastFlag("EnableSquadPromptAnalytics", false)

local useScreenSize = RobloxAppHooks.useScreenSize

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local v = {
	hideCancelButton = false,
	bodyTextLocalizationProps = nil,
}

local function getFFlagRenameFriendsToConnectionsPartyLobby() -- 2 equivalent calls inferred from this helper
	return UniversalAppPolicy.getAppFeaturePolicies().getRenameFriendsToConnections()
end

local function SquadPrompt(player)
	local joined = Cryo.Dictionary.join(v, player)
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local dispatch = useDispatch()
	local squadId = useCurrentSquadId() or ""
	local screenSize = if joined.screenSize then joined.screenSize else useScreenSize()

	local callback = React.useCallback(function(responseType: string)
		squadExternalContract.fireSquadAnalytics(EventNames.SquadPromptResponded, {
			promptType = joined.promptType,
			squadId = squadId or "",
			responseType = responseType,
		})
	end, { joined.promptType, squadId, squadExternalContract.fireSquadAnalytics })

	local onActivated = React.useCallback(function()
		if defineFastFlag then
			callback("cancel")
		end

		dispatch(squadExternalContract.closeSquadPrompt())

		if joined.onCancel then
			joined.onCancel()
		end
	end, { dispatch, joined.onCancel, squadExternalContract.closeSquadPrompt, callback })

	local onActivated2 = React.useCallback(function()
		if defineFastFlag then
			callback("confirm")
		end

		dispatch(squadExternalContract.closeSquadPrompt())

		if joined.onConfirm then
			joined.onConfirm()
		end
	end, { dispatch, joined.onConfirm, squadExternalContract.closeSquadPrompt, callback })

	local callback2 = React.useCallback(function(p)
		local title, bodyText, confirmText
		local cancelButtonText = "CommonUI.Controls.Action.Cancel"

		if p == SquadPromptType.AlreadyJoined then
			title = "Feature.Squads.Label.Error"
			bodyText = "Feature.Squads.Description.AlreadyJoined"
			confirmText = "Feature.Squads.Action.Ok"
		elseif p == SquadPromptType.ConfirmInviteToSquad then
			title = getFFlagRenameFriendsToConnectionsPartyLobby() -- inferred equivalent call
				and "Feature.Squads.Label.InviteConnectionsConfirmation"
				or "Feature.Squads.Label.InviteFriendsConfirmation"
			bodyText = getFFlagRenameFriendsToConnectionsPartyLobby() -- inferred equivalent call
				and "Feature.Squads.Description.InviteConnectionsToParty"
				or "Feature.Squads.Description.InviteFriendsToParty"
			confirmText = "Feature.Squads.Action.Yes"
		elseif p == SquadPromptType.AddFriends then
			title = "Feature.Squads.Label.AddFriends"
			bodyText = "Feature.Squads.Description.AddFriends"
			confirmText = "Feature.Squads.Action.Ok"
		elseif p == SquadPromptType.FailedToJoin then
			title = "Feature.Squads.Label.FailedToJoin"
			bodyText = "Feature.Squads.Description.FailedToJoin"
			confirmText = "Feature.Squads.Action.Join"
		elseif p == SquadPromptType.JoinAnotherSquad then
			title = "Feature.Squads.Label.JoinAnotherParty"
			bodyText = "Feature.Squads.Description.JoinAnotherParty"
			confirmText = "Feature.Squads.Action.Switch"
		elseif p == SquadPromptType.SquadEnded then
			title = "Feature.Squads.Label.PartyEnded"
			bodyText = "Feature.Squads.Description.PartyEnded"
			confirmText = "Feature.Squads.Action.Start"
		elseif p == SquadPromptType.SquadFull then
			title = "Feature.Squads.Label.PartyFull"
			bodyText = "Feature.Squads.Description.PartyFull"
			confirmText = "Feature.Squads.Action.Join"
		elseif p == SquadPromptType.InvitedToExperience then
			title = "Feature.Squads.Label.InvitedToExperience"
			bodyText = "Feature.Squads.Description.InvitedToExperience"
			confirmText = "Feature.Squads.Action.Retry"
		elseif p == SquadPromptType.RemoveFromChat then
			title = "Feature.Squads.Label.RemoveFromChat"
			bodyText = "Feature.Squads.Description.RemoveFromChat"
			confirmText = "Feature.Squads.Action.Remove"
		elseif p == SquadPromptType.RemoveFromParty then
			title = "Feature.Squads.Label.RemoveFromParty"
			bodyText = "Feature.Squads.Description.RemoveFromParty"
			confirmText = "Feature.Squads.Action.Ok"
		elseif p == SquadPromptType.JoinWithLowMemory then
			title = "Feature.Squads.Label.LowMemory"
			bodyText = "Feature.Squads.Description.JoinWithLowMemory"
			confirmText = "Feature.Squads.Action.ContinueWithoutVoice"
			cancelButtonText = "Feature.Squads.Action.ConnectToVoice"
		elseif p == SquadPromptType.ConnectVoiceWithLowMemory then
			title = "Feature.Squads.Label.LowMemory"
			bodyText = "Feature.Squads.Description.ConnectVoiceWithLowMemory"
			confirmText = "Feature.Squads.Action.ContinueWithoutVoice"
			cancelButtonText = "Feature.Squads.Action.ConnectToVoice"
		elseif p == SquadPromptType.DisconnectVoiceDueToLowMemory then
			title = "Feature.Squads.Label.LowMemory"
			bodyText = "Feature.Squads.Description.DisconnectVoiceDueToLowMemory"
			confirmText = "Feature.Squads.Action.DisconnectFromVoice"
			cancelButtonText = "Feature.Chat.Action.Continue"
		elseif p == SquadPromptType.ParticipantChatDisabled then
			title = "Feature.Squads.Label.Error"
			bodyText = "Feature.Chat.Toast.Error.InvalidUserSelected"
			confirmText = "Feature.Squads.Action.Ok"
		elseif p == SquadPromptType.EuVoiceConsentPrompt then
			title = "Feature.Squads.Label.VoiceRecordedTitle"
			bodyText = "Feature.Squads.Description.VoiceRecordedDisclosure"
			confirmText = "Feature.Chat.Action.Continue"
			cancelButtonText = "Feature.Squads.Action.JoinWithoutVoice"
		elseif p == SquadPromptType.ConfirmDeleteScheduledSquad then
			title = "Feature.Squads.Label.DeleteScheduledParty"
			bodyText = "Feature.Squads.Description.DeleteScheduledSquad"
			confirmText = "CommonUI.Controls.Action.Yes"
		elseif p == SquadPromptType.ScheduledSquadConflict then
			title = "Feature.Squads.Label.PartyOperationFailed"
			bodyText = "Feature.Squads.Description.ScheduledPartyAlreadyExists"
			confirmText = "Feature.Squads.Action.Ok"
		elseif p == SquadPromptType.CannotExpandToGroupChatActiveParty then
			title = "Feature.Squads.Label.PartyOperationFailed"
			bodyText = "Feature.Squads.Description.OneOnOneExpandedChatFeaturesActivePartyError"
			confirmText = "Feature.Squads.Action.Ok"
		else
			title = "Feature.Squads.Label.PartyOperationFailed"
			bodyText = "Feature.Squads.Description.PleaseTryAgain"
			confirmText = "Feature.Squads.Action.Ok"
		end

		if joined.bodyTextLocalizationProps then
			bodyText = { bodyText }

			for k, bodyTextLocalizationProp in pairs(joined.bodyTextLocalizationProps) do
				bodyText[k] = bodyTextLocalizationProp
			end
		end

		return { title = title, bodyText = bodyText, confirmText = confirmText, cancelButtonText = cancelButtonText }
	end, {})

	local result = React.useMemo(function()
		return callback2(joined.promptType)
	end, { joined.promptType })

	local localization = useLocalization({
		title = result.title,
		bodyText = result.bodyText,
		confirmText = result.confirmText,
		cancelButtonText = result.cancelButtonText,
	})

	local callback3 = React.useCallback(function()
		local list = {}
		if not joined.hideCancelButton then
			table.insert(list, {
				props = {
					onActivated = onActivated,
					text = localization.cancelButtonText,
				},
			})
		end

		table.insert(list, {
			buttonType = ButtonType.PrimarySystem,
			props = {
				onActivated = onActivated2,
				text = localization.confirmText,
			},
		})

		return list
	end, {
		localization.cancelButtonText,
		localization.confirmText,
		joined.hideCancelButton,
		onActivated2,
		onActivated,
	})

	local eventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				onActivated()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { onActivated })

	return (React.createElement(FocusRoot, {
		eventHandlers = eventHandlers,
		isAutoFocusRoot = true,
		isIsolated = true,
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
	}, {
		React.createElement(InteractiveAlert, {
			screenSize = screenSize,
			title = localization.title,
			bodyText = localization.bodyText,
			buttonStackInfo = { buttons = callback3() },
		}),
	}))
end

return SquadPrompt