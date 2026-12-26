local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local UserProfiles = require(parent.UserProfiles)
local VerifiedBadgeDisplayStore = UserProfiles.Stores.VerifiedBadgeDisplayStore
local SharedFlags = require(parent.SharedFlags)
local ExpChatShared = require(parent.ExpChatShared)
local MessageEffect = require(ExpChat.MessageEffects.MessageEffect)
local getMessageEffects = require(ExpChat.MessageEffects.getMessageEffects)
local FFlagEnableVerifiedBadgeStore = SharedFlags.FFlagEnableVerifiedBadgeStore
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local FFlagExpChatReportHistoricalRenders = SharedFlags.FFlagExpChatReportHistoricalRenders

local EngineFeatureTextChatReportEmojiTelemetryEnabled = require(ExpChat.Flags.EngineFeatureTextChatReportEmojiTelemetryEnabled)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore
local UserProfileStore = UserProfiles.Stores.UserProfileStore
local getChatWindowMessageEffects = require(ExpChat.MessageEffects.getChatWindowMessageEffects)

local TranslatedTextMessageV2 = require(ExpChat.ChatWindow.UI.TranslatedTextMessageV2)
local shouldSendHighFrequencyTelemetry = require(ExpChat.shouldSendHighFrequencyTelemetry)
local isChatWindowEnlargeEnabled = require(ExpChat.isChatWindowEnlargeEnabled)

local Helpers = ExpChat.ChatWindow.Helpers
local getMessageSettings = require(Helpers.getMessageSettings)
local Localization = require(ExpChat.Localization)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local getMessageText = require(Helpers.getMessageText)

local Flags = ExpChat.Flags
local getFFlagExpChatUseUpdatedMessageRendered = require(Flags.getFFlagExpChatUseUpdatedMessageRendered)
local shouldReportMessageRender = require(ExpChat.shouldReportMessageRender)

local fIntExpChatMessageRenderUserThrottlePermyriad = require(Flags.getFIntExpChatMessageRenderUserThrottlePermyriad)()
local getFFlagExpChatExcludeFOMORenders = require(Flags.getFFlagExpChatExcludeFOMORenders)
local FFlagExpChatEnableFOMOUpsell = require(Flags.FFlagExpChatEnableFOMOUpsell)
local FFlagExpChatEnableCrossAgeChatActivity = require(Flags.FFlagExpChatEnableCrossAgeChatActivity)
local FFlagExpChatDynamicV2Pool = require(Flags.FFlagExpChatDynamicV2Pool)
local FFlagExpChatKeepV2PoolMounted = require(Flags.FFlagExpChatKeepV2PoolMounted)
local FFlagExpChatFixRateLimitedMessageRemoval = require(ExpChat.Flags.FFlagExpChatFixRateLimitedMessageRemoval)

local FFlagExpChatEvictFloodcheckedFromWindowOrder = require(ExpChat.Flags.FFlagExpChatEvictFloodcheckedFromWindowOrder)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagExpChatTopBannerForPresetChatAccess = require(Flags.FFlagExpChatTopBannerForPresetChatAccess)
local FFlagExpChatAddWindowSettingDependency = require(Flags.FFlagExpChatAddWindowSettingDependency)
local FFlagEnableInExpChatRewrite = require(Flags.FFlagEnableInExpChatRewrite)

local FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2 = require(Flags.FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2)
local FIntExpChatVisibleARButtonPadding = require(Flags.FIntExpChatVisibleARButtonPadding)
local FIntExpChatDefaultARButtonPadding = require(Flags.FIntExpChatDefaultARButtonPadding)

local EngineFeatureExpChatGlobalChatEngineTelemetryEnabled = require(Flags.EngineFeatureExpChatGlobalChatEngineTelemetryEnabled)

