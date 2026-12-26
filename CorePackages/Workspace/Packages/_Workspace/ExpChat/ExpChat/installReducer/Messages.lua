local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local shouldRenderTextChannelInDefaultWindow = ExpChatShared.shouldRenderTextChannelInDefaultWindow
local getTextChannelDisplayMode = ExpChatShared.getTextChannelDisplayMode
local Rodux = require(parent.Rodux)
local llama = require(parent.llama)
local List = llama.List
local Dictionary = llama.Dictionary
local Set = llama.Set
local None = llama.None

local isWhiteSpaceOnly = require(ExpChat.isWhiteSpaceOnly)
local sanitizeForRichText = require(ExpChat.sanitizeForRichText)
local generateRichSystemMessageTextFormat = require(ExpChat.generateRichSystemMessageTextFormat)
local Config = require(ExpChat.Config)
local TextChatMessageChatActionType = require(ExpChat.TextChatMessageChatActionType)

local Actions = ExpChat.Actions
local IncomingMessageReceived = require(Actions.IncomingMessageReceived)
local UniverseChatSystemMessageAdded = require(Actions.UniverseChatSystemMessageAdded)
local IncomingBubbleChatMessageReceived = require(Actions.IncomingBubbleChatMessageReceived)
local OutgoingMessageSent = require(Actions.OutgoingMessageSent)
local UserMuted = ExpChatShared.Actions.UserMuted
local UserUnmuted = ExpChatShared.Actions.UserUnmuted
local PlayerRemoved = ExpChatShared.Actions.PlayerRemoved
local ChatPrivacySettingsReceived = require(Actions.ChatPrivacySettingsReceived)
local ChatPrivacySettingsFetchFailed = require(Actions.ChatPrivacySettingsFetchFailed)
local ConfigurationObjectsLoaded = require(Actions.ConfigurationObjectsLoaded)
local BubbleChatSettingsChanged = require(Actions.BubbleChatSettingsChanged)
local ChatWindowMessagesCleared = ExpChatShared.Actions.ChatWindowMessagesCleared
local ChatTranslationGlobalToggled = require(Actions.ChatTranslationGlobalToggled)
local ChatTranslationMessageToggled = require(ExpChat.Actions.ChatTranslationMessageToggled)
local LegacyBubbleCreated = require(ExpChat.Actions.LegacyBubbleCreated)
local LegacyBubbleTextUpdated = require(ExpChat.Actions.LegacyBubbleTextUpdated)
local HiddenMessageReceived = require(ExpChat.Actions.HiddenMessageReceived)
local HiddenMessagesCleared = require(ExpChat.Actions.HiddenMessagesCleared)
local getFFlagExpChatTelemetryEventTrigger = require(ExpChat.Flags.getFFlagExpChatTelemetryEventTrigger)
local FFlagExpChatEnableFOMOUpsell = require(ExpChat.Flags.FFlagExpChatEnableFOMOUpsell)

local FFlagExpChatClearHiddenMessagesPostAgeCheck = require(ExpChat.Flags.FFlagExpChatClearHiddenMessagesPostAgeCheck)
local FIntExpChatRandomCharChangeLowerBound = require(ExpChat.Flags.FIntExpChatRandomCharChangeLowerBound)
local FIntExpChatRandomCharChangeUpperBound = require(ExpChat.Flags.FIntExpChatRandomCharChangeUpperBound)
local FFlagEnableInExpChatRewrite = require(ExpChat.Flags.FFlagEnableInExpChatRewrite)
local FFlagEnableInExpChatSummaryOnLua = require(ExpChat.Flags.FFlagEnableInExpChatSummaryOnLua)
local FFlagExpChatFixLocalUserVerifiedBadge = require(ExpChat.Flags.FFlagExpChatFixLocalUserVerifiedBadge)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled

local SharedFlags = require(parent.SharedFlags)
local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagExpChatDictation = SharedFlags.FFlagExpChatDictation
local FFlagChatTranslationReadsUserGameSettings = SharedFlags.FFlagChatTranslationReadsUserGameSettings
local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local computeNameColor = require(parent.ChatUIPrimitives).Utils.computeNameColor
local getFFlagExpChatExcludeFOMORenders = require(ExpChat.Flags.getFFlagExpChatExcludeFOMORenders)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatDisableUniverseBubbleChat = ExpChatShared.Flags.FFlagExpChatDisableUniverseBubbleChat
local isGlobalBubbleChatEnabled = require(ExpChat.isGlobalBubbleChatEnabled)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local GetFFlagExpChatSyntheticSystemMessageRichText = ExpChatShared.Flags.GetFFlagExpChatSyntheticSystemMessageRichText
local getTextAndTranslation = require(ExpChat.getTextAndTranslation)

