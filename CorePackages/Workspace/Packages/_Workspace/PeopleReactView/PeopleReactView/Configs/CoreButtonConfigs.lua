local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local CoreScriptsCommon = require(parent.CoreScriptsCommon)
local React = require(parent.React)
local PeopleService = require(parent.PeopleService)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SharedFlags = require(parent.SharedFlags)
local SwitchServer = require(parent.SwitchServer)

local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local FFlagHidePeoplePageInviteFriends = SharedFlags.FFlagHidePeoplePageInviteFriends
local FFlagAddInviteFriendsIntegration = SharedFlags.FFlagAddInviteFriendsIntegration
local FFlagPeopleTabUseSwitchServerModule = require(PeopleReactView.Flags.FFlagPeopleTabUseSwitchServerModule)
local FFlagPeopleTabSkipSwitchServerInSideSheet = require(PeopleReactView.Flags.FFlagPeopleTabSkipSwitchServerInSideSheet)
local FFlagGameInviteInExpJoinOrInviteLabel = require(parent.GameInvite.FFlagGameInviteInExpJoinOrInviteLabel)
local isSideSheetEnabled = require(parent.InExperienceSideSheetUtils.isSideSheetEnabled)
local isPlatformInviteUIEnabled = require(parent.GameInvite.isPlatformInviteUIEnabled)

local v = FFlagPeopleTabSkipSwitchServerInSideSheet and isSideSheetEnabled

local Constants = require(PeopleReactView.Constants)
local STANDARD_SERVER = CoreScriptsCommon.Constants.STANDARD_SERVER
local constants = SwitchServer.Constants

local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState

local GetSwitchServerStore = SwitchServer.GetSwitchServerStore
local SwitchServerTelemetry = SwitchServer.SwitchServerTelemetry

local signal
if FFlagPeopleTabSkipSwitchServerInSideSheet then
	signal = Signals.createSignal(false)
end

local flag = false
local function sendSwitchServerButtonImpressionOnce() -- 1 equivalent call inferred from this helper
	if not flag then
		flag = true
		SwitchServerTelemetry.sendSwitchServerButtonActions({ event_type = "impression" })
	end
end