local TextChatMessageChatActionType = require(ExpChat.TextChatMessageChatActionType)
local RewriteDropdown = require(ExpChat.ChatWindow.UI.TranslatedTextMessageV2.RewriteDropdown)
local GetRewriteDropdownStore = require(ExpChat.Stores.GetRewriteDropdownStore)
local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local isChatRegionLocked = require(ExpChat.isChatRegionLocked)
local showChatEnabledUI = require(ExpChat.showChatEnabledUI)
local getIsARButtonVisible = require(ExpChat.getIsARButtonVisible)

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local defineFastInt = game:DefineFastInt("ExpChatSlotBatchSize", 10)

local function createSlot(chatWindowSettings)
	local binding, setBodyText = React.createBinding("")
	local binding2, setPrefixText = React.createBinding("")
	local binding3, setShowTranslation = React.createBinding(false)
	local binding4, setLayoutOrder = React.createBinding(0)
	local binding5, setVisible = React.createBinding(false)
	local binding6, setBodyTextProperties = React.createBinding(chatWindowSettings)
	local binding7, setPrefixTextProperties = React.createBinding(chatWindowSettings)
	local binding8, setIsUserVerified = React.createBinding(false)
	local binding9, setIsTrustedConnection = React.createBinding(false)
	local binding10, setWasRewritten = React.createBinding(false)
	local binding11, setIsRewriteWindowOpen = React.createBinding(false)
	local ref = React.createRef()
	local binding12, setChatActionType = React.createBinding(TextChatMessageChatActionType.Unknown)
	local binding13, v
	if FFlagExpChatPresetChatEnabled then
		binding13, v = React.createBinding(false)
	end
	local binding14, v2
	if isChatWindowEnlargeEnabled() then
		binding14, v2 = React.createBinding(nil)
	end
	ref.current = {}

	return {
		bodyText = binding,
		setBodyText = setBodyText,
		prefixText = binding2,
		setPrefixText = setPrefixText,
		shouldShowTranslation = binding3,
		setShowTranslation = setShowTranslation,
		layoutOrder = binding4,
		setLayoutOrder = setLayoutOrder,
		visible = binding5,
		setVisible = setVisible,
		bodyTextProperties = binding6,
		setBodyTextProperties = setBodyTextProperties,
		prefixTextProperties = binding7,
		setPrefixTextProperties = setPrefixTextProperties,
		message = ref,
		isUserVerified = binding8,
		setIsUserVerified = setIsUserVerified,
		isTrustedConnection = binding9,
		setIsTrustedConnection = setIsTrustedConnection,
		wasRewritten = binding10,
		setWasRewritten = setWasRewritten,
		isRewriteWindowOpen = binding11,
		setIsRewriteWindowOpen = setIsRewriteWindowOpen,
		chatActionType = binding12,
		setChatActionType = setChatActionType,
		isPresetMessage = if FFlagExpChatPresetChatEnabled then binding13 else nil,
		setIsPresetMessage = if FFlagExpChatPresetChatEnabled then v else nil,
		effects = if isChatWindowEnlargeEnabled() then binding14 else nil,
		setEffects = if isChatWindowEnlargeEnabled() then v2 else nil,
	}
end

local function resolvePrefixText(prefixText: string, current, p)
	if GetFFlagTextChatEnableUniverseChatTabs() and current.isUniverseChat then
		return prefixText
	end

	local userId = current.userId
	if not userId or tostring(userId) == "0" then
		return prefixText
	end

	local text = tostring(userId)
	local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds({ text })
	local result = namesByUserIds(p)
	local v = result.data and result.data[1]
	if not v or not v.names then
		return prefixText
	end

	local displayName = v.names.getDisplayName(p)
	local result2 = v.names.getInExperienceCombinedName(p)

	if string.len(displayName) > 0 and string.len(result2) > 0 and displayName ~= result2 then
		prefixText = string.gsub(prefixText, displayName, result2)
	end

	return prefixText
end