local ChannelTabsConfigurationEnabled = require(Actions.ChannelTabsConfigurationEnabled)

local TextChatService = game:GetService("TextChatService")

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
	canLocalUserChat = false,
	isBubbleChatEnabled = false,
	_mutedUserIds = {},
	channelTabsConfigurationEnabled = false,
	messageLimit = 50,
	windowMessagesInOrder = {},
	windowMessagesInOrderByTabId = {},
	byMessageId = {},
	bubbleMessagesInOrderBySenderId = {},
	mockUserIdToPartOrModel = {},
	partOrModelToMockUserId = {},
	messagesBySenderId = {},
}

local function resolveChannelNameForMapOrder(data, data2, p: string?)
	if GetFFlagTextChatEnableUniverseChatTabs() then
		if p then
			return p
		elseif data2.textChannel then
			if data2.textChannel.Name == "RBXSystem" or not data.channelTabsConfigurationEnabled then
				return "RBXGeneral"
			end
			return data2.textChannel.Name
		end

		return None
	end

	if data2.textChannel then
		return data2.textChannel.Name == "RBXSystem" and "RBXGeneral" or data2.textChannel.Name
	end
	return None
end

local function mapByMessageIdInOrderHelper(data, data2, p: string?)
	if
		isWhiteSpaceOnly(data2.text)
		and data2.status ~= Enum.TextChatMessageStatus.Floodchecked
		and data2.status ~= Enum.TextChatMessageStatus.MessageTooLong
	then
		return data
	end

	local partOrModel = data2.partOrModel
	local userId = data2.userId
	local messageId = data2.messageId

	local channelNameForMapOrder = resolveChannelNameForMapOrder(data, data2, p)

	local windowMessagesInOrder = data.windowMessagesInOrder
	local v = data.windowMessagesInOrderByTabId[channelNameForMapOrder] or {}
	local byMessageId = data.byMessageId
	local bubbleMessagesInOrderBySenderId = data.bubbleMessagesInOrderBySenderId
	local mockUserIdToPartOrModel = data.mockUserIdToPartOrModel
	local partOrModelToMockUserId = data.partOrModelToMockUserId
	local messagesBySenderId = data.messagesBySenderId

	if not userId and partOrModel then
		userId = partOrModelToMockUserId[partOrModel]

		if not userId then
			userId = HttpService:GenerateGUID(false)
			mockUserIdToPartOrModel = Dictionary.join(mockUserIdToPartOrModel, {
				[userId] = partOrModel,
			})
			partOrModelToMockUserId = Dictionary.join(partOrModelToMockUserId, {
				[partOrModel] = userId,
			})
		end
	end

	local wasRewritten
	local originalText
	if FFlagEnableInExpChatRewrite then
		wasRewritten = data2.wasRewritten
		originalText = data2.originalText
	end

	if byMessageId[messageId] then
		local v2 = {
			userId = userId,
			prefixText = data2.prefixText,
			text = data2.text,
			translation = data2.translation,
			useTranslation = data2.useTranslation,
			textChannel = data2.textChannel,
			messageId = messageId,
			status = data2.status,
			timestamp = data2.timestamp,
			isVisibleInBubbleChat = data2.isVisibleInBubbleChat,
			isVisibleInChatWindow = data2.isVisibleInChatWindow,
			shouldOverrideBubbleChatSettings = data2.shouldOverrideBubbleChatSettings,
			bubbleChatMessageProperties = data2.bubbleChatMessageProperties,
			chatWindowMessageProperties = data2.chatWindowMessageProperties,
			metadata = if FFlagExpChatDictation then data2.metadata else nil,
			textChatMessageInstance =
				if getFFlagExpChatTelemetryEventTrigger() then data2.textChatMessageInstance else nil,

			wasRewritten = wasRewritten,
			originalText = originalText,
			chatActionType = if FFlagEnableInExpChatSummaryOnLua then data2.chatActionType else nil,
			isUniverseChat = data2.isUniverseChat,
			presetId = if FFlagExpChatPresetChatEnabled then data2.presetId else nil,
			presetChatVersion = if FFlagExpChatPresetChatEnabled then data2.presetChatVersion else nil,
		}

		byMessageId = Dictionary.join(byMessageId, { [messageId] = v2 })

		if userId and messagesBySenderId[userId] then
			local result = List.findWhere(messagesBySenderId[userId], function(p, _)
				return p.messageId == messageId
			end)

			if result and result > 0 then
				messagesBySenderId = Dictionary.join(messagesBySenderId, {
					[userId] = List.set(messagesBySenderId[userId], result, v2),
				})
			end
		end

		if
			data2.status == Enum.TextChatMessageStatus.Floodchecked
			or data2.status == Enum.TextChatMessageStatus.MessageTooLong
		then
			windowMessagesInOrder = List.removeIndex(windowMessagesInOrder, List.count(windowMessagesInOrder))

			v = List.removeIndex(v, List.count(v))
			byMessageId = Dictionary.removeKey(byMessageId, data2.messageId)
			if userId then
				local result = List.findWhere(messagesBySenderId[userId], function(p, _)
					return p.messageId == messageId
				end)

				if result and result > 0 then
					messagesBySenderId = Dictionary.join(messagesBySenderId, {
						[userId] = List.removeIndex(messagesBySenderId[userId], result),
					})
				end
			end
		end
		return Dictionary.join(data, {
			windowMessagesInOrder = windowMessagesInOrder,
			windowMessagesInOrderByTabId = Dictionary.join(data.windowMessagesInOrderByTabId, {
				[channelNameForMapOrder] = v,
			}),
			byMessageId = byMessageId,
			messagesBySenderId = messagesBySenderId,
		})
	end

	if #windowMessagesInOrder == data.messageLimit and data2.isVisibleInChatWindow then
		local messageId2 = windowMessagesInOrder[1]
		local userId2 = if byMessageId[messageId2] then byMessageId[messageId2].userId else nil
		windowMessagesInOrder = List.removeIndex(windowMessagesInOrder, 1)

		if userId2 then
			if messagesBySenderId ~= nil and messagesBySenderId[userId2] then
				local result = List.findWhere(messagesBySenderId[userId2], function(p, _)
					return p.messageId == messageId2
				end)
				if result and result > 0 then
					messagesBySenderId = Dictionary.join(messagesBySenderId, {
						[userId2] = List.removeIndex(messagesBySenderId[userId2], result),
					})
				end

				if Dictionary.count(messagesBySenderId[userId2]) == 0 then
					messagesBySenderId = Dictionary.removeKey(messagesBySenderId, userId2)
					if mockUserIdToPartOrModel[userId2] then
						local partOrModel2 = mockUserIdToPartOrModel[userId2]
						if partOrModelToMockUserId[partOrModel2] then
							partOrModelToMockUserId = Dictionary.removeKey(partOrModelToMockUserId, partOrModel2)
						end
						mockUserIdToPartOrModel = Dictionary.removeKey(mockUserIdToPartOrModel, userId2)
					end
				end
			elseif bubbleMessagesInOrderBySenderId ~= nil and bubbleMessagesInOrderBySenderId[userId2] then
				bubbleMessagesInOrderBySenderId = Dictionary.join(bubbleMessagesInOrderBySenderId, {
					[userId2] = List.removeValue(
						bubbleMessagesInOrderBySenderId[userId2],
						messageId2
					),
				})
				if Dictionary.count(bubbleMessagesInOrderBySenderId[userId2]) == 0 then
					Dictionary.removeKey(bubbleMessagesInOrderBySenderId, userId2)
					if mockUserIdToPartOrModel[userId2] then
						local partOrModel2 = mockUserIdToPartOrModel[userId2]
						if partOrModelToMockUserId[partOrModel2] then
							partOrModelToMockUserId = Dictionary.removeKey(partOrModelToMockUserId, partOrModel2)
						end
						mockUserIdToPartOrModel = Dictionary.removeKey(mockUserIdToPartOrModel, userId2)
					end
				end
			end
		end

		if #v == data.messageLimit then
			messageId2 = v[1]
			v = List.removeIndex(v, 1)
			byMessageId = Dictionary.removeKey(byMessageId, messageId2)
		end
	end

	if data2.isVisibleInChatWindow then
		windowMessagesInOrder = List.append(windowMessagesInOrder, messageId)
		v = List.append(v, messageId)
	end

	return Dictionary.join(data, {
		windowMessagesInOrder = windowMessagesInOrder,
		windowMessagesInOrderByTabId = Dictionary.join(data.windowMessagesInOrderByTabId, {
			[channelNameForMapOrder] = v,
		}),
		byMessageId = Dictionary.join(byMessageId, {
			[messageId] = {
				userId = userId,
				prefixText = data2.prefixText,
				text = data2.text,
				translation = data2.translation,
				useTranslation = data2.useTranslation,
				messageId = messageId,
				status = data2.status,
				timestamp = data2.timestamp,
				isVisibleInBubbleChat = data2.isVisibleInBubbleChat,
				isVisibleInChatWindow = data2.isVisibleInChatWindow,
				partOrModel = partOrModel,
				shouldOverrideBubbleChatSettings = data2.shouldOverrideBubbleChatSettings,
				bubbleChatMessageProperties = data2.bubbleChatMessageProperties,
				chatWindowMessageProperties = data2.chatWindowMessageProperties,
				textChannel = data2.textChannel,
				metadata = if FFlagExpChatDictation then data2.metadata else nil,
				textChatMessageInstance =
					if getFFlagExpChatTelemetryEventTrigger() then data2.textChatMessageInstance else nil,

				isHiddenMessage = if FFlagExpChatEnableFOMOUpsell or getFFlagExpChatExcludeFOMORenders()
					then data2.isHiddenMessage
					else nil,

				wasRewritten = wasRewritten,
				originalText = originalText,
				chatActionType = if FFlagEnableInExpChatSummaryOnLua then data2.chatActionType else nil,
				isUniverseChat = data2.isUniverseChat,
				presetId = if FFlagExpChatPresetChatEnabled then data2.presetId else nil,
				presetChatVersion = if FFlagExpChatPresetChatEnabled then data2.presetChatVersion else nil,
			},
		}),
		mockUserIdToPartOrModel = mockUserIdToPartOrModel,
		partOrModelToMockUserId = partOrModelToMockUserId,
		messagesBySenderId = if userId
			then Dictionary.join(messagesBySenderId, {
				[userId] = List.append(messagesBySenderId[userId] or {}, {
					userId = userId,
					prefixText = data2.prefixText,
					text = data2.text,
					translation = data2.translation,
					useTranslation = data2.useTranslation,
					messageId = messageId,
					status = data2.status,
					timestamp = data2.timestamp,
					isVisibleInBubbleChat = data2.isVisibleInBubbleChat,
					isVisibleInChatWindow = data2.isVisibleInChatWindow,
					partOrModel = partOrModel,
					shouldOverrideBubbleChatSettings = data2.shouldOverrideBubbleChatSettings,
					bubbleChatMessageProperties = data2.bubbleChatMessageProperties,
					chatWindowMessageProperties = data2.chatWindowMessageProperties,
					textChannel = data2.textChannel,
					textChatMessageInstance =
						if getFFlagExpChatTelemetryEventTrigger() then data2.textChatMessageInstance else nil,

					wasRewritten = wasRewritten,
					originalText = originalText,
					chatActionType = if FFlagEnableInExpChatSummaryOnLua then data2.chatActionType else nil,
					isUniverseChat = data2.isUniverseChat,
					presetId = if FFlagExpChatPresetChatEnabled then data2.presetId else nil,
					presetChatVersion = if FFlagExpChatPresetChatEnabled then data2.presetChatVersion else nil,
				}),
			})
			else nil,
	})
