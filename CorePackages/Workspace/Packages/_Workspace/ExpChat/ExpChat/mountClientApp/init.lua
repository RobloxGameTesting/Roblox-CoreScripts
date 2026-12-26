local Chat = game:GetService("Chat")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Promise = require(parent.Promise)
local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local AmpUpsell = require(parent.AmpUpsell)
local AmpApiProvider = AmpUpsell.AmpApiProvider
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum

local GetAdorneeStore = require(ExpChat.Stores.GetAdorneeStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local GetCharacterStore = require(ExpChat.Stores.GetCharacterStore)
local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local GetChatModerationStore = require(ExpChat.Stores.GetChatModerationStore)
local GetUserChatSettingsStore = require(ExpChat.Stores.GetUserChatSettingsStore)
local GetGlobalMutedUsersStore = require(ExpChat.Stores.GetGlobalMutedUsersStore)
local DictationSafetyReminder = require(ExpChat.ChatInput.UI.ChatInputBar.Dictation.DictationSafetyReminder)
local DictationRateLimit = require(ExpChat.ChatInput.UI.ChatInputBar.Dictation.DictationRateLimit)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local GetChatTooltipStore = require(ExpChat.Stores.GetChatTooltipStore)
local GetChatWindowStatusStore = require(ExpChat.Stores.GetChatWindowStatusStore)
local initializePresetChat = require(ExpChat.PresetChat.initializePresetChat)
local isMessageForOpenChannel = require(ExpChat.isMessageForOpenChannel)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatPresetChatLoadTestEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatLoadTestEnabled
local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore
local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs
local FFlagExpChatDictationContinuousSafetyReminder = SharedFlags.FFlagExpChatDictationContinuousSafetyReminder
local FFlagExpChatDictationStopOnRateLimit = require(ExpChat.Flags.FFlagExpChatDictationStopOnRateLimit)
local FFlagExpChatInitializeWindowFromGameSettings = SharedFlags.FFlagExpChatInitializeWindowFromGameSettings

local FFlagExpChatUseProximityStore = SharedFlags.FFlagExpChatUseProximityStore

local GetProximityStore = if FFlagExpChatUseProximityStore then require(ExpChat.Stores.GetProximityStore) else nil

local Analytics = ExpChatShared.Analytics
local countParticipantsInTextChannel = ExpChatShared.countParticipantsInTextChannel

local App = require(script.Parent.App)

local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local createDispatchBindableEvent = require(script.Parent.createDispatchBindableEvent)
local bindableEventQueue = require(ExpChat.Events.bindableEventQueue)
local createStore = require(script.Parent.createStore)
local GetNameColor = require(script.Parent.GetNameColor)
local reportMessageReceived = require(script.Parent.reportMessageReceived)
local canPlatformEnableChat = require(script.Parent.canPlatformEnableChat)
local watchForErrors = ExpChatShared.watchForErrors

local Commands = ExpChatShared.Commands

local Actions = ExpChat.Actions
local MarkChannelUnreadForIncomingMessage = require(Actions.MarkChannelUnreadForIncomingMessage)
local MarkChannelUnreadForSystemMessage = require(Actions.MarkChannelUnreadForSystemMessage)
local TextChannelCreated = ExpChatShared.Actions.TextChannelCreated
local TextChannelRemoved = ExpChatShared.Actions.TextChannelRemoved
local PlayerAdded = ExpChatShared.Actions.PlayerAdded
local PlayerRemoved = ExpChatShared.Actions.PlayerRemoved
local CharacterAdded = ExpChatShared.Actions.CharacterAdded
local LocalCharacterLoaded = ExpChatShared.Actions.LocalCharacterLoaded
local LocalTeamChanged = ExpChatShared.Actions.LocalTeamChanged
local ClientAppLoaded = ExpChatShared.Actions.ClientAppLoaded
local LastInputTypeChanged = require(Actions.LastInputTypeChanged)
local ChatTopBarButtonActivated = require(Actions.ChatTopBarButtonActivated)
local CommandAliasChanged = ExpChatShared.Actions.CommandAliasChanged
local HumanoidDied = require(Actions.HumanoidDied)
local AdorneeAdded = require(Actions.AdorneeAdded)
local LegacyBubbleChatEnabledChanged = require(Actions.LegacyBubbleChatEnabledChanged)
local LegacyBubbleChatSettingsChanged = require(Actions.LegacyBubbleChatSettingsChanged)
local LocalTextChannelParticipantAdded = require(Actions.LocalTextChannelParticipantAdded)
local LocalTextChannelParticipantRemoved = ExpChatShared.Actions.LocalTextChannelParticipantRemoved
local UniverseChatChannelAdded = require(Actions.UniverseChatChannelAdded)
local UniverseChatChannelSelected = ExpChatShared.Actions.UniverseChatChannelSelected

local displaySystemMessage = require(ExpChat.displaySystemMessage)
local sanitizeForRichText = require(ExpChat.sanitizeForRichText)
local generateRichSystemMessageTextFormat = require(ExpChat.generateRichSystemMessageTextFormat)
local summaryMessageRichText = require(ExpChat.summaryMessageRichText)
local TextChatMessageChatActionType = require(ExpChat.TextChatMessageChatActionType)
local getExperienceChatVisualConfig = require(ExpChat.getExperienceChatVisualConfig)
local getOtherDisplayNameInWhisperChannel = require(ExpChat.getOtherDisplayNameInWhisperChannel)
local handleChannelWelcomeMessage = require(ExpChat.handleChannelWelcomeMessage)
local isPlayerVerified = require(ExpChat.isPlayerVerified)
local isChatRegionLocked = require(ExpChat.isChatRegionLocked)
local isUserChatEnabled = require(ExpChat.isUserChatEnabled)
local canOnlyChatInRegion = require(ExpChat.canOnlyChatInRegion)
local shouldSendHighFrequencyTelemetry = require(ExpChat.shouldSendHighFrequencyTelemetry)
local shouldShowFOMOUpsell = require(ExpChat.shouldShowFOMOUpsell)
local shouldShowCrossAgeChatActivity = require(ExpChat.shouldShowCrossAgeChatActivity)
local shouldSuppressUnreadForTabMetadata = require(ExpChat.shouldSuppressUnreadForTabMetadata)
local expChatPerfTracker = require(parent.ChatUIPrimitives).Telemetry.ExpChatPerfTracker
local connectHistoryReplay = require(ExpChat.connectHistoryReplay)
local createHistoryReplayReporter = require(ExpChat.createHistoryReplayReporter)
local isHistoricalMessage = require(ExpChat.isHistoricalMessage)
local whenFirstTrue = require(ExpChat.whenFirstTrue)
local whenPresetAccessKnown = require(script.helpers.whenPresetAccessKnown)
local prefixWithPresetIcon = require(script.helpers.prefixWithPresetIcon)
local getChannelsWithKeptHistory = require(ExpChat.getChannelsWithKeptHistory)
local fFlagExpChatPerfTrackerTabName = require(parent.ChatUIPrimitives).Flags.FFlagExpChatPerfTrackerTabName
local selectSelectedTabName = require(ExpChat.selectSelectedTabName)

local Flags = ExpChat.Flags

local getEngineFeatureFlagEnableDisplayBubble = require(Flags.getEngineFeatureFlagEnableDisplayBubble)
local getFFlagUnreduxLastInputTypeChanged = require(Flags.getFFlagUnreduxLastInputTypeChanged)
local getFFlagUseCharacterStore = ExpChatShared.Flags.getFFlagUseCharacterStore

local GetFFlagExpChatSuppressWelcomeMessageTabUnread = ExpChatShared.Flags.GetFFlagExpChatSuppressWelcomeMessageTabUnread
local getFFlagExpChatTelemetryEventTrigger = require(ExpChat.Flags.getFFlagExpChatTelemetryEventTrigger)
local FFlagExpChatWindowStatusEventFixes = require(Flags.FFlagExpChatWindowStatusEventFixes)
local throttlingPercentage = game:DefineFastInt("ExpChatMessageResponseThrottlePermyriad", 0)
local defineFastInt = game:DefineFastInt("ExpChatMessageResponseUserSamplePermyriad", 0)

local min = game:DefineFastInt("ExpChatHiddenMessagesPromptThresholdLowerBound", 10)

local max = game:DefineFastInt("ExpChatHiddenMessagesPromptThresholdUpperBound", 45)
local FFlagExpChatEnableFOMOUpsell = require(Flags.FFlagExpChatEnableFOMOUpsell)
local FFlagExpChatClearHiddenMessagesPostAgeCheck = require(Flags.FFlagExpChatClearHiddenMessagesPostAgeCheck)
local FFlagEnableInExpChatSummaryOnLua = require(Flags.FFlagEnableInExpChatSummaryOnLua)
local FFlagExpChatEnableCrossAgeChatActivity = require(Flags.FFlagExpChatEnableCrossAgeChatActivity)
local FFlagExpChatUnreadTabIndicatorV2Window = require(Flags.FFlagExpChatUnreadTabIndicatorV2Window)
local defineFastFlag = game:DefineFastFlag("ExpChatOnlyWakeTextForSelectedTab", false)
local FFlagExpChatFixOutgoingUniverseChatBubble = require(Flags.FFlagExpChatFixOutgoingUniverseChatBubble)
local FFlagExpChatHistoricalMessagesUnibarUnread = SharedFlags.FFlagExpChatHistoricalMessagesUnibarUnread
local FFlagExpChatRenderHistoricalMessages = SharedFlags.FFlagExpChatRenderHistoricalMessages
local FFlagExpChatReportHistoryReplayed = SharedFlags.FFlagExpChatReportHistoryReplayed
local FFlagExpChatUseAdorneeStore = SharedFlags.FFlagExpChatUseAdorneeStore
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagEnableModerateChatRemoteEvent = SharedFlags.FFlagEnableModerateChatRemoteEvent
local FFlagLuaSupportMicroGamepadPreferredInput = SharedFlags.FFlagLuaSupportMicroGamepadPreferredInput
local FFlagEnableClientSummarySystemMessageOnLua = SharedFlags.FFlagEnableClientSummarySystemMessageOnLua
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local defineFastFlag2 = game:DefineFastFlag("ExpChatRemoveSpaceFromTeamPrefix", false)
local FFlagAIRephraseSettingEnabled = SharedFlags.FFlagAIRephraseSettingEnabled
local FFlagChatSummariesSettingEnabled = SharedFlags.FFlagChatSummariesSettingEnabled
local FFlagEnableGlobalChat3pSummaryLuaApps = require(Flags.FFlagEnableGlobalChat3pSummaryLuaApps)
local FFlagExpChatEnableGlobalChatSummarySystemMessage = require(Flags.FFlagExpChatEnableGlobalChatSummarySystemMessage)
local defineFastFlag3 = game:DefineFastFlag("ExpChatSuppressGlobalSummaryTabUnread", false)
local FFlagExpChatRefactorEnabledMessageLogic = require(Flags.FFlagExpChatRefactorEnabledMessageLogic)
local FFlagExpChatMEUpdatedSystemMessage = require(Flags.FFlagExpChatMEUpdatedSystemMessage)
local FStringExpChatChatWithTFAmpFeatureName = require(Flags.FStringExpChatChatWithTFAmpFeatureName)
local FStringExpChatChatWithTFAmpNameSpace = require(Flags.FStringExpChatChatWithTFAmpNameSpace)

local ExpChatNewSystemMessagesExperimentation = require(parent.SocialExperiments).ExpChatNewSystemMessagesExperimentation

local ExpChatGlobalTabDefaultExperimentation = require(parent.SocialExperiments).ExpChatGlobalTabDefaultExperimentation
local isGlobalTabFirst = require(ExpChat.isGlobalTabFirst)
local getGlobalWelcomeMessageKey = require(ExpChat.getGlobalWelcomeMessageKey)
local FFlagExpChatGlobalTabDefault = require(Flags.FFlagExpChatGlobalTabDefault)
local FFlagExpChatStickyTabs = SharedFlags.FFlagExpChatStickyTabs
local FFlagChatTranslationReadsUserGameSettings = SharedFlags.FFlagChatTranslationReadsUserGameSettings
local StickyTabObserver = require(ExpChat.StickyTabs.StickyTabObserver)

function getChatTranslationEnabled()
	local success, result = pcall(function()
		if FFlagChatTranslationReadsUserGameSettings then
			return UserSettings().GameSettings.ChatTranslationEnabled
		end
		return TextChatService.ChatTranslationEnabled
	end)

	return success and result
end

local v = {
	eventName = "MessageResponse",
	backends = { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 10, 8 },
	description = "When a client receives a text chat message through TextChatService.",
	links = "https://github.rbx.com/Roblox/proto-schemas/blob/master/production/eventstream/social/message_response.proto",
}

local helpers = script.helpers
local setUpConfigurationObjects = require(helpers.setUpConfigurationObjects)
local setUpClientSettings = require(helpers.setUpClientSettings)
local waitForFirst = require(helpers.waitForFirst)
local shouldFilterGlobalMessage = require(helpers.shouldFilterGlobalMessage)
local hasUserSelectedTab = require(helpers.hasUserSelectedTab)
local writeVirtualSystemMessage = require(helpers.writeVirtualSystemMessage)
local shouldSkipHistoricalMessage = require(ExpChat.shouldSkipHistoricalMessage)

local context = ExpChatShared.context
local reportVersionLoaded = require(script.reportVersionLoaded)
local Version = ExpChatShared.Version
local AtomicBinding = require(ExpChat.AtomicBinding)
local ChatEnabledSystemMessage = require(script.SystemMessages.ChatEnabledSystemMessage)

local function watchPlayersService(state, store, messagesStore)
	result:trace("Watching Players service")

	local connections = {}
	local function onPlayerAdded(player)
		result:trace("Player added: {} {}", player.Name, tostring(player.UserId))

		local v = if isPlayerVerified(player) then true else nil
		store:dispatch(PlayerAdded(player.UserId, player.Name, player.DisplayName, v))

		if player == Players.LocalPlayer then
			result:trace("Found local player")

			player:GetPropertyChangedSignal("Team"):Connect(function()
				store:dispatch(LocalTeamChanged(player.Team))
			end)
		end

		local function getHumanoidBinding() -- 1 equivalent call inferred from this helper
			local function dispatchBubbleChatAdornee(data)
				local root = data.root
				local humanoid = data.humanoid
				local humanoidRootPart = data.humanoidRootPart

				if humanoid:IsA("Humanoid") and humanoidRootPart:IsA("BasePart") then
					if root and humanoidRootPart and player.Character == root then
						if FFlagExpChatUseAdorneeStore then
							context.adorneeStore.handleAdorneeAdded(player.UserId, root, humanoid)
						else
							store:dispatch(AdorneeAdded(player.UserId, root, humanoid))
						end
					end

					local diedConnection = humanoid.Died:Connect(function()
						if FFlagExpChatUseAdorneeStore then
							context.adorneeStore.handleHumanoidDied(player.UserId)
						else
							store:dispatch(HumanoidDied(player.UserId))
						end
					end)

					local function disconnectHumanoidDied()
						if diedConnection then
							diedConnection:Disconnect()
						end
					end

					return disconnectHumanoidDied
				end

				return function() end
			end
			local atomicBinding = AtomicBinding.new({
				humanoid = "Humanoid",
				humanoidRootPart = "HumanoidRootPart",
			}, dispatchBubbleChatAdornee)

			return atomicBinding
		end

		local humanoidBinding = getHumanoidBinding() -- inferred equivalent call

		local function onCharacterAdded(character)
			if not character.Parent then
				waitForFirst(character.AncestryChanged, player.CharacterAdded)
			end
			if player.Character ~= character or not character.Parent then
				result:debug("Mismatched or unparented character in onCharacterAdded for {}", tostring(player.UserId))
				return
			end

			if player == Players.LocalPlayer then
				result:debug("Local character loaded: {}", character.Name)
				store:dispatch(LocalCharacterLoaded(character))
			end

			if getFFlagUseCharacterStore() then
				context.characterStore.handleCharacterAdded(player.UserId, character)
			else
				store:dispatch(CharacterAdded(player.UserId, character))
			end
			humanoidBinding:bindRoot(character)
		end

		local function onCharacterRemoving(character)
			humanoidBinding:unbindRoot(character)
		end

		if player.Character then
			onCharacterAdded(player.Character)
		end

		local characterAddedConnection = player.CharacterAdded:Connect(onCharacterAdded)
		local characterRemovingConnection = player.CharacterRemoving:Connect(onCharacterRemoving)

		if not connections[player.UserId] then
			local connection = { characterAddedConnection, characterRemovingConnection }
			connections[player.UserId] = connection
		end
	end

	local function onNewPlayerAdded(player)
		onPlayerAdded(player)

		if Players.LocalPlayer then
			Promise.try(function()
				return player:IsFriendsWithAsync(Players.LocalPlayer.UserId)
			end)
				:andThen(function(flag)
					if flag then
						displaySystemMessage(
							"InGame.UnknownNamespace.GameChat.FriendChatNotifier.JoinMessage",
							{ RBX_NAME = player.DisplayName },
							"Roblox.Notification.Friend.Joined",
							state.translator,
							state.defaultSystemTextChannel
						)
					end
				end)
				:catch(function(err)
					result:error("Could not fetch friendship status. Error: {}", tostring(err))
				end)
		end
	end

	for _, player in pairs(Players:GetPlayers()) do
		if player:IsA("Player") then
			onPlayerAdded(player)
		end
	end
	Players.PlayerAdded:Connect(onNewPlayerAdded)

	Players.PlayerRemoving:Connect(function(player)
		result:trace("Player removed: {} {}", player.Name, tostring(player.UserId))

		if FFlagExpChatWindowStatusEventFixes and player == Players.LocalPlayer then
			local v, v2 = GetChatWindowStatusStore(false).flushFinalDuration(os.clock())
			if v2 then
				TextChatService:SendExpChatWindowStatusChange(
					v.closedDuration,
					v.openDuration,
					v.backgroundIdleDuration,
					v.textIdleDuration
				)
			end
		end

		store:dispatch(PlayerRemoved(player.UserId))

		messagesStore.handlePlayerRemoved(player.UserId)

		if FFlagExpChatUseAdorneeStore then
			context.adorneeStore.handlePlayerRemoved(player.UserId)
		end

		if getFFlagUseCharacterStore() then
			context.characterStore.handlePlayerRemoved(player.UserId)
		end

		local connection = connections[player.UserId]
		if connection then
			for _, connection2 in ipairs(connection) do
				connection2:Disconnect()
			end
			connections[player.UserId] = nil
		end
	end)
end

local functions = {
	canUserChatAsync = function(userId)
		return Chat:CanUserChatAsync(userId)
	end,
}

local function onIncomingMessage(data)
	if getFFlagExpChatProtectedChatInternalAPIs() then
		result:trace(
			"System OnIncomingMessage started: PrefixTextInternal: {} TextInternal: {}",
			data.PrefixTextInternal,
			data.TextInternal
		)
	else
		result:trace("System OnIncomingMessage started: {} {}", data.PrefixText, data.Text)
	end
	local textChatMessageProperties = Instance.new("TextChatMessageProperties")

	if FFlagEnableInExpChatSummaryOnLua then
		textChatMessageProperties.Text = generateRichSystemMessageTextFormat(
			if getFFlagExpChatProtectedChatInternalAPIs() then data.TextInternal else data.Text,
			not not string.find(data.Metadata, "Error")
		)
	else
		textChatMessageProperties.Text = string.format(
			'<font color="#%s">%s</font>',
			if string.find(data.Metadata, "Error") then UIBlox.App.Style.Colors.Red:ToHex() else UIBlox.App.Style.Colors.LightGrey:ToHex(),
			if getFFlagExpChatProtectedChatInternalAPIs() then data.TextInternal else data.Text
		)
	end
	result:trace(
		"System OnIncomingMessage finished: {} {}",
		textChatMessageProperties.PrefixText,
		textChatMessageProperties.Text
	)

	return textChatMessageProperties
end

return function(state)
	result:trace("mountClientApp started")

	state = Dictionary.join(functions, state)
	local textChatService = state.textChatService or TextChatService

	local store = createStore()
	createDispatchBindableEvent(store)
	bindableEventQueue:flush()

	watchForErrors(game:GetService("ScriptContext"), state.script, false)

	context.translator = state.translator

	context.store = store

	if FFlagExpChatUseAdorneeStore then
		context.adorneeStore = GetAdorneeStore(false)
	end

	if FFlagExpChatUseProximityStore then
		context.proximityStore = GetProximityStore(false)
	end

	local messagesStore = GetMessagesStore(false)
	local channelTabsStore = if FFlagExpChatUseChannelTabsStore then GetChannelTabsStore(false) else nil

	local flag = messagesStore ~= nil
	local v2 = {
		messagesStore = messagesStore,
		channelTabsStore = channelTabsStore,
		store = store,
		suppressWelcomeMessageTabUnread = GetFFlagExpChatSuppressWelcomeMessageTabUnread(),
		resetTextTransparency = function(p: string)
			local v = not defineFastFlag or isMessageForOpenChannel(store:getState(), nil, p)
			if v then
				GetTransparencyStore(false).resetTextTransparency()
			end
		end,
	}
	local function showWelcomeSystemMessage(data, textChannel)
		if not flag then
			displaySystemMessage(data.key, data.args, data.metadata, state.translator, textChannel)
			return
		end
		if not textChannel then
			return
		end
		local success, result = pcall(function()
			return state.translator:FormatByKey(data.key, data.args)
		end)
		if not success or type(result) ~= "string" or result == "" then
			return
		end
		writeVirtualSystemMessage(v2, {
			text = result,
			channelName = textChannel.Name,
			metadata = data.metadata,
			textChannel = textChannel,
		})
	end
	local function showVirtualChatEnabledSystemMessage(p: string, p2, p3: string)
		local defaultSystemTextChannel = state.defaultSystemTextChannel
		if not defaultSystemTextChannel then
			return
		end
		local success, text = pcall(function()
			return state.translator:FormatByKey(p, p2)
		end)
		if not success or type(text) ~= "string" or text == "" then
			text = p3
		end
		writeVirtualSystemMessage(v2, {
			text = text,
			channelName = "RBXGeneral",
			metadata = "Roblox.ChatEnabled.Info",
			textChannel = defaultSystemTextChannel,
		})
	end
	local chatConfigurationStore = if FFlagExpChatUseChatConfigStore then GetChatConfigurationStore(false) else nil
	local chatStatusStore = GetChatStatusStore(false)

	context.messagesStore = messagesStore

	context.globalMutedUsersStore = GetGlobalMutedUsersStore(false)

	if getFFlagUseCharacterStore() then
		context.characterStore = GetCharacterStore(false)
	end

	if state.analytics then
		Analytics.with(state.analytics)
	end
	if not getFFlagUnreduxLastInputTypeChanged() then
		UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
			store:dispatch(LastInputTypeChanged(lastInputType))
		end)
	end

	if state.defaultSystemTextChannel then
		state.defaultSystemTextChannel.OnIncomingMessage = onIncomingMessage
	else
		Chat:GetPropertyChangedSignal("IsAutoMigrated"):Once(function()
			local rbxSystem = textChatService:FindFirstChild("RBXSystem", true)
			if rbxSystem and rbxSystem:IsA("TextChannel") then
				state.defaultSystemTextChannel = rbxSystem
				rbxSystem.OnIncomingMessage = onIncomingMessage
			end
		end)
	end

	setUpConfigurationObjects(store, state)
	setUpClientSettings(store)
	if FFlagExpChatInitializeWindowFromGameSettings then
		store:dispatch(ChatTopBarButtonActivated(UserSettings().GameSettings.ChatVisible))
	end

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer:GetPropertyChangedSignal("Team"):Connect(function()
			local team = localPlayer.Team
			if team then
				displaySystemMessage(
					"InGame.UnknownNamespace.GameChat_TeamChat_NowInTeam",
					{ RBX_NAME = team.Name },
					"Roblox.Team.Success.NowInTeam",
					state.translator,
					state.defaultSystemTextChannel
				)
			end
		end)
	end

	local byStatus = {
		[Enum.TextChatMessageStatus.Floodchecked] = {
			key = "CoreScripts.TextChat.MessageStatus.Warning.Floodchecked",
			metadata = "Roblox.MessageStatus.Warning.Floodchecked",
		},
		[Enum.TextChatMessageStatus.TextFilterFailed] = {
			key = "CoreScripts.TextChat.MessageStatus.Warning.TextFilterFailed",
			metadata = "Roblox.MessageStatus.Warning.TextFilterFailed",
		},
		[Enum.TextChatMessageStatus.InvalidPrivacySettings] = {
			key = "CoreScripts.TextChat.MessageStatus.Warning.InvalidPrivacySettings",
			metadata = "Roblox.MessageStatus.Warning.InvalidPrivacySettings",
		},
		[Enum.TextChatMessageStatus.MessageTooLong] = {
			key = "CoreScripts.TextChat.MessageStatus.Warning.MessageTooLong",
			metadata = "Roblox.MessageStatus.Warning.MessageTooLong",
		},
		[Enum.TextChatMessageStatus.ModerationTimeout] = {
			key = "CoreScripts.TextChat.MessageStatus.Warning.ModerationTimeout",
			metadata = "Roblox.MessageStatus.Warning.ModerationTimeout",
		},
		[Enum.TextChatMessageStatus.Unknown] = {
			key = "CoreScripts.TextChat.MessageStatus.Warning.Unknown",
			metadata = "Roblox.MessageStatus.Warning.Unknown",
		},
	}

	local function processHistoricalMessage(p, p2: string?, flag: boolean?) -- 2 equivalent calls inferred from this helper
		local flag2 = localPlayer ~= nil and p.TextSource ~= nil and p.TextSource.UserId == localPlayer.UserId
		messagesStore.handleIncomingOrOutgoingMessage(p, flag2, p2, flag, true)
	end

	local function _processIncomingMessageCore(data, childName: string?, flag: boolean?)
		if FFlagExpChatRenderHistoricalMessages and isHistoricalMessage(data) then
			processHistoricalMessage(data, childName, flag) -- inferred equivalent call
			return
		end
		if shouldSkipHistoricalMessage(data) then
			return
		end
		if getFFlagExpChatProtectedChatInternalAPIs() then
			result:debug(
				"Incoming MessageReceived Status: {} TextInternal: {}",
				data.Status.Name,
				data.TextInternal
			)
		else
			result:debug(
				"Incoming MessageReceived Status: {} Text: {}",
				data.Status.Name,
				data.Text
			)
		end
		local userId = data.TextSource and data.TextSource.UserId or "UNKNOWN_TEXT_SOURCE_USER_ID"

		if userId ~= (localPlayer and localPlayer.UserId or "UNKNOWN_LOCAL_USER_ID") then
			expChatPerfTracker.start(
				expChatPerfTracker.Events.MessageReceiveToWindowRenderInterval,
				{ messageId = data.MessageId },
				if fFlagExpChatPerfTrackerTabName then { tabName = selectSelectedTabName(store:getState()) } else nil
			)
		end

		if localPlayer then
			reportMessageReceived(localPlayer.UserId, data)
		end

		if localPlayer and data.TextSource and data.TextSource.UserId ~= localPlayer.UserId then
			local data2 = handleChannelWelcomeMessage(data, localPlayer)
			if data2 then
				showWelcomeSystemMessage(data2, data.TextChannel)
			end
		end

		local v3 = localPlayer and data.TextSource and data.TextSource.UserId == localPlayer.UserId

		local messageForOpenChannel = true
		if defineFastFlag then
			messageForOpenChannel = isMessageForOpenChannel(store:getState(), data, childName)
		end

		messagesStore.handleIncomingOrOutgoingMessage(data, v3, childName, flag)
		if messageForOpenChannel then
			GetTransparencyStore(false).resetTextTransparency()
		end

		if FFlagExpChatUseChannelTabsStore and channelTabsStore then
			channelTabsStore.handleIncomingOrOutgoingMessage(data, v3, childName)
		elseif FFlagExpChatUnreadTabIndicatorV2Window then
			store:dispatch(
				MarkChannelUnreadForIncomingMessage(data, v3, childName, flag)
			)
		end

		local entry = byStatus[data.Status]
		local v4
		if
			FFlagExpChatDictationStopOnRateLimit
			and DictationRateLimit.onIncomingMessage(data, localPlayer and localPlayer.UserId)
		then
			local stoppedMessage = DictationRateLimit.getStoppedMessage(state.translator)
			if stoppedMessage ~= "" then
				v4 = stoppedMessage
			end
		end

		if entry then
			local success, v5

			if FFlagExpChatDictationStopOnRateLimit then
				if v4 then
					success = true
					v5 = v4
				else
					success, v5 = pcall(function()
						return state.translator:FormatByKey(entry.key)
					end)
				end
			else
				success, v5 = pcall(function()
					return state.translator:FormatByKey(entry.key)
				end)
			end
			local v6 = success and v5 and v5 ~= ""

			if childName and v6 then
				messagesStore.addSystemMessage(
					v5,
					childName,
					if GetFFlagExpChatSuppressWelcomeMessageTabUnread() then entry.metadata else nil
				)

				if
					FFlagExpChatUseChannelTabsStore
					and channelTabsStore
					and (
						not GetFFlagExpChatSuppressWelcomeMessageTabUnread()
						or not shouldSuppressUnreadForTabMetadata(entry.metadata)
					)
				then
					channelTabsStore.markChannelUnread(childName)
				elseif FFlagExpChatUnreadTabIndicatorV2Window then
					store:dispatch(
						MarkChannelUnreadForSystemMessage(
							v5,
							childName,
							if GetFFlagExpChatSuppressWelcomeMessageTabUnread() then entry.metadata else nil
						)
					)
				end
			else
				local defaultSystemTextChannel = state.defaultSystemTextChannel
				if childName then
					local textChannel = textChatService:FindFirstChild(childName)
					if textChannel and textChannel:IsA("TextChannel") then
						defaultSystemTextChannel = textChannel
					end
				end
				if FFlagExpChatDictationStopOnRateLimit then
					if v4 and defaultSystemTextChannel then
						defaultSystemTextChannel:DisplaySystemMessage(
							sanitizeForRichText(v4),
							entry.metadata
						)
					else
						displaySystemMessage(entry.key, nil, entry.metadata, state.translator, defaultSystemTextChannel)
					end
				else
					displaySystemMessage(entry.key, nil, entry.metadata, state.translator, defaultSystemTextChannel)
				end
			end
		end

		if shouldSendHighFrequencyTelemetry(defineFastInt) then
			Analytics:TelemetryLogEvent(v, { messageStatus = data.Status.Name }, {
				Enum.TelemetryStandardizedField.AddOsInfo,
				Enum.TelemetryStandardizedField.AddUniverseId,
				Enum.TelemetryStandardizedField.AddPlaceId,
			})
		end
	end

	local function processIncomingMessage(data, childName: string?) -- 2 equivalent calls inferred from this helper
		_processIncomingMessageCore(data, childName, nil)
	end

	local function processIncomingMessageWithOptions(data, p) -- 2 equivalent calls inferred from this helper
		_processIncomingMessageCore(
			data,
			p and p.channelNameOverride,
			p and p.isUniverseChat
		)
	end

	local function handleMessageReceived(descendant)
		store:dispatch(TextChannelCreated(descendant))

		local enabled = false
		local channelTabsConfiguration = textChatService:FindFirstChildOfClass("ChannelTabsConfiguration")
		if channelTabsConfiguration then
			enabled = channelTabsConfiguration.Enabled
		end

		if string.find(descendant.Name, "RBXGeneral") then
			descendant.OnIncomingMessage = function(data)
				local textChatMessageProperties = Instance.new("TextChatMessageProperties")

				if data.TextSource then
					local nameColor = GetNameColor(data.TextSource.UserId)
					if not data.ChatWindowMessageProperties then
						local v
						if getFFlagExpChatProtectedChatInternalAPIs() then
							v = data.PrefixTextInternal
						else
							v = data.PrefixText
						end
						textChatMessageProperties.PrefixText = string.format(
							'<font color="#%s">%s</font>',
							nameColor:ToHex(),
							v
						)
					end
				end

				return textChatMessageProperties
			end
		elseif string.find(descendant.Name, "^RBXTeam") then
			descendant.OnIncomingMessage = function(data)
				local v
				if getFFlagExpChatProtectedChatInternalAPIs() then
					v = data.PrefixTextInternal
				else
					v = data.PrefixText
				end
				if getFFlagExpChatProtectedChatInternalAPIs() then
					result:trace(
						"Team OnIncomingMessage started: PrefixTextInternal: {} TextInternal: {}",
						v,
						data.TextInternal
					)
				else
					result:trace("Team OnIncomingMessage started: {} {}", v, data.Text)
				end
				local textChatMessageProperties = Instance.new("TextChatMessageProperties")

				if Players.LocalPlayer then
					local color = Players.LocalPlayer.TeamColor.Color

					local v3
					if defineFastFlag2 then
						v3 = enabled and "" or #(v or "") > 0 and "[Team] " or "[Team]"
					else
						v3 = enabled and "" or "[Team] "
					end

					textChatMessageProperties.PrefixText = string.format(
						'<font color="#%s">%s%s</font>',
						color:ToHex(),
						v3,
						v
					)
				end

				result:trace(
					"Team OnIncomingMessage finished: {} {}",
					textChatMessageProperties.PrefixText,
					textChatMessageProperties.Text
				)

				return textChatMessageProperties
			end
		elseif string.find(descendant.Name, "^RBXWhisper") and localPlayer then
			descendant.OnIncomingMessage = function(data): Instance?
				local textSource = data.TextSource
				if textSource then
					local otherDisplayNameInWhisperChannel = getOtherDisplayNameInWhisperChannel(descendant, localPlayer)
					if otherDisplayNameInWhisperChannel then
						local formatted
						if not enabled then
							if textSource.UserId == localPlayer.UserId then
								formatted = state.translator:FormatByKey(
									"CoreScripts.TextChat.WhisperChat.PrefixText.Outgoing",
									{ RBX_NAME = otherDisplayNameInWhisperChannel }
								)
							else
								formatted = state.translator:FormatByKey(
									"CoreScripts.TextChat.WhisperChat.PrefixText.Incoming",
									{ RBX_NAME = otherDisplayNameInWhisperChannel }
								)
							end
						end

						local textChatMessageProperties = Instance.new("TextChatMessageProperties")
						local nameColor = GetNameColor(textSource.UserId)
						textChatMessageProperties.PrefixText = string.format(
							'%s<font color="#%s">%s</font>',
							if formatted then formatted .. " " else "",
							nameColor:ToHex(),
							if getFFlagExpChatProtectedChatInternalAPIs() then data.PrefixTextInternal else data.PrefixText
						)

						return textChatMessageProperties
					end
				end
				return nil
			end
		end

		descendant.MessageReceived:Connect(function(data)
			if shouldSkipHistoricalMessage(data) then
				return
			end
			if FFlagExpChatDictationContinuousSafetyReminder then
				DictationSafetyReminder.onIncomingMessage(data)
			end
			if GetFFlagTextChatEnableUniverseChatTabs() then
				processIncomingMessage(data) -- inferred equivalent call
				return
			end

			if getFFlagExpChatProtectedChatInternalAPIs() then
				result:debug(
					"Incoming MessageReceived Status: {} TextInternal: {}",
					data.Status.Name,
					data.TextInternal
				)
			else
				result:debug(
					"Incoming MessageReceived Status: {} Text: {}",
					data.Status.Name,
					data.Text
				)
			end
			local userId = data.TextSource and data.TextSource.UserId or "UNKNOWN_TEXT_SOURCE_USER_ID"

			if userId ~= (localPlayer and localPlayer.UserId or "UNKNOWN_LOCAL_USER_ID") then
				expChatPerfTracker.start(
					expChatPerfTracker.Events.MessageReceiveToWindowRenderInterval,
					{ messageId = data.MessageId },
					if fFlagExpChatPerfTrackerTabName then { tabName = selectSelectedTabName(store:getState()) } else nil
				)
			end

			if localPlayer then
				reportMessageReceived(localPlayer.UserId, data)
			end

			if localPlayer and data.TextSource and data.TextSource.UserId ~= localPlayer.UserId then
				local data2 = handleChannelWelcomeMessage(data, localPlayer)
				if data2 then
					showWelcomeSystemMessage(data2, data.TextChannel)
				end
			end

			local v3 = localPlayer and data.TextSource and data.TextSource.UserId == localPlayer.UserId

			messagesStore.handleIncomingOrOutgoingMessage(data, v3)
			GetTransparencyStore(false).resetTextTransparency()

			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.handleIncomingOrOutgoingMessage(data, v3)
			elseif FFlagExpChatUnreadTabIndicatorV2Window then
				store:dispatch(MarkChannelUnreadForIncomingMessage(data, v3))
			end

			if data.Status == Enum.TextChatMessageStatus.Floodchecked then
				if FFlagExpChatDictationStopOnRateLimit then
					local v4
					if DictationRateLimit.onIncomingMessage(data, localPlayer and localPlayer.UserId) then
						local stoppedMessage = DictationRateLimit.getStoppedMessage(state.translator)
						if stoppedMessage ~= "" then
							v4 = stoppedMessage
						end
					end
					if v4 and state.defaultSystemTextChannel then
						state.defaultSystemTextChannel:DisplaySystemMessage(
							sanitizeForRichText(v4),
							"Roblox.MessageStatus.Warning.Floodchecked"
						)
					else
						displaySystemMessage(
							"CoreScripts.TextChat.MessageStatus.Warning.Floodchecked",
							nil,
							"Roblox.MessageStatus.Warning.Floodchecked",
							state.translator,
							state.defaultSystemTextChannel
						)
					end
				else
					displaySystemMessage(
						"CoreScripts.TextChat.MessageStatus.Warning.Floodchecked",
						nil,
						"Roblox.MessageStatus.Warning.Floodchecked",
						state.translator,
						state.defaultSystemTextChannel
					)
				end
			elseif data.Status == Enum.TextChatMessageStatus.TextFilterFailed then
				displaySystemMessage(
					"CoreScripts.TextChat.MessageStatus.Warning.TextFilterFailed",
					nil,
					"Roblox.MessageStatus.Warning.TextFilterFailed",
					state.translator,
					state.defaultSystemTextChannel
				)
			elseif data.Status == Enum.TextChatMessageStatus.InvalidPrivacySettings then
				displaySystemMessage(
					"CoreScripts.TextChat.MessageStatus.Warning.InvalidPrivacySettings",
					nil,
					"Roblox.MessageStatus.Warning.InvalidPrivacySettings",
					state.translator,
					state.defaultSystemTextChannel
				)
			elseif data.Status == Enum.TextChatMessageStatus.MessageTooLong then
				displaySystemMessage(
					"CoreScripts.TextChat.MessageStatus.Warning.MessageTooLong",
					nil,
					"Roblox.MessageStatus.Warning.MessageTooLong",
					state.translator,
					state.defaultSystemTextChannel
				)
			elseif data.Status == Enum.TextChatMessageStatus.ModerationTimeout then
				displaySystemMessage(
					"CoreScripts.TextChat.MessageStatus.Warning.ModerationTimeout",
					nil,
					"Roblox.MessageStatus.Warning.ModerationTimeout",
					state.translator,
					state.defaultSystemTextChannel
				)
			elseif data.Status == Enum.TextChatMessageStatus.Unknown then
				displaySystemMessage(
					"CoreScripts.TextChat.MessageStatus.Warning.Unknown",
					nil,
					"Roblox.MessageStatus.Warning.Unknown",
					state.translator,
					state.defaultSystemTextChannel
				)
			end
			if shouldSendHighFrequencyTelemetry(defineFastInt) then
				Analytics:TelemetryLogEvent(v, { messageStatus = data.Status.Name }, {
					Enum.TelemetryStandardizedField.AddOsInfo,
					Enum.TelemetryStandardizedField.AddUniverseId,
					Enum.TelemetryStandardizedField.AddPlaceId,
				})
			end
		end)
	end

	local function watchTextChatCommand(descendant) -- 2 equivalent calls inferred from this helper
		descendant.Triggered:Connect(function()
			Analytics.FireClientAnalyticsWithEventName("CommandSent", {
				commandName = descendant.Name,
			})
		end)
	end

	for _, descendant in pairs(textChatService:GetDescendants()) do
		if descendant:IsA("TextChannel") then
			handleMessageReceived(descendant)
		elseif descendant:IsA("TextChatCommand") then
			watchTextChatCommand(descendant) -- inferred equivalent call
		end
	end

	local flag2 = false
	local done = false
	local nameSet = {}

	local done2 = false
	local function tryLogExposureNewSystemMessages() -- 6 equivalent calls inferred from this helper
		if not ExpChatNewSystemMessagesExperimentation.isExperimentEnabled or done2 then
			return
		end

		done2 = true
		ExpChatNewSystemMessagesExperimentation.logExposure()
	end

	local function postProcessSummarySystemMessage(message: string)
		return summaryMessageRichText.wrapInSummaryMutedStyle(
			`{summaryMessageRichText.getSummaryIconPrefix()} {message}`
		)
	end

	local function tryShowSummarySystemMessageOnChannel(textChannel)
		if not textChannel then
			return
		end

		if not flag2 then
			return
		end

		if nameSet[textChannel.Name] then
			return
		end

		if textChannel.Name ~= "RBXGeneral" then
			return
		end

		nameSet[textChannel.Name] = true

		if ExpChatNewSystemMessagesExperimentation.isExperimentEnabled then
			tryLogExposureNewSystemMessages() -- inferred equivalent call
		end
		if flag then
			local newSystemMessagesEnabled = ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
			local text = newSystemMessagesEnabled
				and "CoreScripts.TextChat.Description.RobloxSummarizesMessagesFromAllPlayers"
				or "CoreScripts.TextChat.ChatWindow.SummarySystemMessage"
			local text2 = newSystemMessagesEnabled and "Roblox summarizes messages from players of all ages."
				or "Roblox auto-generates summaries of players' messages."

			local success, text3 = pcall(function()
				return state.translator:FormatByKey(text)
			end)
			if not success or type(text3) ~= "string" or text3 == "" then
				text3 = text2
			end
			writeVirtualSystemMessage(v2, {
				text = text3,
				channelName = textChannel.Name,
				metadata = "Roblox.Summary.Info",
				postProcessMessage = postProcessSummarySystemMessage,
				textChannel = textChannel,
			})
		else
			displaySystemMessage(
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "CoreScripts.TextChat.Description.RobloxSummarizesMessagesFromAllPlayers"
					or "CoreScripts.TextChat.ChatWindow.SummarySystemMessage",
				nil,
				"Roblox.Summary.Info",
				state.translator,
				textChannel,
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "Roblox summarizes messages from players of all ages."
					or "Roblox auto-generates summaries of players' messages.",
				postProcessSummarySystemMessage
			)
		end
	end

	local function tryAddThirdPartySummaryGlobalSystemMessage()
		if
			done
			or not (
				flag2
				and FFlagExpChatEnableGlobalChatSummarySystemMessage
				and GetFFlagTextChatEnableUniverseChatTabs()
				and textChatService:HasAllocatedUniverseChatContext("global")
			)
		then
			return
		end

		local formatted = state.translator:FormatByKey("CoreScripts.TextChat.ChatWindow.SummarySystemMessage")
		local text = defineFastFlag3 and "Roblox.Summary.GlobalChat" or nil
		done = true
		messagesStore.addSystemMessage(
			formatted,
			"RBXGlobal",
			text,
			postProcessSummarySystemMessage
		)
	end

	textChatService.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("TextChannel") then
			handleMessageReceived(descendant)
			if FFlagEnableInExpChatSummaryOnLua and FFlagEnableClientSummarySystemMessageOnLua then
				tryShowSummarySystemMessageOnChannel(descendant)
			end
		elseif descendant:IsA("TextChatCommand") then
			watchTextChatCommand(descendant) -- inferred equivalent call
		end
	end)

	textChatService.DescendantRemoving:Connect(function(textChannel)
		if textChannel:IsA("TextChannel") then
			store:dispatch(TextChannelRemoved(textChannel))

			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.handleChannelRemoved(textChannel.Name)
			end
		end
	end)

	if FFlagEnableInExpChatSummaryOnLua then
		textChatService.ChatActionReceived:Connect(function(data)
			if getFFlagExpChatProtectedChatInternalAPIs() then
				result:debug(
					"Incoming ChatActionReceived ChatActionType: {}, TextInternal: {}",
					data.ChatActionType,
					data.TextInternal
				)
			else
				result:debug(
					"Incoming ChatActionReceived ChatActionType: {}, Text: {}",
					data.ChatActionType,
					data.Text
				)
			end

			if data.ChatActionType == TextChatMessageChatActionType.Summary then
				if FFlagEnableGlobalChat3pSummaryLuaApps then
					processIncomingMessageWithOptions(data, if data.TextChannel == nil then { -- inferred equivalent call
						channelNameOverride = "RBXGlobal",
						isUniverseChat = true,
					} else nil)
				else
					processIncomingMessage(data) -- inferred equivalent call
				end
			else
				result:error("Unknown ChatActionType: {}", data.ChatActionType)
			end
		end)
	end

	if FFlagEnableInExpChatSummaryOnLua or FFlagAIRephraseSettingEnabled or FFlagChatSummariesSettingEnabled then
		coroutine.wrap(function()
			local expChatFeatureValueChanged = RobloxReplicatedStorage:WaitForChild("ExpChatFeatureValueChanged", 10)
			if expChatFeatureValueChanged then
				expChatFeatureValueChanged.OnClientEvent:Connect(function(userId: number, kind: string, kind2: string)
					result:debug(
						"Incoming ExpChatFeatureValueChanged userId: {}, featureName: {}, featureValue: {}",
						userId,
						kind,
						kind2
					)
					if localPlayer and userId == localPlayer.UserId then
						if
							FFlagEnableClientSummarySystemMessageOnLua
							and kind == "EligibleForThirdPartySummary"
							and not FFlagChatSummariesSettingEnabled
						then
							flag2 = kind2 == "true"
							if flag2 then
								for _, textChannel in textChatService:GetDescendants() do
									if textChannel:IsA("TextChannel") then
										tryShowSummarySystemMessageOnChannel(textChannel)
									end
								end
								tryAddThirdPartySummaryGlobalSystemMessage()
							end
						end
						if FFlagAIRephraseSettingEnabled and kind == "AIRephraseSettingStatus" then
							GetUserChatSettingsStore.updateExpChatFeatureValue(kind, kind2)
						end
						if FFlagChatSummariesSettingEnabled and kind == "AllowThirdPartySummary" then
							GetUserChatSettingsStore.updateExpChatFeatureValue(kind, kind2)
							flag2 = kind2 == "Enabled"
							if flag2 then
								for _, textChannel in textChatService:GetDescendants() do
									if textChannel:IsA("TextChannel") then
										tryShowSummarySystemMessageOnChannel(textChannel)
									end
								end
								tryAddThirdPartySummaryGlobalSystemMessage()
							end
						end
					end
				end)
			end
		end)()
	end

	local function markChannelsUnreadForKeptHistory(list)
		local getHistoricalWindowMessageCount = messagesStore.getHistoricalWindowMessageCount

		local channels = getChannelsWithKeptHistory(
			list,
			if getHistoricalWindowMessageCount then getHistoricalWindowMessageCount(false) else 0
		)

		for k, channel in channels do
			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.markChannelUnread(k)
			elseif FFlagExpChatUnreadTabIndicatorV2Window then
				store:dispatch(MarkChannelUnreadForIncomingMessage(channel, false))
			end
		end
	end

	if FFlagExpChatRenderHistoricalMessages then
		whenFirstTrue(messagesStore.getCanLocalUserChat, function()
			local historyReplayReporter = if FFlagExpChatReportHistoryReplayed
				then createHistoryReplayReporter({
					getHistoricalCount = if messagesStore.getHistoricalWindowMessageCount
						then function()
							return messagesStore.getHistoricalWindowMessageCount(false)
						end
						else nil,
				})
				else nil

			connectHistoryReplay(function(list)
				messagesStore.batchWrites(function()
					for _, item in list do
						processHistoricalMessage(item) -- inferred equivalent call
					end
				end)

				if FFlagExpChatHistoricalMessagesUnibarUnread then
					markChannelsUnreadForKeptHistory(list)
				end

				if historyReplayReporter then
					historyReplayReporter(#list)
				end
			end)
		end)
	end

	textChatService.SendingMessage:Connect(function(data)
		if FFlagExpChatDictationContinuousSafetyReminder then
			DictationSafetyReminder.onOutgoingMessage(data)
		end
		expChatPerfTracker.start(
			expChatPerfTracker.Events.MessageSendToWindowRenderInterval,
			{ messageId = data.MessageId },
			if fFlagExpChatPerfTrackerTabName then { tabName = selectSelectedTabName(store:getState()) } else nil
		)
		if getFFlagExpChatProtectedChatInternalAPIs() then
			result:debug(
				"Outgoing SendingMessage Status: {} TextInternal: {}",
				data.Status.Name,
				data.TextInternal
			)
		else
			result:debug(
				"Outgoing SendingMessage Status: {} Text: {}",
				data.Status.Name,
				data.Text
			)
		end

		if localPlayer then
			local data2 = handleChannelWelcomeMessage(data, localPlayer)
			if data2 and data2.key then
				showWelcomeSystemMessage(data2, data.TextChannel)
			end
		end

		messagesStore.handleIncomingOrOutgoingMessage(data, true)

		local textChannel = data.TextChannel
		if textChannel then
			Analytics.FireClientAnalyticsWithEventName("MessageSent", {
				channelName = textChannel.Name,
				totalParticipants = countParticipantsInTextChannel(textChannel),
			})
		end
	end)

	local function connectSendingUniverseChatMessage() -- 1 equivalent call inferred from this helper
		if not GetFFlagTextChatEnableUniverseChatTabs() then
			return
		end
		textChatService.SendingUniverseChatMessage:Connect(function(data)
			if FFlagExpChatDictationContinuousSafetyReminder then
				DictationSafetyReminder.onOutgoingMessage(data)
			end
			expChatPerfTracker.start(
				expChatPerfTracker.Events.MessageSendToWindowRenderInterval,
				{ messageId = data.MessageId },
				if fFlagExpChatPerfTrackerTabName then { tabName = selectSelectedTabName(store:getState()) } else nil
			)
			if getFFlagExpChatProtectedChatInternalAPIs() then
				result:debug(
					"Outgoing SendingMessage Status: {} TextInternal: {}",
					data.Status.Name,
					data.TextInternal
				)
			else
				result:debug(
					"Outgoing SendingMessage Status: {} Text: {}",
					data.Status.Name,
					data.Text
				)
			end

			if localPlayer then
				local data2 = handleChannelWelcomeMessage(data, localPlayer)
				if data2 and data2.key then
					showWelcomeSystemMessage(data2, data.TextChannel)
				end
			end

			local chatInputBarConfiguration = textChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			local text = (not chatInputBarConfiguration or not chatInputBarConfiguration.TargetTextChannel)
				and "RBXGlobal"
				or nil

			if FFlagExpChatGlobalTabDefault and selectSelectedTabName(store:getState()) == "RBXGlobal" then
				text = "RBXGlobal"
			end

			messagesStore.handleIncomingOrOutgoingMessage(
				data,
				true,
				text,
				if FFlagExpChatFixOutgoingUniverseChatBubble then true else nil
			)

			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.handleIncomingOrOutgoingMessage(data, true, text)
			end

			local textChannel = data.TextChannel
			if textChannel then
				Analytics.FireClientAnalyticsWithEventName("MessageSent", {
					channelName = textChannel.Name,
					totalParticipants = countParticipantsInTextChannel(textChannel),
				})
			end
		end)
	end

	connectSendingUniverseChatMessage() -- inferred equivalent call

	if FFlagExpChatStickyTabs then
		StickyTabObserver:start(store)
	end

	local function isInstanceALocalTextChannelParticipant(textSource) -- 4 equivalent calls inferred from this helper
		return textSource
			and textSource:IsA("TextSource")
			and Players.LocalPlayer
			and Players.LocalPlayer.UserId == textSource.UserId
	end

	local function getChannelTabIndex(name: string): number -- 1 equivalent call inferred from this helper
		if name == "RBXGeneral" then
			return 1
		elseif name == "RBXGlobal" then
			return 2
		end
		return 3
	end

	for _, textChannel in pairs(textChatService:GetDescendants()) do
		if
			textChannel.Parent
			and textChannel.Parent:IsA("TextChannel")
			and isInstanceALocalTextChannelParticipant(textChannel) -- inferred equivalent call
		then
			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.handleLocalTextChannelParticipantAdded(textChannel.Parent)
			else
				store:dispatch(LocalTextChannelParticipantAdded(textChannel.Parent))
			end
		end

		if textChannel:IsA("TextChannel") then
			textChannel.DescendantRemoving:Connect(function(descendant)
				if isInstanceALocalTextChannelParticipant(descendant) then -- inferred equivalent call
					store:dispatch(LocalTextChannelParticipantRemoved(textChannel))

					if FFlagExpChatUseChannelTabsStore and channelTabsStore then
						local name = textChannel.Name
						channelTabsStore.handleChannelRemoved(name)
					end
				end
			end)
		end
	end

	textChatService.DescendantAdded:Connect(function(textChannel)
		if
			textChannel.Parent
			and textChannel.Parent:IsA("TextChannel")
			and isInstanceALocalTextChannelParticipant(textChannel) -- inferred equivalent call
		then
			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.handleLocalTextChannelParticipantAdded(textChannel.Parent)
			else
				store:dispatch(LocalTextChannelParticipantAdded(textChannel.Parent))
			end
		end

		if textChannel:IsA("TextChannel") then
			textChannel.DescendantRemoving:Connect(function(descendant)
				if isInstanceALocalTextChannelParticipant(descendant) then -- inferred equivalent call
					store:dispatch(LocalTextChannelParticipantRemoved(textChannel))

					if FFlagExpChatUseChannelTabsStore and channelTabsStore then
						local name = textChannel.Name
						channelTabsStore.handleChannelRemoved(name)
					end
				end
			end)
		end
	end)

	if GetFFlagTextChatEnableUniverseChatTabs() then
		local set = {}

		local function handleUniverseChatChannelAllocated(key: string)
			if set[key] then
				return
			end
			set[key] = true

			local chatWindowConfiguration = textChatService:FindFirstChildOfClass("ChatWindowConfiguration")
			local chatInputBarConfiguration = textChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			local flag = not chatWindowConfiguration or chatWindowConfiguration.Enabled ~= false
			local flag3 = not chatInputBarConfiguration or chatInputBarConfiguration.Enabled ~= false

			if not flag or not flag3 then
				return
			end

			local name = ""
			if key == "global" then
				name = "RBXGlobal"
				if FFlagExpChatUseUnifiedTooltipStore then
					GetChatTooltipStore(false).setIsGlobalChatAvailable(true)
				end

				if FFlagExpChatGlobalTabDefault then
					ExpChatGlobalTabDefaultExperimentation.logExposure()
				end
			end

			if FFlagExpChatUseChannelTabsStore and channelTabsStore then
				channelTabsStore.addChannelTab({ type = "UniverseChat", name = name }, nil)
			else
				store:dispatch(UniverseChatChannelAdded(name, getChannelTabIndex(name))) -- inferred equivalent call
			end

			if
				FFlagExpChatGlobalTabDefault
				and isGlobalTabFirst()
				and name == "RBXGlobal"
				and not hasUserSelectedTab(store)
			then
				store:dispatch(UniverseChatChannelSelected(name))
				if FFlagExpChatUseChannelTabsStore and channelTabsStore then
					channelTabsStore.setTargetChannel(name, false)
				end
			end

			if name ~= "" then
				local success, result = pcall(function()
					if FFlagExpChatGlobalTabDefault then
						return state.translator:FormatByKey(getGlobalWelcomeMessageKey())
					end
					return state.translator:FormatByKey("CoreScripts.TextChat.ChatWindow.ChatEnabled.Global2")
				end)
				if success and result and result ~= "" then
					if GetFFlagExpChatSuppressWelcomeMessageTabUnread() then
						messagesStore.addSystemMessage(
							result,
							name,
							"Roblox.Welcome.GlobalChat"
						)
					else
						messagesStore.addSystemMessage(result, name)
					end

					if
						FFlagExpChatUseChannelTabsStore
						and channelTabsStore
						and not GetFFlagExpChatSuppressWelcomeMessageTabUnread()
					then
						channelTabsStore.markChannelUnread(name)
					elseif FFlagExpChatUnreadTabIndicatorV2Window then
						store:dispatch(
							MarkChannelUnreadForSystemMessage(
								result,
								name,
								GetFFlagExpChatSuppressWelcomeMessageTabUnread() and "Roblox.Welcome.GlobalChat" or nil
							)
						)
					end
				end
			end

			tryAddThirdPartySummaryGlobalSystemMessage()
		end

		if textChatService:HasAllocatedUniverseChatContext("global") then
			handleUniverseChatChannelAllocated("global")
		end

		textChatService.UniverseChatChannelAllocated:Connect(handleUniverseChatChannelAllocated)

		textChatService.UniverseChatMessageReceived:Connect(function(data)
			if FFlagExpChatDictationContinuousSafetyReminder then
				DictationSafetyReminder.onIncomingMessage(data)
			end

			if shouldFilterGlobalMessage(
				data,
				GetGlobalMutedUsersStore(false),
				localPlayer and localPlayer.UserId
			) then
				return
			end

			processIncomingMessageWithOptions(data, { -- inferred equivalent call
				channelNameOverride = "RBXGlobal",
				isUniverseChat = true,
			})
		end)
	end

	local function runOnBubbleDisplayed(model, message: string, data)
		local player
		if model:IsA("Model") then
			player = Players:GetPlayerFromCharacter(model)
		end

		local bubbleChatMessageId = HttpService:GenerateGUID(false)
		local bubbleChatMessageProperties
		local translation
		if data then
			bubbleChatMessageId = data.MessageId
			bubbleChatMessageProperties = data.BubbleChatMessageProperties
			if getFFlagExpChatProtectedChatInternalAPIs() then
				translation = data.TranslationInternal
			else
				translation = data.Translation
			end
		end
		local dateTime = DateTime.fromUnixTimestampMillis(workspace:GetServerTimeNow() * 1000)
		local v = {
			message = message,
			translation = translation,
			bubbleChatMessageId = bubbleChatMessageId,
			bubbleChatMessageUserId = player and tostring(player.UserId) or nil,
			partOrModel = model,
			timestamp = dateTime,
			bubbleChatMessageProperties = bubbleChatMessageProperties,
		}
		messagesStore.handleIncomingBubbleChatMessage(v)
	end

	Chat.Chatted:Connect(function(message, recipient)
		if textChatService.ChatVersion ~= Enum.ChatVersion.LegacyChatService or Chat.BubbleChatEnabled then
			runOnBubbleDisplayed(message, recipient)
		end
	end)

	local function fn() -- 1 equivalent call inferred from this helper
		local bubbleChatEnabled = Chat.BubbleChatEnabled

		store:dispatch(LegacyBubbleChatEnabledChanged("Enabled", bubbleChatEnabled))
	end

	Chat:GetPropertyChangedSignal("BubbleChatEnabled"):Connect(fn)
	fn() -- inferred equivalent call

	Chat.BubbleChatSettingsChanged:Connect(function(bubbleChatSettings)
		if state.validateLegacyBubbleChatSettings then
			local v, v3 = state.validateLegacyBubbleChatSettings(bubbleChatSettings)
			assert(
				v,
				"Bad settings object passed to Chat:SetBubbleChatSettings:\n inside consolidated BubbleChat "
					.. (v3 or "")
			)

			if chatConfigurationStore then
				chatConfigurationStore.setBubbleChatSettings(bubbleChatSettings)
			else
				store:dispatch(LegacyBubbleChatSettingsChanged(bubbleChatSettings))
			end
		end
	end)

	if getEngineFeatureFlagEnableDisplayBubble() then
		textChatService.BubbleDisplayed:Connect(function(model, data)
			local v = data
			if v then
				if getFFlagExpChatProtectedChatInternalAPIs() then
					v = data.TextInternal
				else
					v = data.Text
				end
			end
			runOnBubbleDisplayed(model, v, data)
		end)
	end

	local function findCommandInstance(name: string)
		for _, textChatCommand in ipairs(textChatService:GetDescendants()) do
			if textChatCommand.Name == name and textChatCommand:IsA("TextChatCommand") then
				return textChatCommand
			end
		end

		return nil
	end

	local commandInstanceSet = {}
	local function setupTextChatCommands()
		for _, enabledCommand in ipairs(Commands.enabledCommands) do
			if enabledCommand.clientRun then
				local commandInstance = findCommandInstance(enabledCommand.name)
				if commandInstance and not commandInstanceSet[commandInstance] then
					commandInstanceSet[commandInstance] = true

					commandInstance.Triggered:Connect(function(player, ...)
						local clientRun = enabledCommand.clientRun(store, player.UserId, ..., context)
						if clientRun then
							displaySystemMessage(
								clientRun.key,
								clientRun.args,
								clientRun.metadata,
								state.translator,
								state.defaultSystemTextChannel
							)
						end
					end)

					if
						string.find(commandInstance.Name, "RBXTeamCommand")
						or string.find(commandInstance.Name, "RBXWhisperCommand")
					then
						for _, propertyName in { "PrimaryAlias", "SecondaryAlias" } do
							commandInstance:GetPropertyChangedSignal(propertyName):Connect(function()
								store:dispatch(
									CommandAliasChanged(
										commandInstance.Name,
										commandInstance.PrimaryAlias,
										commandInstance.SecondaryAlias
									)
								)
							end)
						end
					end
				end
			end
		end
	end

	setupTextChatCommands()
	Chat:GetPropertyChangedSignal("IsAutoMigrated"):Once(setupTextChatCommands)

	if state.canUserChatAsync and Players.LocalPlayer then
		Promise.try(function()
			return state.canUserChatAsync(Players.LocalPlayer.UserId)
		end)
			:andThen(function(canLocalUserChat)
				messagesStore.setCanLocalUserChat(canLocalUserChat)
			end)
			:catch(function()
				messagesStore.setCanLocalUserChat(false)
			end)
	end
	watchPlayersService(state, store, messagesStore)

	local appStyleProvider = UIBlox.App.Style.AppStyleProvider
	local constants = UIBlox.App.Style.Constants
	local dark = ColorMode.Dark
	local gotham = constants.FontName.Gotham

	local v3 = {
		Dark = {
			themeName = dark,
			fontName = gotham,
		},
	}

	local element = Roact.createElement(appStyleProvider, { style = v3.Dark }, {
		app = Roact.createElement(App, {
			store = store,
			translator = state.translator,
			gameTranslator = state.gameTranslator,
			isChatWindowVisible = true,
			isChatInputBarVisible = true,
			isChannelBarVisible = false,
			isDefaultChatEnabled = true,
			getIconVoiceIndicator = state.getIconVoiceIndicator,
			onClickedVoiceIndicator = state.onClickedVoiceIndicator,
			onClickedCameraIndicator = state.onClickedCameraIndicator,
			selfViewListenerChanged = state.selfViewListenerChanged,
			getPermissions = state.getPermissions,
			displayCameraDeniedToast = state.displayCameraDeniedToast,
			isCamEnabledForUserAndPlace = state.isCamEnabledForUserAndPlace,
			isCameraOnlyUser = state.isCameraOnlyUser,
			isVoiceServiceInitialized = state.isVoiceServiceInitialized,
			isSpatialUIEnabled = state.isSpatialUIEnabled,
			expChatLoadStartTime = if getFFlagExpChatTelemetryEventTrigger() then os.clock() else nil,
		}),
	})

	store:dispatch(ClientAppLoaded({
		team = Players.LocalPlayer and Players.LocalPlayer.Team,
		isChatCoreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat),
		isTouchEnabled = UserInputService.TouchEnabled,
		isGamepadEnabled = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			or FFlagLuaSupportMicroGamepadPreferredInput
				and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad,
	}))

	reportVersionLoaded(Analytics, Version[1])

	result:trace("Roact.mount to {}", tostring(state.parent))
	local roactInstance = Roact.mount(element, state.parent, "ExperienceChat")

	local chatEnabledSystemMessage = ChatEnabledSystemMessage({
		translator = state.translator,
		defaultSystemTextChannel = state.defaultSystemTextChannel,
		displayVirtualSystemMessage = if flag then showVirtualChatEnabledSystemMessage else nil,
	})

	local function displayRegionUnavailableMessage() -- 1 equivalent call inferred from this helper
		displaySystemMessage(
			"CoreScripts.TextChat.ChatWindow.ChatDisabled.RegionUnavailable",
			nil,
			"Roblox.ChatDisabled.Info",
			state.translator,
			state.defaultSystemTextChannel,
			"You can only view system messages here. Chat is not available in your region."
		)
	end

	local v4 = FFlagExpChatMEUpdatedSystemMessage
		and FFlagExpChatPresetChatEnabled
		and FFlagEnableClientSummarySystemMessageOnLua

	local function displayQuickWordsMessageOr(p: string, p2: string, callback) -- 1 equivalent call inferred from this helper
		whenPresetAccessKnown(GetPresetChatStore(false), function(flag)
			if flag then
				displaySystemMessage(
					p,
					nil,
					"Roblox.ChatDisabled.Info",
					state.translator,
					state.defaultSystemTextChannel,
					p2,
					prefixWithPresetIcon
				)
			else
				callback()
			end
		end)
	end

	local function updateChatStatus(chatStatus)
		chatStatusStore.setChatStatus(chatStatus)

		if v4 and chatStatus == "GeoBlocked" then
			displayQuickWordsMessageOr( -- inferred equivalent call
				"CoreScripts.TextChat.Description.UseQuickWordsChatIsntAvailableInYourRegion",
				"Use Quick Words to coordinate gameplay. Chat isn’t available in your region.",
				displayRegionUnavailableMessage
			)
		elseif chatStatus == "GeoBlocked" or chatStatus ~= "Unknown" and isChatRegionLocked() then
			displayRegionUnavailableMessage() -- inferred equivalent call
		elseif chatStatus == "AgeCheckGateExperiment" then
			displaySystemMessage(
				"CoreScripts.TextChat.ChatWindow.ChatDisabled.CheckAgeInAccountInfo",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				"You can only view system messages here. Unlock chat with an age check at Settings > Account info."
			)
		elseif chatStatus == "SettingsDisabled" then
			if ExpChatNewSystemMessagesExperimentation.isExperimentEnabled then
				tryLogExposureNewSystemMessages() -- inferred equivalent call
			end
			displaySystemMessage(
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "CoreScripts.TextChat.Description.TurnOnChatInSettings"
					or "CoreScripts.TextChat.ChatWindow.ChatDisabled.SettingOff",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "Chat with people of similar age groups and trusted friends."
					or "You can only view system messages here. Update your Communication settings to turn on chat."
			)
		elseif chatStatus == "SettingsDisabledVpc" then
			if ExpChatNewSystemMessagesExperimentation.isExperimentEnabled then
				tryLogExposureNewSystemMessages() -- inferred equivalent call
			end
			displaySystemMessage(
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "CoreScripts.TextChat.Description.AskYourParentForPermissionToChat"
					or "CoreScripts.TextChat.ChatWindow.ChatDisabled.AskForPermission",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "Ask your parent for permission to chat in Privacy>Communication settings."
					or "You can only view system messages here. Ask your parent for permission to chat in Communication settings."
			)
		elseif chatStatus == "AgeCheckVpc" then
			if ExpChatNewSystemMessagesExperimentation.isExperimentEnabled then
				tryLogExposureNewSystemMessages() -- inferred equivalent call
			end
			displaySystemMessage(
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "CoreScripts.TextChat.Description.AskYourParentForPermissionToChat"
					or "CoreScripts.TextChat.ChatWindow.ChatDisabled.AskForPermissionToAgeCheck",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "Ask your parent for permission to chat in Privacy>Communication settings."
					or "You can only view system messages here. Ask your parent for permission to age check in Communication settings."
			)
		elseif
			not canPlatformEnableChat() and chatStatus == "AgeVerificationRequired"
			or chatStatus == "IdVerificationRequired"
		then
			if ExpChatNewSystemMessagesExperimentation.isExperimentEnabled then
				tryLogExposureNewSystemMessages() -- inferred equivalent call
			end
			displaySystemMessage(
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "CoreScripts.TextChat.Description.UnlockChatPrivacyCommunications"
					or "CoreScripts.TextChat.ChatWindow.ChatDisabled.CheckAgeInSettings",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "Unlock chat with an age check in Privacy>Communication settings."
					or "You can only view system messages here. To chat, get an age check in your Communication settings."
			)
		elseif chatStatus == "AgeVerificationRequired" then
			if ExpChatNewSystemMessagesExperimentation.isExperimentEnabled then
				tryLogExposureNewSystemMessages() -- inferred equivalent call
			end
			displaySystemMessage(
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "CoreScripts.TextChat.Description.UnlockChatWithAnAgeCheck"
					or "CoreScripts.TextChat.ChatWindow.ChatDisabled.GetAnAgeCheck",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				ExpChatNewSystemMessagesExperimentation.getNewSystemMessagesEnabled()
					and "Unlock chat with an age check."
					or "You can only view system messages here. Get an age check to chat."
			)
		elseif FFlagExpChatRefactorEnabledMessageLogic and chatStatus == "Enabled" then
			coroutine.wrap(function()
				if FStringExpChatChatWithTFAmpFeatureName == "" or FStringExpChatChatWithTFAmpNameSpace == "" then
					result:error("AMP feature name or namespace are not set")
					return
				end

				local featureAccess = AmpApiProvider.getFeatureAccess(
					{ FStringExpChatChatWithTFAmpFeatureName },
					FStringExpChatChatWithTFAmpNameSpace
				)

				if localPlayer.ChatAvailabilityStatus ~= "Enabled" then
					return
				end
				local isGranted

				if
					featureAccess.featureAccessList
					and #featureAccess.featureAccessList > 0
					and featureAccess.featureAccessList[1]
				then
					isGranted = featureAccess.featureAccessList[1].access == AccessResponseEnum.Granted
				end

				if isGranted ~= nil then
					if isGranted then
						if flag then
							showVirtualChatEnabledSystemMessage(
								"CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatWithTF",
								nil,
								"Only your trusted friends can chat with you."
							)
						else
							displaySystemMessage(
								"CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatWithTF",
								nil,
								"Roblox.ChatEnabled.Info",
								state.translator,
								state.defaultSystemTextChannel,
								"Only your trusted friends can chat with you."
							)
						end
					elseif canOnlyChatInRegion() then
						if flag then
							showVirtualChatEnabledSystemMessage(
								"CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatInRegion",
								nil,
								"You can view system messages and chat with users in your region only."
							)
						else
							displaySystemMessage(
								"CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatInRegion",
								nil,
								"Roblox.ChatEnabled.Info",
								state.translator,
								state.defaultSystemTextChannel,
								"You can view system messages and chat with users in your region only."
							)
						end
					else
						chatEnabledSystemMessage()
					end
				else
					result:error("No feature access list found after AMP call")
				end
			end)()
		elseif chatStatus == "EnabledBubble" or chatStatus == "Enabled" and canOnlyChatInRegion() then
			if flag then
				showVirtualChatEnabledSystemMessage(
					"CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatInRegion",
					nil,
					"You can view system messages and chat with users in your region only."
				)
			else
				displaySystemMessage(
					"CoreScripts.TextChat.ChatWindow.ChatEnabled.ChatInRegion",
					nil,
					"Roblox.ChatEnabled.Info",
					state.translator,
					state.defaultSystemTextChannel,
					"You can view system messages and chat with users in your region only."
				)
			end
		elseif chatStatus == "Enabled" then
			chatEnabledSystemMessage()
		elseif chatStatus == "AllUsers" or chatStatus == "NoOne" then
			if getChatTranslationEnabled() then
				displaySystemMessage(
					"CoreScripts.TextChat.ChatTranslation.ChatWindow.SystemMessageNew",
					nil,
					"Roblox.ChatTranslation.ChatWindow.SystemMessage",
					state.translator,
					state.defaultSystemTextChannel,
					"Roblox automatically translates supported languages in chat"
				)
			end
		elseif chatStatus == "Ineligible" or chatStatus ~= "Unknown" then
			displaySystemMessage(
				"CoreScripts.TextChat.ChatWindow.ChatDisabled.OnlyViewSystemMessages",
				nil,
				"Roblox.ChatDisabled.Info",
				state.translator,
				state.defaultSystemTextChannel,
				"You can only view system messages here."
			)
		end
	end

	local count = 0
	local randomValue = math.random(min, max)

	local function handleUserMessageIntentSent(p)
		result:debug("Handling a message from UserMessageIntentSent")

		messagesStore.handleHiddenMessageReceived(p)

		if not isUserChatEnabled(localPlayer.ChatAvailabilityStatus) then
			count += 1
			if count == randomValue then
				randomValue += math.random(min, max)
				displaySystemMessage(
					"CoreScripts.TextChat.ChatWindow.ChatDisabled.DontMissMessages",
					nil,
					"Roblox.ChatDisabled.Info",
					state.translator,
					state.defaultSystemTextChannel,
					"Don’t miss messages. Unlock chat with an age check."
				)
			end
		end

		GetTransparencyStore(false).resetTextTransparency()
	end

	local function shouldConnectToUserMessageIntentSent() -- 2 equivalent calls inferred from this helper
		local v = FFlagExpChatEnableFOMOUpsell and shouldShowFOMOUpsell()
		local v5 = FFlagExpChatEnableCrossAgeChatActivity and shouldShowCrossAgeChatActivity()

		return v or v5
	end

	if localPlayer then
		if FFlagEnableModerateChatRemoteEvent then
			local experienceChatVisualConfig = getExperienceChatVisualConfig()
			local chatModerationStore = GetChatModerationStore(false)
			local lastIsSettingEnabled = false

			state.moderateChatStoreDisposeEffect = Signals.createEffect(function(p)
				local isSettingEnabled = chatModerationStore.getIsSettingEnabled(p)
				if isSettingEnabled ~= lastIsSettingEnabled then
					if isSettingEnabled then
						displaySystemMessage(
							"CoreScripts.TextChat.MessageStatus.Warning.ModerateChatOn",
							nil,
							"Roblox.MessageStatus.Warning.ModerateChatOn",
							state.translator,
							state.defaultSystemTextChannel
						)
						NotificationModalsManager.SetUIBloxToast({
							iconImage = UIBlox.App.ImageSet.Images[experienceChatVisualConfig.icon.off],
							toastSubtitle = state.translator:FormatByKey(
								"CoreScripts.TextChat.Toast.ModerateChatOn.Subtitle"
							),
							toastTitle = state.translator:FormatByKey(
								"CoreScripts.TextChat.Toast.ModerateChatOn.Title"
							),
						})
					else
						displaySystemMessage(
							"CoreScripts.TextChat.MessageStatus.Warning.ModerateChatOff",
							nil,
							"Roblox.MessageStatus.Warning.ModerateChatOff",
							state.translator,
							state.defaultSystemTextChannel
						)
						NotificationModalsManager.SetUIBloxToast({
							iconImage = UIBlox.App.ImageSet.Images[experienceChatVisualConfig.icon.off],
							toastSubtitle = state.translator:FormatByKey(
								"CoreScripts.TextChat.Toast.ModerateChatOff.Subtitle.FriendsRename"
							),
							toastTitle = state.translator:FormatByKey(
								"CoreScripts.TextChat.Toast.ModerateChatOff.Title"
							),
						})
					end
					lastIsSettingEnabled = isSettingEnabled
				end
			end)
		end

		local chatAvailabilityStatus = localPlayer.ChatAvailabilityStatus
		result:debug("Local player's initial ChatAvailabilityStatus is {}", chatAvailabilityStatus)
		updateChatStatus(chatAvailabilityStatus)

		local userMessageIntentSentConnection
		if shouldConnectToUserMessageIntentSent() then -- inferred equivalent call
			result:debug("Connecting to UserMessageIntentSent")
			userMessageIntentSentConnection = textChatService.UserMessageIntentSent:Connect(handleUserMessageIntentSent)
		end

		localPlayer:GetPropertyChangedSignal("ChatAvailabilityStatus"):Connect(function()
			chatAvailabilityStatus = localPlayer.ChatAvailabilityStatus
			result:debug("Local player's ChatAvailabilityStatus has changed to {}", chatAvailabilityStatus)

			updateChatStatus(chatAvailabilityStatus)

			if
				(FFlagExpChatPresetChatEnabled or FFlagExpChatPresetChatLoadTestEnabled)
				and isUserChatEnabled(chatAvailabilityStatus)
			then
				initializePresetChat(
					GetPresetChatStore(false),
					not FFlagExpChatPresetChatEnabled and FFlagExpChatPresetChatLoadTestEnabled
				)
			end

			if shouldConnectToUserMessageIntentSent() and not userMessageIntentSentConnection then -- inferred equivalent call
				result:debug("Connecting to UserMessageIntentSent")
				userMessageIntentSentConnection = textChatService.UserMessageIntentSent:Connect(handleUserMessageIntentSent)
			end

			if
				FFlagExpChatEnableFOMOUpsell
				and isUserChatEnabled(chatAvailabilityStatus)
				and userMessageIntentSentConnection
				and (not FFlagExpChatEnableCrossAgeChatActivity or not shouldShowCrossAgeChatActivity())
			then
				result:debug("Disconnecting from UserMessageIntentSent")

				userMessageIntentSentConnection:Disconnect()

				if FFlagExpChatClearHiddenMessagesPostAgeCheck then
					messagesStore.handleHiddenMessagesCleared()
					GetTransparencyStore(false).resetTextTransparency()
				end
			end

			messagesStore.setCanLocalUserChat(isUserChatEnabled(chatAvailabilityStatus))
		end)
	elseif isChatRegionLocked() then
		displaySystemMessage(
			"CoreScripts.TextChat.ChatWindow.ChatDisabled.RegionUnavailable",
			nil,
			"Roblox.ChatDisabled.Info",
			state.translator,
			state.defaultSystemTextChannel,
			"You can only view system messages here. Chat is currently unavailable in your region."
		)
	end

	if FFlagExpChatPresetChatEnabled or FFlagExpChatPresetChatLoadTestEnabled then
		initializePresetChat(
			GetPresetChatStore(false),
			not FFlagExpChatPresetChatEnabled and FFlagExpChatPresetChatLoadTestEnabled
		)
	end

	return { roactInstance = roactInstance }
end