local function useV2MessagePool(data)
	local hereLabel = if FFlagExpChatGlobalTabDefault
		then Localization.useLocalization({ hereLabel = "CoreScripts.TextChat.ChannelTabs.Here" }).hereLabel
		else nil

	local messagesStore = data.messagesStore
	local enabled = data.enabled
	local chatWindowSettings = data.chatWindowSettings

	local v = if FFlagExpChatKeepV2PoolMounted then enabled and data.visible ~= false else enabled

	local store = if EngineFeatureExpChatGlobalChatEngineTelemetryEnabled and not FFlagExpChatUseChannelTabsStore
		then useStore()
		else nil

	local chatStatusStore = GetChatStatusStore(false)
	local signalBinding = SignalsReact.useSignalBinding(chatStatusStore.getChatStatus)
	local arButtonPadding

	if FFlagExpChatPresetChatEnabled and FFlagExpChatTopBannerForPresetChatAccess then
		local presetChatStore = GetPresetChatStore(false)
		local signalBinding2 = SignalsReact.useSignalBinding(presetChatStore.getIsEnabled)
		local signalBinding3 = SignalsReact.useSignalBinding(presetChatStore.getAccessLevel)

		arButtonPadding = React.joinBindings({
			signalBinding,
			signalBinding2,
			signalBinding3,
		}):map(function(list): UDim
			local item = list[1]
			local item2 = list[2]
			local item3 = list[3]
			local isARButtonVisible = getIsARButtonVisible(item, item2, item3)
			return UDim.new(
				0,
				if isARButtonVisible then FIntExpChatVisibleARButtonPadding else FIntExpChatDefaultARButtonPadding
			)
		end)
	else
		arButtonPadding = signalBinding:map(function(value): UDim
			local v = not isChatRegionLocked() and showChatEnabledUI(value)
			return UDim.new(
				0,
				if v then FIntExpChatVisibleARButtonPadding else FIntExpChatDefaultARButtonPadding
			)
		end)
	end

	local v2 = 50
	if FFlagExpChatDynamicV2Pool and enabled then
		local v3
		if data.isChannelBarVisible and data.targetTextChannel then
			v3 = messagesStore.getWindowMessagesInOrderByTabId(false)[data.targetTextChannel.Name] or {}
		else
			v3 = messagesStore.getWindowMessagesInOrder(false) or {}
		end

		v2 = math.min(math.ceil(#v3 / defineFastInt) * defineFastInt, 50)
	end

	local state, setState = React.useState(v2)
	local current = if FFlagExpChatDynamicV2Pool then state else 50
	local ref = React.useRef(nil)
	if enabled and not ref.current then
		local current2 = {}
		for i = 1, current do
			current2[i] = createSlot(chatWindowSettings)
		end
		ref.current = current2
	end

	if FFlagExpChatDynamicV2Pool and enabled and ref.current then
		for i = #ref.current + 1, current do
			ref.current[i] = createSlot(chatWindowSettings)
		end
	end

	local ref2 = React.useRef({})
	local ref3 = React.useRef(0)

	local ref4 = React.useRef(current)
	ref4.current = current

	local function createSlotEffects(
		data,
		componentId: string,
		messagesStore,
		chatWindowSettings,
		showTranslationButton: boolean
	)
		local messageComponent = messagesStore.registerMessageComponent(componentId)
		local layoutOrderSignal = messagesStore.getLayoutOrderSignal(componentId)

		local effect = Signals.createEffect(function(p)
			local result = messageComponent(p)
			local openMessageId
			local rewriteDropdownStore
			if FFlagEnableInExpChatRewrite then
				rewriteDropdownStore = GetRewriteDropdownStore(false)
				openMessageId = rewriteDropdownStore.getOpenMessageId(p)
			end
			if result then
				local message = messagesStore.getMessage(result)
				local current = message(p)
				if current then
					local messageSettings = getMessageSettings(
						current,
						chatWindowSettings,
						if FFlagExpChatGlobalTabDefault then hereLabel else nil
					)

					local showTranslation = showTranslationButton
						and messageSettings.translation ~= nil
						and messageSettings.translation ~= ""
					local useTranslation = messageSettings.useTranslation
					local messageText = getMessageText(
						useTranslation,
						messageSettings.translation,
						messageSettings.text
					)
					local bodyTextProperties = messageSettings.bodyTextProperties
					local prefixTextProperties = messageSettings.prefixTextProperties

					data.setBodyText(messageText)
					data.setPrefixText(resolvePrefixText(messageSettings.prefixText or "", current, p))
					data.setShowTranslation(showTranslation)
					data.setVisible(
						not FFlagExpChatFixRateLimitedMessageRemoval or current.isVisibleInChatWindow
					)
					data.setBodyTextProperties(bodyTextProperties)
					data.setPrefixTextProperties(prefixTextProperties)
					data.message.current = current
					if FFlagExpChatPresetChatEnabled then
						data.setIsPresetMessage((current.presetId or "") ~= "")
					end
					if isChatWindowEnlargeEnabled() then
						data.setEffects(getMessageEffects(messageText))
					end

					if FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2 then
						data.setChatActionType(current.chatActionType or TextChatMessageChatActionType.Unknown)
					end

					if FFlagEnableInExpChatRewrite then
						data.setWasRewritten(messageSettings.wasRewritten or false)
						if openMessageId == result then
							rewriteDropdownStore.setComponentId(componentId)
							data.setIsRewriteWindowOpen(true)
						else
							data.setIsRewriteWindowOpen(false)
						end
					end

					if FFlagEnableVerifiedBadgeStore then
						local userId = tonumber(current.userId)
						if userId then
							local verifiedBadgeDisplayStore = VerifiedBadgeDisplayStore.get()
							data.setIsUserVerified(verifiedBadgeDisplayStore.isBadgeVisible(userId))
						else
							data.setIsUserVerified(false)
						end
					else
						data.setIsUserVerified(false)
					end
				elseif FFlagExpChatEvictFloodcheckedFromWindowOrder then
					data.setVisible(false)
				end
			else
				data.setVisible(false)
				data.setIsUserVerified(false)
				if FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2 then
					data.setChatActionType(TextChatMessageChatActionType.Unknown)
				end
			end
		end)

		local effect2 = if layoutOrderSignal
			then Signals.createEffect(function(p)
				local layoutOrder = layoutOrderSignal(p)
				data.setLayoutOrder(layoutOrder)
			end)
			else nil

		local effect3 = if getFFlagExpChatUseUpdatedMessageRendered()
			then Signals.createEffect(function(p)
				local result = messageComponent(p)
				if result then
					local message = messagesStore.getMessage(result)
					local result2 = message(false)
					if
						result2
						and result2.textChatMessageInstance
						and shouldSendHighFrequencyTelemetry(fIntExpChatMessageRenderUserThrottlePermyriad)
						and (not getFFlagExpChatExcludeFOMORenders() or not result2.isHiddenMessage)
						and (if FFlagExpChatReportHistoricalRenders then shouldReportMessageRender(result2) else not result2.isHistorical)
					then
						if EngineFeatureExpChatGlobalChatEngineTelemetryEnabled then
							local tabIndex = -1
							if FFlagExpChatUseChannelTabsStore then
								local channelTabsStore = GetChannelTabsStore(false)
								local channelTabsState = channelTabsStore.getChannelTabsState(false)
								local selectedTabName = channelTabsStore.getSelectedTabName(false)
								if selectedTabName and channelTabsState.allChannelTabs[selectedTabName] then
									tabIndex = channelTabsState.allChannelTabs[selectedTabName].tabIndex
								end
							else
								local channelTabs = store:getState().ChannelTabs
								local selectedTabName = channelTabs and channelTabs.selectedTabName
								if selectedTabName and channelTabs.allChannelTabs[selectedTabName] then
									tabIndex = channelTabs.allChannelTabs[selectedTabName].TabIndex
								end
							end

							if EngineFeatureTextChatReportEmojiTelemetryEnabled then
								local chatWindowMessageEffects = {}
								if isChatWindowEnlargeEnabled() then
									local messageSettings = getMessageSettings(
										result2,
										chatWindowSettings,
										if FFlagExpChatGlobalTabDefault then hereLabel else nil
									)
									local messageText = getMessageText(
										messageSettings.useTranslation,
										messageSettings.translation,
										messageSettings.text
									)
									chatWindowMessageEffects = getChatWindowMessageEffects(getMessageEffects(messageText))
								end
								TextChatService:SendExpChatMessageClientRendered(
									result2.textChatMessageInstance,
									"chat_window",
									tabIndex,
									"",
									chatWindowMessageEffects
								)
							else
								TextChatService:SendExpChatMessageClientRendered(
									result2.textChatMessageInstance,
									"chat_window",
									tabIndex
								)
							end
						else
							TextChatService:SendExpChatMessageClientRendered(
								result2.textChatMessageInstance,
								"chat_window"
							)
						end
					end
				end
			end)
			else nil

		local effect4 = Signals.createEffect(function(p)
			local result = messageComponent(p)
			if result then
				local message = messagesStore.getMessage(result)
				local result2 = message(false)
				if result2 then
					local userId = result2.userId

					local isHiddenMessage
					if FFlagExpChatEnableFOMOUpsell or FFlagExpChatEnableCrossAgeChatActivity then
						isHiddenMessage = result2.isHiddenMessage
					end

					local userId2 = Players.LocalPlayer
						and Players.LocalPlayer.UserId
						and tostring(Players.LocalPlayer.UserId)
					local v = userId2 and userId2 == userId
					local v3 = userId and userId ~= "" and not v and not isHiddenMessage

					local isTrustedConnection
					if v3 then
						isTrustedConnection = trustedConnectionsStore.getIsTrustedConnection(userId).data(p)
					else
						isTrustedConnection = false
					end

					data.setIsTrustedConnection(isTrustedConnection)
				end
			end
		end)

		return {
			cleanupMsg = effect,
			cleanupLayout = effect2,
			cleanupTelemetry = effect3,
			cleanupTc = effect4,
			componentId = componentId,
		}
	end

	local list = {}
	if FFlagExpChatAddWindowSettingDependency then
		table.insert(list, chatWindowSettings)
	end
	if FFlagExpChatKeepV2PoolMounted then
		table.insert(list, v)
	end

	React.useEffect(function()
		if not v then
			return
		end

		for i = 1, current do
			local slotEffects = createSlotEffects(
				ref.current[i],
				"msg-component-" .. i,
				messagesStore,
				chatWindowSettings,
				data.showTranslationButton
			)
			table.insert(ref2.current, slotEffects)
		end
		ref3.current = current

		local name

		if GetFFlagTextChatEnableUniverseChatTabs() then
			name = data.selectedChannelName
			if messagesStore.getChannelTabsConfigurationEnabled(false) and data.targetTextChannel then
				name = data.targetTextChannel.Name
			end
		elseif data.isChannelBarVisible and data.targetTextChannel then
			name = data.targetTextChannel.Name
		else
			name = nil
		end
		messagesStore.setActiveChannelFilter(name)
		messagesStore.repopulateMessageComponents()

		return function()
			for _, v in ipairs(ref2.current) do
				if v.cleanupMsg then
					pcall(v.cleanupMsg)
				end
				if v.cleanupLayout then
					pcall(v.cleanupLayout)
				end
				if v.cleanupTelemetry then
					pcall(v.cleanupTelemetry)
				end
				if v.cleanupTc then
					pcall(v.cleanupTc)
				end
				messagesStore.unregisterMessageComponent(v.componentId)
			end
			ref2.current = {}
			ref3.current = 0
			if FFlagEnableInExpChatRewrite then
				GetRewriteDropdownStore(false).setComponentId(nil)
			end
		end
	end, list)

	if FFlagExpChatDynamicV2Pool and enabled then
		React.useEffect(
			function()
				if FFlagExpChatKeepV2PoolMounted and not v then
					return
				end

				local refCurrent = ref3.current
				if refCurrent >= current then
					return
				end

				for i = refCurrent + 1, current do
					local slotEffects = createSlotEffects(
						ref.current[i],
						"msg-component-" .. i,
						messagesStore,
						chatWindowSettings,
						data.showTranslationButton
					)
					table.insert(ref2.current, slotEffects)
				end
				ref3.current = current
				messagesStore.repopulateMessageComponents()
			end,
			if FFlagExpChatKeepV2PoolMounted then { current, v } else { current }
		)

		React.useEffect(function()
			if FFlagExpChatKeepV2PoolMounted and not v then
				return
			end

			local effect = Signals.createEffect(function(p)
				local activeChannelFilter = messagesStore.getActiveChannelFilter(p)

				local v
				if activeChannelFilter then
					v = messagesStore.getWindowMessagesInOrderByTabId(p)[activeChannelFilter] or {}
				else
					v = messagesStore.getWindowMessagesInOrder(p) or {}
				end

				local clamped = math.min(math.ceil((#v + 2) / defineFastInt) * defineFastInt, 50)

				if clamped > ref4.current then
					setState(clamped)
				end
			end)

			return function()
				if effect then
					pcall(effect)
				end
			end
		end, if FFlagExpChatKeepV2PoolMounted then { v } else {})
	end

	local ref5 = React.useRef(false)
	React.useEffect(
		function()
			if not v then
				ref5.current = false
				return
			end
			if not ref5.current then
				ref5.current = true
				return
			end

			local name

			if GetFFlagTextChatEnableUniverseChatTabs() then
				name = data.selectedChannelName
				if messagesStore.getChannelTabsConfigurationEnabled(false) and data.targetTextChannel then
					name = data.targetTextChannel.Name
				end
			elseif data.isChannelBarVisible and data.targetTextChannel then
				name = data.targetTextChannel.Name
			else
				name = nil
			end
			messagesStore.setActiveChannelFilter(name)
			messagesStore.repopulateMessageComponents()
		end,
		{
			v,
			data.targetTextChannel,
			data.isChannelBarVisible,
			if GetFFlagTextChatEnableUniverseChatTabs() then data.selectedChannelName else nil,
		}
	)

	local children = React.useMemo(
		function()
			if not enabled then
				return nil
			end

			local children = ({})

			for i = 1, current do
				local entry = ref.current[i]
				children["msg-component-" .. i] = React.createElement(TranslatedTextMessageV2, {
					originalBodyText = entry.bodyText,
					originalPrefixText = entry.prefixText,
					shouldShowTranslationToggle = entry.shouldShowTranslation,
					bodyTextProperties = entry.bodyTextProperties,
					prefixTextProperties = entry.prefixTextProperties,
					layoutOrder = entry.layoutOrder,
					visible = entry.visible,
					textTransparency = data.textTransparency,
					isUserVerified = entry.isUserVerified,
					userId = entry.userId,
					useTranslation = entry.useTranslation,
					messageId = entry.messageId,
					isSpatialUIEnabled = data.isSpatialUIEnabled,
					chatWindowSettings = chatWindowSettings,
					onTextMessageLabelButtonActivated = data.onTextMessageLabelButtonActivated,
					message = entry.message,
					isTrustedConnection = entry.isTrustedConnection,
					wasRewritten = if FFlagEnableInExpChatRewrite then entry.wasRewritten else nil,
					isRewriteWindowOpen = if FFlagEnableInExpChatRewrite then entry.isRewriteWindowOpen else nil,
					chatActionType =
						if FFlagEnableInExpChatSummaryOnLuaForTranslatedMessageV2 then entry.chatActionType else nil,

					chatWindowTransparencyBindable = data.chatWindowTransparencyBindable,
					arButtonPadding = arButtonPadding,
					isPresetMessage = if FFlagExpChatPresetChatEnabled then entry.isPresetMessage else nil,
					effects = if isChatWindowEnlargeEnabled() then entry.effects else nil,
				})
			end

			if FFlagEnableInExpChatRewrite then
				children["$rewrite-dropdown"] = React.createElement(RewriteDropdown, {
					textTransparency = data.textTransparency,
					arButtonPadding = arButtonPadding,
				})
			end

			children["$layout"] = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
			})

			return children
		end,
		if FFlagExpChatKeepV2PoolMounted then {
			enabled,
			current,
		} else {
			enabled,
			data.textTransparency,
			data.isSpatialUIEnabled,
			chatWindowSettings,
			data.onTextMessageLabelButtonActivated,
			current,
		}
	)

	return { children = children }
end

return useV2MessagePool