end

local function globalToggleTranslations(p, p2)
	local useTranslation = p2.useTranslation
	local byMessageId = p.byMessageId
	local dict = {}

	for k, _ in pairs(byMessageId) do
		local entry = byMessageId[k]

		if entry ~= nil then
			dict[k] = {
				prefixText = entry.prefixText,
				text = entry.text,
				translation = entry.translation,
				useTranslation = useTranslation,
				messageId = entry.messageId,
				status = entry.status,
				timestamp = entry.timestamp,
				isVisibleInBubbleChat = entry.isVisibleInBubbleChat,
				isVisibleInChatWindow = entry.isVisibleInChatWindow,
				partOrModel = entry.partOrModel,
				shouldOverrideBubbleChatSettings = entry.shouldOverrideBubbleChatSettings,
				bubbleChatMessageProperties = entry.bubbleChatMessageProperties,
				chatWindowMessageProperties = entry.chatWindowMessageProperties,
				userId = entry.userId,
				textChannel = entry.textChannel,
				textChatMessageInstance =
					if getFFlagExpChatTelemetryEventTrigger() then entry.textChatMessageInstance else nil,

				wasRewritten = if FFlagEnableInExpChatRewrite then entry.wasRewritten else nil,
				originalText = if FFlagEnableInExpChatRewrite then entry.originalText else nil,
				chatActionType = if FFlagEnableInExpChatSummaryOnLua then entry.chatActionType else nil,
				presetId = if FFlagExpChatPresetChatEnabled then entry.presetId else nil,
				presetChatVersion = if FFlagExpChatPresetChatEnabled then entry.presetChatVersion else nil,
			}
		end
	end

	return Dictionary.join(p, {
		byMessageId = Dictionary.join(byMessageId, dict),
	})