local function useCoreButtonConfigs(flag: boolean, dict)
	local v2 = if FFlagShowSwitchServerButton and not FFlagPeopleTabUseSwitchServerModule
		then React.useMemo(function()
			local signal, fn = Signals.createSignal(nil)
			if v then
				return signal
			end

			if not RunService:IsStudio() then
				local getServerType = RobloxReplicatedStorage:WaitForChild("GetServerType", 2)
				if getServerType then
					local success, result = pcall(function()
						return getServerType:InvokeServer()
					end)
					if success then
						fn(result)
					end
				end
			end

			return signal
		end, {})
		else nil

	local signalState =
		if FFlagShowSwitchServerButton and not FFlagPeopleTabUseSwitchServerModule then useSignalState(v2) else nil

	local signalState2 = if FFlagShowSwitchServerButton and FFlagPeopleTabUseSwitchServerModule
		then useSignalState(
			if v and signal then signal else GetSwitchServerStore(false).shouldEnableSwitchServer
		)
		else false

	local localization = useLocalization({
		inviteFriends = Constants.PEOPLEPAGE.CORE_BUTTONS.LOCALIZED_STRINGS.INVITE_FRIENDS,
		joinOrInvite = if FFlagGameInviteInExpJoinOrInviteLabel
			then Constants.PEOPLEPAGE.CORE_BUTTONS.LOCALIZED_STRINGS.JOIN_OR_INVITE
			else nil,

		muteAll = Constants.PEOPLEPAGE.CORE_BUTTONS.LOCALIZED_STRINGS.MUTE_ALL,
		unmuteAll = Constants.PEOPLEPAGE.CORE_BUTTONS.LOCALIZED_STRINGS.UNMUTE_ALL,
		switchServer = constants.BUTTON.LABEL,
		muteSelf = Constants.PEOPLEPAGE.CORE_BUTTONS.LOCALIZED_STRINGS.MUTE_SELF,
		unmuteSelf = Constants.PEOPLEPAGE.CORE_BUTTONS.LOCALIZED_STRINGS.UNMUTE_SELF,
	})

	local PeopleVoiceChatStore = PeopleService.getService("PeopleVoiceChatStore")
	local PeopleAnalyticsManager = PeopleService.getService("PeopleAnalyticsManager")
	local SettingsHubService = PeopleService.getService("SettingsHubService")

	local voiceChatServiceConnected = PeopleVoiceChatStore.voiceChatServiceConnected
	local signalState3 = useSignalState(PeopleVoiceChatStore.voiceUIVisible)
	local allPlayersMuted = PeopleVoiceChatStore.allPlayersMuted
	local signalBinding = useSignalBinding(allPlayersMuted)
	local localMuted = PeopleVoiceChatStore.localMuted
	local signalBinding2 = useSignalBinding(localMuted)

	local text = signalBinding:map(function(value)
		return value and localization.unmuteAll or localization.muteAll
	end)

	local signalBindingText = signalBinding2:map(function(value)
		if value ~= nil then
			return value and localization.unmuteSelf or localization.muteSelf
		end
		return localization.muteSelf
	end)

	local result = React.useMemo(function()
		local list = {}

		if not FFlagHidePeoplePageInviteFriends or not FFlagAddInviteFriendsIntegration or not isSideSheetEnabled then
			table.insert(list, {
				id = "inviteFriends",
				text = if FFlagGameInviteInExpJoinOrInviteLabel and not isPlatformInviteUIEnabled()
					then localization.joinOrInvite
					else localization.inviteFriends,
				onIcon = Constants.PEOPLEPAGE.CORE_BUTTONS.ICON.INVITE_FRIENDS_NEW,
				isNewIcon = true,
				shouldShow = function(): boolean
					return not RunService:IsStudio() and Players.LocalPlayer ~= nil and Players.LocalPlayer.UserId > 0
				end,
				onActivated = function()
					local hubRef = SettingsHubService.hubRef()
					if hubRef then
						PeopleAnalyticsManager:trackGameInviteEntryPoint()

						hubRef:InviteToGame()
					end
				end,
				layoutOrder = 1,
			})
		end

		table.insert(list, {
			id = "muteAll",
			text = text,
			onIcon = Constants.PEOPLEPAGE.CORE_BUTTONS.ICON.HEADPHONE_NEW,
			offIcon = Constants.PEOPLEPAGE.CORE_BUTTONS.ICON.HEADPHONE_MUTED_NEW,
			buttonState = allPlayersMuted,
			isNewIcon = true,
			shouldShow = function()
				return signalState3
			end,
			onActivated = function()
				local value = signalBinding:getValue()
				PeopleAnalyticsManager:trackToggleMuteAll(value)

				PeopleVoiceChatStore.toggleMuteAll()
			end,
			layoutOrder = 2,
		})

		if FFlagShowSwitchServerButton and not isSideSheetEnabled then
			table.insert(list, {
				id = "switchServer",
				text = localization.switchServer,
				onIcon = constants.BUTTON.ICON,
				isNewIcon = true,
				shouldShow = function()
					if FFlagPeopleTabUseSwitchServerModule then
						return signalState2
					end
					return game:GetEngineFeature("GameIdToExcludeAvailable")
						and signalState == STANDARD_SERVER
						and Players.MaxPlayers > 1
				end,

				onActivated = dict[Constants.PEOPLEPAGE.BUTTON_ACTIVATED_TABLE_KEYS.SWITCH_SERVER],
				layoutOrder = 3,
				onMount = function()
					sendSwitchServerButtonImpressionOnce() -- inferred equivalent call
				end,
			})
		end

		table.insert(list, {
			id = "muteSelf",
			text = signalBindingText,
			onIcon = Constants.PEOPLEPAGE.CORE_BUTTONS.ICON.MICROPHONE,
			offIcon = Constants.PEOPLEPAGE.CORE_BUTTONS.ICON.MICROPHONE_MUTED,
			animatedIcon = PeopleVoiceChatStore.getMuteSelfIcon(),
			buttonState = localMuted,
			isNewIcon = false,
			shouldShow = function()
				return signalState3 and not flag
			end,
			onActivated = function()
				local value = signalBinding2:getValue() or false
				PeopleAnalyticsManager:trackToggleMuteSelf(value)

				PeopleVoiceChatStore.toggleMuteSelf()
			end,
			layoutOrder = if FFlagShowSwitchServerButton then 4 else 3,
		})

		return list
	end, { signalState3, voiceChatServiceConnected, v2 })

	return result
end

return useCoreButtonConfigs