end

local function individualToggleTranslation(p, p2)
	local useTranslation = p2.useTranslation
	local messageId = p2.messageId
	local byMessageId = p.byMessageId

	local entry = byMessageId[messageId]

	if entry ~= nil then
		return Dictionary.join(p, {
			byMessageId = Dictionary.join(byMessageId, {
				[messageId] = {
					prefixText = entry.prefixText,
					text = entry.text,
					translation = entry.translation,
					useTranslation = useTranslation,
					messageId = entry.messageId,
					status = entry.status,
					timestamp = entry.timestamp,
					isVisibleInBubbleChat = entry.isVisibleInBubbleChat,
					isVisibleInChatWindow = entry.isVisibleInChatWindow,
					partOrModel = entry.partOrModel,
					shouldOverrideBubbleChatSettings = entry.shouldOverrideBubbleChatSettings,
					bubbleChatMessageProperties = entry.bubbleChatMessageProperties,
					chatWindowMessageProperties = entry.chatWindowMessageProperties,
					userId = entry.userId,
					textChannel = entry.textChannel,
					textChatMessageInstance =
						if getFFlagExpChatTelemetryEventTrigger() then entry.textChatMessageInstance else nil,

					wasRewritten = if FFlagEnableInExpChatRewrite then entry.wasRewritten else nil,
					originalText = if FFlagEnableInExpChatRewrite then entry.originalText else nil,
					chatActionType = if FFlagEnableInExpChatSummaryOnLua then entry.chatActionType else nil,
					presetId = if FFlagExpChatPresetChatEnabled then entry.presetId else nil,
					presetChatVersion = if FFlagExpChatPresetChatEnabled then entry.presetChatVersion else nil,
				},
			}),
		})
	end

	return nil
end

local function mapByMessageIdInOrderBubbleChat(data, p)
	local bubbleChatMessageTable = p.bubbleChatMessageTable

	local data2 = {
		userId = bubbleChatMessageTable.bubbleChatMessageUserId,
		prefixText = "",
		text = bubbleChatMessageTable.message,
		translation = bubbleChatMessageTable.translation,
		useTranslation = getChatTranslationEnabled(),
		messageId = bubbleChatMessageTable.bubbleChatMessageId,
		status = Enum.TextChatMessageStatus.Success,
		timestamp = bubbleChatMessageTable.timestamp,
		partOrModel = bubbleChatMessageTable.partOrModel,
		shouldOverrideBubbleChatSettings = true,
		isVisibleInBubbleChat = true,
		isVisibleInChatWindow = false,
		bubbleChatMessageProperties = bubbleChatMessageTable.bubbleChatMessageProperties,
	}

	return mapByMessageIdInOrderHelper(data, data2)
end

local function mapByMessageIdInOrder(data, data2)
	local textChatMessage = data2.textChatMessage
	local text, translation

	if FFlagEnableInExpChatRewrite then
		text, translation = getTextAndTranslation(textChatMessage)
	else
		if getFFlagExpChatProtectedChatInternalAPIs() then
			text = textChatMessage.TextInternal
		else
			text = textChatMessage.Text
		end
		if getFFlagExpChatProtectedChatInternalAPIs() then
			translation = textChatMessage.TranslationInternal
		else
			translation = textChatMessage.Translation
		end
	end

	local userId
	if textChatMessage.TextSource then
		userId = tostring(textChatMessage.TextSource.UserId)
	elseif FFlagExpChatFixLocalUserVerifiedBadge and data2.type == OutgoingMessageSent.name and Players.LocalPlayer then
		userId = tostring(Players.LocalPlayer.UserId)
	end

	local flag = userId == nil
		or not (
			not data.canLocalUserChat
			and (not FFlagExpChatPresetChatEnabled or (textChatMessage.PresetId or "") == "")
		)
			and (
				textChatMessage.Status == Enum.TextChatMessageStatus.Success
				or textChatMessage.Status == Enum.TextChatMessageStatus.Sending
			)

	local has = if userId then Set.has(data._mutedUserIds, userId) else false
	local isVisibleInChatWindow = flag and not has

	local isVisibleInBubbleChat = false

	local isBubbleChatEnabled
	if FFlagExpChatUseChatConfigStore then
		isBubbleChatEnabled = GetChatConfigurationStore(false).getIsBubbleChatEnabled(false)
	else
		isBubbleChatEnabled = data.isBubbleChatEnabled
	end
	if
		isBubbleChatEnabled
		and isVisibleInChatWindow
		and (not FFlagEnableInExpChatSummaryOnLua or userId ~= nil)
		and (
			textChatMessage.Status == Enum.TextChatMessageStatus.Success
			or textChatMessage.Status == Enum.TextChatMessageStatus.Sending
		)
	then
		isVisibleInBubbleChat = true
	end

	if
		FFlagExpChatDisableUniverseBubbleChat
		and GetFFlagTextChatEnableUniverseChatTabs()
		and data2.isUniverseChat == true
		and (not FFlagExpChatGlobalTabDefault or not isGlobalBubbleChatEnabled())
	then
		isVisibleInBubbleChat = false
	end

	if
		not data2.isUniverseChat
		and data2.channelNameOverride == nil
		and not shouldRenderTextChannelInDefaultWindow(textChatMessage.TextChannel, getTextChannelDisplayMode())
	then
		isVisibleInChatWindow = false
	end

	local prefixText
	if getFFlagExpChatProtectedChatInternalAPIs() then
		prefixText = textChatMessage.PrefixTextInternal
	else
		prefixText = textChatMessage.PrefixText
	end
	if GetFFlagTextChatEnableUniverseChatTabs() and data2.channelNameOverride and #prefixText > 0 then
		local nameColor
		if textChatMessage.TextSource then
			nameColor = computeNameColor(textChatMessage.TextSource.Username)
		else
			nameColor = computeNameColor(Players.LocalPlayer.Name)
		end

		prefixText = `<font color="#{nameColor:ToHex()}">{prefixText}</font>`
	end

	local data3 = {
		userId = userId,
		prefixText = prefixText,
		text = text,
		translation = translation,
		useTranslation = getChatTranslationEnabled(),
		textChannel = textChatMessage.TextChannel,
		messageId = textChatMessage.MessageId,
		status = textChatMessage.Status,
		timestamp = textChatMessage.Timestamp,
		isVisibleInBubbleChat = isVisibleInBubbleChat,
		isVisibleInChatWindow = isVisibleInChatWindow,
		bubbleChatMessageProperties = textChatMessage.BubbleChatMessageProperties,
		chatWindowMessageProperties = textChatMessage.ChatWindowMessageProperties,
		textChatMessageInstance = if getFFlagExpChatTelemetryEventTrigger() then textChatMessage else nil,
		wasRewritten = if FFlagEnableInExpChatRewrite then textChatMessage.WasRewritten else nil,
		originalText = if FFlagEnableInExpChatRewrite then textChatMessage.OriginalText else nil,
		chatActionType = if FFlagEnableInExpChatSummaryOnLua then textChatMessage.ChatActionType else nil,
		isUniverseChat = data2.isUniverseChat,
		presetId = if FFlagExpChatPresetChatEnabled then textChatMessage.PresetId else nil,
		presetChatVersion = if FFlagExpChatPresetChatEnabled then textChatMessage.PresetChatVersion else nil,
	}

	return mapByMessageIdInOrderHelper(
		data,
		data3,
		if GetFFlagTextChatEnableUniverseChatTabs() then data2.channelNameOverride else nil
	)
end

local function mapByMessageIdInOrderLegacyBubbleChat(data, p)
	local messageData = p.messageData
	local timestamp
	if messageData.timestamp then
		timestamp = DateTime.fromUnixTimestampMillis(messageData.timestamp)
	else
		timestamp = DateTime.now()
	end

	local data2 = {
		userId = messageData.userId,
		prefixText = "",
		text = messageData.text,
		messageId = messageData.id,
		status = Enum.TextChatMessageStatus.Success,
		timestamp = timestamp,
		partOrModel = messageData.adornee,
		shouldOverrideBubbleChatSettings = true,
		isVisibleInBubbleChat = true,
		isVisibleInChatWindow = false,
	}
	return mapByMessageIdInOrderHelper(data, data2)
end

local function mapByMessageIdInOrderHiddenMessage(data, p)
	local userMessageIntent = p.userMessageIntent

	local result = string.len(if getFFlagExpChatProtectedChatInternalAPIs() then userMessageIntent.TextInternal else userMessageIntent.Text)

	local min = math.max(FIntExpChatRandomCharChangeLowerBound, -(result - 1))

	local randomValue = math.random(min, FIntExpChatRandomCharChangeUpperBound)
	local text = string.rep(Config.DOT_TEXT, result + randomValue)

	local data2 = {
		userId = nil,
		prefixText = Config.LOCK_EMOJI .. " :",
		text = text,
		textChannel = userMessageIntent.TextChannel,
		messageId = userMessageIntent.MessageId,
		status = userMessageIntent.Status,
		timestamp = userMessageIntent.Timestamp,
		isVisibleInBubbleChat = false,
		isVisibleInChatWindow = true,
		textChatMessageInstance = if getFFlagExpChatTelemetryEventTrigger() then userMessageIntent else nil,
		isHiddenMessage = true,
	}
	return mapByMessageIdInOrderHelper(data, data2)
end

local function mapUniverseChatSystemMessage(data, data2)
	local messageId = HttpService:GenerateGUID(false)
	local result = sanitizeForRichText(data2.text)
	local text
	if GetFFlagExpChatSyntheticSystemMessageRichText() then
		text = generateRichSystemMessageTextFormat(
			result,
			if FFlagExpChatDictation then data2.isError else nil,
			data2.postProcessMessage
		)
	else
		text = result
	end

	local data3 = {
		userId = nil,
		prefixText = "",
		text = text,
		translation = nil,
		useTranslation = false,
		messageId = messageId,
		timestamp = DateTime.fromUnixTimestampMillis(workspace:GetServerTimeNow() * 1000),
		status = Enum.TextChatMessageStatus.Success,
		isVisibleInChatWindow = true,
		isVisibleInBubbleChat = false,
		textChannel = nil,
		bubbleChatMessageProperties = nil,
		chatWindowMessageProperties = nil,
		textChatMessageInstance = nil,
		partOrModel = nil,
		metadata = data2.metadata,
	}

	return mapByMessageIdInOrderHelper(
		data,
		data3,
		if GetFFlagTextChatEnableUniverseChatTabs() then data2.channelNameOverride else nil
	)
end

return Rodux.createReducer(v, {
	[ChannelTabsConfigurationEnabled.name] = function(p, p2)
		if not GetFFlagTextChatEnableUniverseChatTabs() then
			return p
		end
		return Dictionary.join(p, { channelTabsConfigurationEnabled = p2.enabled })
	end,

	[IncomingMessageReceived.name] = mapByMessageIdInOrder,
	[IncomingBubbleChatMessageReceived.name] = mapByMessageIdInOrderBubbleChat,
	[OutgoingMessageSent.name] = mapByMessageIdInOrder,
	[UserMuted.name] = function(p, p2)
		return Dictionary.join(p, {
			_mutedUserIds = Set.add(p._mutedUserIds, p2.userId),
		})
	end,
	[UserUnmuted.name] = function(p, p2)
		return Dictionary.join(p, {
			_mutedUserIds = Set.subtract(p._mutedUserIds, p2.userId),
		})
	end,
	[PlayerRemoved.name] = function(data, p)
		local filtered = Dictionary.filter(data.bubbleMessagesInOrderBySenderId, function(_, userId)
			return userId ~= p.userId
		end)
		local filtered2 = Dictionary.filter(data.messagesBySenderId, function(_, userId)
			return userId ~= p.userId
		end)
		local flag = not Set.has(data._mutedUserIds, p.userId)

		if #filtered == 0 and #filtered2 == 0 and flag then
			return data
		end
		return Dictionary.join(data, {
			messagesBySenderId = filtered2,
			_mutedUserIds = Set.subtract(data._mutedUserIds, p.userId),
		})
	end,
	[ChatPrivacySettingsReceived.name] = function(p, p2)
		return Dictionary.join(p, { canLocalUserChat = p2.canUserChat })
	end,
	[ChatPrivacySettingsFetchFailed.name] = function(p, _)
		return Dictionary.join(p, { canLocalUserChat = false })
	end,
	[ConfigurationObjectsLoaded.name] = function(p, p2)
		return Dictionary.join(p, {
			isBubbleChatEnabled = if p2.bubbleChatSettings.Enabled then p2.bubbleChatSettings.Enabled else false,
		})
	end,

	[BubbleChatSettingsChanged.name] = function(p, p2)
		if p2.property ~= "Enabled" then
			return p
		end

		local mapped = Dictionary.map(p.byMessageId, function(p)
			if p.shouldOverrideBubbleChatSettings then
				return p
			end
			return Dictionary.join(p, {
				isVisibleInBubbleChat = p2.value and p.isVisibleInChatWindow,
			})
		end)

		return Dictionary.join(p, {
			byMessageId = mapped,
			isBubbleChatEnabled = p2.value,
		})
	end,
	[ChatWindowMessagesCleared.name] = function(p, _)
		local mapped = Dictionary.map(p.byMessageId, function(p)
			return Dictionary.join(p, { isVisibleInChatWindow = false })
		end)

		return Dictionary.join(p, {
			windowMessagesInOrder = {},
			windowMessagesInOrderByTabId = {},
			byMessageId = mapped,
		})
	end,
	[ChatTranslationGlobalToggled.name] = globalToggleTranslations,
	[ChatTranslationMessageToggled.name] = individualToggleTranslation,
	[LegacyBubbleCreated.name] = mapByMessageIdInOrderLegacyBubbleChat,
	[LegacyBubbleTextUpdated.name] = function(p, p2)
		local byMessageId = p.byMessageId
		local messagesBySenderId = p.messagesBySenderId
		local messageId = p2.messageId
		local newText = p2.newText
		if byMessageId[messageId] then
			local entry = byMessageId[messageId]
			entry.text = newText
			byMessageId = Dictionary.join(byMessageId, { [messageId] = entry })

			local userId = entry.userId
			if userId and messagesBySenderId[userId] then
				local result = List.findWhere(messagesBySenderId[userId], function(p, _)
					return p.messageId == messageId
				end)
				if result and result > 0 then
					messagesBySenderId = Dictionary.join(messagesBySenderId, {
						[userId] = List.set(messagesBySenderId[userId], result, entry),
					})
				end
			end
		end

		return Dictionary.join(p, {
			byMessageId = byMessageId,
			messagesBySenderId = messagesBySenderId,
		})
	end,
	[HiddenMessageReceived.name] = mapByMessageIdInOrderHiddenMessage,
	[UniverseChatSystemMessageAdded.name] = mapUniverseChatSystemMessage,
	[HiddenMessagesCleared.name] = function(data, _)
		if not FFlagExpChatClearHiddenMessagesPostAgeCheck then
			return data
		end

		local mapped = Dictionary.map(data.byMessageId, function(p)
			if p.isHiddenMessage then
				return Dictionary.join(p, { isVisibleInChatWindow = false })
			end

			return p
		end)

		local filtered = List.filter(data.windowMessagesInOrder, function(key)
			local entry = mapped[key]
			return entry and not entry.isHiddenMessage
		end)

		local mapped2 = Dictionary.map(data.windowMessagesInOrderByTabId, function(p)
			return List.filter(p, function(key)
				local entry = mapped[key]
				return entry and not entry.isHiddenMessage
			end)
		end)

		return Dictionary.join(data, {
			windowMessagesInOrder = filtered,
			windowMessagesInOrderByTabId = mapped2,
			byMessageId = mapped,
		})
	end,
})