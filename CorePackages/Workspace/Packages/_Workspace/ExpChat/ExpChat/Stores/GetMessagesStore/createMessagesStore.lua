local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local SharedFlags = require(parent.SharedFlags)
local isWhiteSpaceOnly = require(ExpChat.isWhiteSpaceOnly)

local GetChatConfigurationStore = require(ExpChat.Stores.GetChatConfigurationStore)
local computeNameColor = require(parent.ChatUIPrimitives).Utils.computeNameColor
local TextChatMessageChatActionType = require(ExpChat.TextChatMessageChatActionType)
local ExpChatShared = require(ExpChat.Parent.ExpChatShared)
local shouldRenderTextChannelInDefaultWindow = ExpChatShared.shouldRenderTextChannelInDefaultWindow
local getTextChannelDisplayMode = ExpChatShared.getTextChannelDisplayMode
local getTextAndTranslation = require(ExpChat.getTextAndTranslation)
local getServerTimeNowMillis = require(ExpChat.BubbleChat.Helpers.getServerTimeNowMillis)
local Config = require(ExpChat.Config)
local sanitizeForRichText = require(ExpChat.sanitizeForRichText)
local generateRichSystemMessageTextFormat = require(ExpChat.generateRichSystemMessageTextFormat)

local TextChatService = game:GetService("TextChatService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local llama = require(parent.llama)
local List = llama.List
local Dictionary = llama.Dictionary
local Set = llama.Set

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local createProxy = SignalsExperimental.createProxy
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagEnableInExpChatRewrite = require(ExpChat.Flags.FFlagEnableInExpChatRewrite)
local FFlagEnableInExpChatSummaryOnLua = require(ExpChat.Flags.FFlagEnableInExpChatSummaryOnLua)
local FIntExpChatRandomCharChangeLowerBound = require(ExpChat.Flags.FIntExpChatRandomCharChangeLowerBound)
local FIntExpChatRandomCharChangeUpperBound = require(ExpChat.Flags.FIntExpChatRandomCharChangeUpperBound)
local getFFlagExpChatTelemetryEventTrigger = require(ExpChat.Flags.getFFlagExpChatTelemetryEventTrigger)

local FFlagExpChatClearHiddenMessagesPostAgeCheck = require(ExpChat.Flags.FFlagExpChatClearHiddenMessagesPostAgeCheck)
local FFlagExpChatEnableV2ChatWindow = require(ExpChat.Flags.FFlagExpChatEnableV2ChatWindow)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatDisableUniverseBubbleChat = ExpChatShared.Flags.FFlagExpChatDisableUniverseBubbleChat
local isGlobalBubbleChatEnabled = require(ExpChat.isGlobalBubbleChatEnabled)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local GetFFlagExpChatSyntheticSystemMessageRichText = ExpChatShared.Flags.GetFFlagExpChatSyntheticSystemMessageRichText

local FFlagExpChatMessagesStoreKeepInByMessageId = require(ExpChat.Flags.FFlagExpChatMessagesStoreKeepInByMessageId)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs
local FFlagExpChatDictation = SharedFlags.FFlagExpChatDictation
local FFlagExpChatMessagesStoreBatch = require(ExpChat.Flags.FFlagExpChatMessagesStoreBatch)
local FFlagExpChatMessagesStoreUseProxy = require(ExpChat.Flags.FFlagExpChatMessagesStoreUseProxy)
local FFlagExpChatMessagesStoreMemoryCleanup = require(ExpChat.Flags.FFlagExpChatMessagesStoreMemoryCleanup)

local FFlagExpChatEvictFloodcheckedFromWindowOrder = require(ExpChat.Flags.FFlagExpChatEvictFloodcheckedFromWindowOrder)
local FFlagExpChatFixLocalUserVerifiedBadge = require(ExpChat.Flags.FFlagExpChatFixLocalUserVerifiedBadge)
local isBorderlessBubbleChatEnabled = require(ExpChat.isBorderlessBubbleChatEnabled)

local ExpChatPresetChatEmojiEffectExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiEffectExperimentation
local logPresetChatEmojiEffectExposure = require(ExpChat.PresetChat.logPresetChatEmojiEffectExposure)
local FFlagExpChatRenderHistoricalMessages = require(ExpChat.Flags.FFlagExpChatRenderHistoricalMessages)
local FFlagExpChatMessageHistoryExperiment = SharedFlags.FFlagExpChatMessageHistoryExperiment
local FFlagChatTranslationReadsUserGameSettings = SharedFlags.FFlagChatTranslationReadsUserGameSettings
local ExpChatMessageHistoryExperimentation = require(parent.SocialExperiments).ExpChatMessageHistoryExperimentation

function getChatTranslationEnabled()
	if FFlagChatTranslationReadsUserGameSettings then
		return UserSettings().GameSettings.ChatTranslationEnabled
	end
	return TextChatService.ChatTranslationEnabled
end

local function createMessagesStore(callback)
	local config = {
		canLocalUserChat = false,
		isBubbleChatEnabled = false,
		mutedUserIds = {},
		messageLimit = 50,
		windowMessagesInOrder = {},
		windowMessagesInOrderByTabId = {},
		byMessageId = {},
		mockUserIdToPartOrModel = {},
		partOrModelToMockUserId = {},
		messagesBySenderId = {},

		messageComponentRingBuffer = {},
		nextMessageComponentPointer = 1,
	}

	local signal, fn = createSignal(config.byMessageId)

	local proxy = if FFlagExpChatMessagesStoreUseProxy then createProxy({}) else nil

	local signal2, fn2 = createSignal(config.messagesBySenderId)

	local proxy2 = if FFlagExpChatMessagesStoreUseProxy then createProxy({}) else nil

	local signal3, fn3 = createSignal(config.windowMessagesInOrder)

	local signal4, fn4 = createSignal(config.windowMessagesInOrderByTabId)
	local signal5, fn5 = createSignal(config.mutedUserIds)

	local getMutedUserIds = if callback ~= nil
		then createComputed(function(p)
			local result = signal5(p)
			local result2 = callback(p)
			local clone = table.clone(result)
			for k in result2 do
				clone[k] = true
			end
			return clone
		end)
		else signal5

	local signal6, setCanLocalUserChat = createSignal(config.canLocalUserChat)
	local signal7 = createSignal(config.isBubbleChatEnabled)
	local signal8, fn6 = createSignal(config.mockUserIdToPartOrModel)
	local signal9, fn7 = createSignal(config.partOrModelToMockUserId)

	local signal10, setChannelTabsConfigurationEnabled = createSignal(false)

	local signal11, fn8 = createSignal(config.messageComponentRingBuffer)

	local signal12, fn9 = createSignal(config.nextMessageComponentPointer)

	local dict = {}

	local sum = 0
	local sum2 = 0

	local dict2 = {}

	local signal13, setActiveChannelFilter = createSignal(nil)

	local updateNextMessageComponent
	local repopulateMessageComponents
	local flag = false
	local flag2 = false

	local dict3 = {}

	local function readByMessageId() -- 7 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			return proxy
		end
		return signal(false)
	end

	local function readByMessageIdReactive(value) -- 5 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			return proxy(value)
		end
		return signal(value)
	end

	local function writeByMessageId(messageId: string, p) -- 3 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			proxy[messageId] = p
		elseif p ~= nil then
			fn(function(p2)
				return Dictionary.join(p2, { [messageId] = p })
			end)
		else
			fn(function(p)
				return Dictionary.removeKey(p, messageId)
			end)
		end
	end

	local function updateByMessageId(key: string, callback) -- 2 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			local entry = proxy[key]
			if entry then
				local result = callback(entry)
				if result then
					proxy[key] = result
				end
			end
		else
			fn(function(options)
				if not options or not options[key] then
					return options or {}
				end
				local result = callback(options[key])
				if result then
					return Dictionary.join(options, { [key] = result })
				end
				return options
			end)
		end
	end

	local function forEachByMessageId(callback)
		if FFlagExpChatMessagesStoreUseProxy then
			for k in proxy do
				local entry = proxy[k]
				if entry then
					local result = callback(k, entry)
					if result then
						proxy[k] = result
					end
				end
			end
		else
			fn(function(items)
				if not items then
					return {}
				end
				local result = {}
				for k, item in items do
					local result2 = callback(k, item)
					result[k] = result2 or item
				end
				return result
			end)
		end
	end

	local function readMessagesBySenderIdReactive(value) -- 2 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			return proxy2(value)
		end
		return signal2(value)
	end

	local function writeMessagesBySenderId(text: string, p) -- 1 equivalent call inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			proxy2[text] = p
		elseif p ~= nil then
			fn2(function(p2)
				return Dictionary.join(p2, { [text] = p })
			end)
		else
			fn2(function(p)
				return Dictionary.removeKey(p, text)
			end)
		end
	end

	local function updateMessagesBySenderId(userId: string, callback) -- 4 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreUseProxy then
			proxy2[userId] = callback(proxy2[userId])
		else
			fn2(function(byUserId)
				local result = callback(byUserId[userId])
				if result == nil then
					return Dictionary.removeKey(byUserId, userId)
				end
				return Dictionary.join(byUserId, { [userId] = result })
			end)
		end
	end

	local function resolveChannelNameForMapOrder(state, channelNameOverride: string?)
		if GetFFlagTextChatEnableUniverseChatTabs() then
			if channelNameOverride then
				return channelNameOverride
			elseif state.textChannel then
				if state.textChannel.Name == "RBXSystem" or not signal10(false) then
					return "RBXGeneral"
				end
				return state.textChannel.Name
			end

			return nil
		end

		if state.textChannel then
			return state.textChannel.Name == "RBXSystem" and "RBXGeneral" or state.textChannel.Name
		end
		return nil
	end

	local function maybeBatch(callback) -- 8 equivalent calls inferred from this helper
		if FFlagExpChatMessagesStoreBatch then
			SignalsExperimental.batch(callback)
		else
			callback()
		end
	end

	local function batchWrites(callback)
		if flag then
			maybeBatch(callback) -- inferred equivalent call
			return
		end

		flag = true
		flag2 = false
		maybeBatch(callback) -- inferred equivalent call
		flag = false

		if flag2 then
			flag2 = false
			repopulateMessageComponents()
		end
	end

	local function isHistoricalWindowMessage(key: string): boolean -- 3 equivalent calls inferred from this helper
		local result = readByMessageId() -- inferred equivalent call
		local v = result and result[key]
		return v ~= nil and v.isHistorical == true
	end

	local function countHistoricalPrefix(list, callback)
		local count = 0
		for _, item in ipairs(list) do
			local result = callback(item)
			if not result or not result.isHistorical then
				break
			end
			count += 1
		end
		return count
	end

	local computed = if FFlagExpChatRenderHistoricalMessages
		then createComputed(function(p)
			local result = readByMessageIdReactive(p) -- inferred equivalent call
			return countHistoricalPrefix(signal3(p), function(key)
				return result[key]
			end)
		end)
		else nil

	local computed2 = if FFlagExpChatRenderHistoricalMessages
		then createComputed(function(p)
			local result = readByMessageIdReactive(p) -- inferred equivalent call
			local userId = if Players.LocalPlayer then tostring(Players.LocalPlayer.UserId) else nil
			local count = 0
			for _, key in signal3(p) do
				local entry = result[key]
				if not entry or not entry.isHistorical then
					break
				end
				if entry.userId ~= userId then
					count += 1
				end
			end
			return count
		end)
		else nil

	local function insertWindowMessageIdInOrder(list, messageId: string, isHistorical: boolean?)
		if not FFlagExpChatRenderHistoricalMessages or not isHistorical then
			return List.append(list, messageId)
		end
		local result = readByMessageId() -- inferred equivalent call
		local count = countHistoricalPrefix(list, function(key)
			return result[key]
		end)
		if count == #list then
			return List.append(list, messageId)
		end
		return List.insert(list, count + 1, messageId)
	end

	local function capHistoricalPrefix(list, p)
		if not p.isHistorical then
			return list
		end

		local historyArm = ExpChatMessageHistoryExperimentation.getHistoryArm(signal6(false))
		local result = readByMessageId() -- inferred equivalent call
		local function resolve(messageId: string) -- 1 equivalent call inferred from this helper
			if messageId == p.messageId then
				return p
			end
			return result and result[messageId]
		end

		local count = countHistoricalPrefix(list, resolve)
		local maxCount = if historyArm then historyArm.maxCount else 0
		local maxAgeSeconds = if historyArm then historyArm.maxAgeSeconds else 0
		local start = math.max(1, count - maxCount + 1)
		if maxAgeSeconds > 0 then
			local elapsed = workspace:GetServerTimeNow() - maxAgeSeconds
			for i = start, count do
				local resolved = resolve(list[i]) -- inferred equivalent call
				if resolved and elapsed <= resolved.timestamp.UnixTimestamp then
					break
				end
				start = i + 1
			end
		end
		if start == 1 then
			return list
		end
		if start > #list then
			return {}
		end

		return List.slice(list, start)
	end

	local function shouldDropHistoricalAtLimit(state) -- 1 equivalent call inferred from this helper
		local result = signal3(false)
		return state.isHistorical == true
			and state.isVisibleInChatWindow
			and #result >= config.messageLimit
			and not isHistoricalWindowMessage(result[1]) -- inferred equivalent call
	end

	local function syncPoolForInsert(messageId: string, flag3: boolean) -- 1 equivalent call inferred from this helper
		if not flag3 and not flag2 then
			updateNextMessageComponent(messageId)
		elseif flag then
			flag2 = true
		else
			repopulateMessageComponents()
		end
	end

	local function keepHistoricalFlag(state)
		if isHistoricalWindowMessage(state.messageId) then -- inferred equivalent call
			return Dictionary.join(state, { isHistorical = true })
		end
		return state
	end

	local function addMessage(state) -- 5 equivalent calls inferred from this helper
		maybeBatch(function() -- inferred equivalent call
			local result = readByMessageId() -- inferred equivalent call
			if isBorderlessBubbleChatEnabled() then
				local v = result and result[state.messageId]

				state.bubbleChatReceivedAtMillis = v and v.bubbleChatReceivedAtMillis or getServerTimeNowMillis()
			end
			if result and result[state.messageId] then
				if
					FFlagExpChatEvictFloodcheckedFromWindowOrder
					and (
						state.status == Enum.TextChatMessageStatus.Floodchecked
						or state.status == Enum.TextChatMessageStatus.MessageTooLong
					)
				then
					fn3(function(p)
						return List.filter(p, function(messageId)
							return messageId ~= state.messageId
						end)
					end)

					local channelNameForMapOrder = resolveChannelNameForMapOrder(state, state.channelNameOverride)
					if channelNameForMapOrder then
						fn4(function(dict)
							local entry = dict[channelNameForMapOrder]
							if not entry then
								return dict
							end
							local filtered = List.filter(entry, function(messageId)
								return messageId ~= state.messageId
							end)
							return Dictionary.join(dict, { [channelNameForMapOrder] = filtered })
						end)
					end

					writeByMessageId(state.messageId) -- inferred equivalent call

					if state.userId then
						updateMessagesBySenderId(state.userId, function(p) -- inferred equivalent call
							if not p then
								return nil
							end

							local filtered = if FFlagExpChatMessagesStoreMemoryCleanup
								then List.filter(p, function(messageId)
									return messageId ~= state.messageId
								end)
								else List.filter(p, function(p)
									return p.messageId ~= state.messageId
								end)

							if #filtered == 0 then
								return nil
							end
							return filtered
						end)
					end

					return
				end

				if FFlagExpChatRenderHistoricalMessages then
					writeByMessageId(state.messageId, keepHistoricalFlag(state))
				else
					writeByMessageId(state.messageId, state)
				end

				if not FFlagExpChatMessagesStoreMemoryCleanup and state.userId then
					updateMessagesBySenderId(state.userId, function(list) -- inferred equivalent call
						if not list then
							return nil
						end
						local foundIndex
						for i, item in ipairs(list) do
							if item.messageId == state.messageId then
								foundIndex = i
								break
							end
						end

						if foundIndex then
							return List.set(list, foundIndex, state)
						end

						return list
					end)
				end

				return
			end

			if FFlagExpChatRenderHistoricalMessages and shouldDropHistoricalAtLimit(state) then -- inferred equivalent call
				return
			end

			local userId = state.userId
			local partOrModel = state.partOrModel

			if not userId and partOrModel then
				local result2 = signal9(false)
				userId = result2[partOrModel]

				if not userId then
					userId = HttpService:GenerateGUID(false)

					fn6(function(p)
						return Dictionary.join(p, { [userId] = partOrModel })
					end)

					fn7(function(p)
						return Dictionary.join(p, { [partOrModel] = userId })
					end)
				end
			end

			local v = if userId ~= state.userId then Dictionary.join(state, { userId = userId }) else state

			local v2
			if GetFFlagTextChatEnableUniverseChatTabs() and v.channelNameOverride then
				v2 = v.channelNameOverride
			elseif v.textChannel then
				if
					v.textChannel.Name == "RBXSystem"
					or GetFFlagTextChatEnableUniverseChatTabs() and not signal10(false)
				then
					v2 = "RBXGeneral"
				else
					v2 = v.textChannel.Name
				end
			end

			if v.isVisibleInChatWindow then
				local messageIds = signal3(false)

				local messageIds2 = if v2 then signal4(false)[v2] or {} else {}

				if #messageIds >= config.messageLimit then
					local messageId = messageIds[1]
					local v3 = result and result[messageId]

					if v3 then
						if not FFlagExpChatMessagesStoreKeepInByMessageId then
							writeByMessageId(messageId) -- inferred equivalent call
						end

						if v3.userId then
							updateMessagesBySenderId(v3.userId, function(p) -- inferred equivalent call
								if not p then
									return nil
								end

								local filtered = if FFlagExpChatMessagesStoreMemoryCleanup
									then List.filter(p, function(p)
										return p ~= messageId
									end)
									else List.filter(p, function(p)
										return p.messageId ~= messageId
									end)

								if #filtered == 0 then
									local result = signal8(false)
									if result[v3.userId] then
										local entry = result[v3.userId]

										fn7(function(p)
											return Dictionary.removeKey(p, entry)
										end)

										fn6(function(p)
											return Dictionary.removeKey(p, v3.userId)
										end)
									end

									return nil
								end
								return filtered
							end)
						end

						fn3(function(p)
							return List.removeIndex(p, 1)
						end)

						if FFlagExpChatMessagesStoreMemoryCleanup then
							dict3[messageId] = nil
						end
					end
				end

				if v2 and #messageIds2 >= config.messageLimit then
					local messageId = messageIds2[1]
					if messageId then
						fn4(function(dict)
							local v = dict[v2] or {}
							local result = List.removeIndex(v, 1)
							return Dictionary.join(dict, { [v2] = result })
						end)

						if result and result[messageId] then
							writeByMessageId(messageId) -- inferred equivalent call
						end

						if FFlagExpChatMessagesStoreMemoryCleanup then
							dict3[messageId] = nil
						end
					end
				end
			end

			writeByMessageId(v.messageId, v)

			if v.userId then
				updateMessagesBySenderId(v.userId, function(options) -- inferred equivalent call
					local options2 = options or {}

					local found = false
					if FFlagExpChatMessagesStoreMemoryCleanup then
						for _, option in ipairs(options2) do
							if option == v.messageId then
								found = true
								break
							end
						end
					else
						for _, option in ipairs(options2) do
							if option.messageId == v.messageId then
								found = true
								break
							end
						end
					end

					if not found then
						local v3 = if FFlagExpChatMessagesStoreMemoryCleanup then v.messageId else v

						return List.append(options2, v3)
					end
					return options2
				end)
			end

			local v3 = false
			if v.isVisibleInChatWindow then
				fn3(function(list)
					local list2 = insertWindowMessageIdInOrder(list, v.messageId, v.isHistorical)
					v3 = v3 or list2[#list2] ~= v.messageId
					if FFlagExpChatMessageHistoryExperiment then
						local capHistoricalPrefix2 = capHistoricalPrefix(list2, v)
						v3 = v3 or #capHistoricalPrefix2 < #list2
						return capHistoricalPrefix2
					end
					return list2
				end)

				if v2 then
					fn4(function(dict)
						local list = dict[v2] or {}
						local result = insertWindowMessageIdInOrder(
							list,
							v.messageId,
							v.isHistorical
						)
						v3 = v3 or result[#result] ~= v.messageId
						if FFlagExpChatMessageHistoryExperiment then
							result = capHistoricalPrefix(result, v)
						end
						return Dictionary.join(dict, { [v2] = result })
					end)
				end

				if FFlagExpChatEnableV2ChatWindow then
					local result2 = signal13(false)
					if result2 == nil or v2 == result2 then
						syncPoolForInsert(v.messageId, v3) -- inferred equivalent call
					end
				end
			end
		end)
	end

	local dict4 = {}

	local function getMessage(key: string)
		if FFlagExpChatMessagesStoreUseProxy then
			return function(p)
				return readByMessageIdReactive(p)[key] -- inferred equivalent call
			end
		end

		if not dict3[key] then
			dict3[key] = createComputed(function(p)
				local result = signal(p)
				if not result or not result[key] then
					return nil
				end
				return result[key]
			end)
		end
		return dict3[key]
	end

	local function getUserMessageCache(p: string)
		local text = tostring(p)
		if not dict4[text] then
			dict4[text] = {}

			if not FFlagExpChatMessagesStoreMemoryCleanup then
				dict4[text].messages = createComputed(function(p)
					local messagesBySenderIdReactive = readMessagesBySenderIdReactive(p) -- inferred equivalent call
					return messagesBySenderIdReactive[text] or {}
				end)
			end

			if FFlagExpChatMessagesStoreMemoryCleanup then
				dict4[text].bubbleMessages = createComputed(function(p)
					local messagesBySenderIdReactive = readMessagesBySenderIdReactive(p) -- inferred equivalent call
					local message = messagesBySenderIdReactive[text] or {}
					local result = readByMessageIdReactive(p) -- inferred equivalent call
					local mutedUserIds = getMutedUserIds(p)
					local result2 = {}
					for _, key in ipairs(message) do
						local entry = result[key]
						if entry then
							local has = entry.userId and Set.has(mutedUserIds, entry.userId) or false
							if entry.isVisibleInBubbleChat and not has then
								table.insert(result2, entry)
							end
						end
					end
					return result2
				end)
			else
				dict4[text].bubbleMessages = createComputed(function(p)
					local list = dict4[text].messages(p)
					local mutedUserIds = getMutedUserIds(p)
					local result = {}
					for _, item in ipairs(list) do
						local has = item.userId and Set.has(mutedUserIds, item.userId) or false
						if item.isVisibleInBubbleChat and not has then
							table.insert(result, item)
						end
					end
					return result
				end)
			end

			if not FFlagExpChatMessagesStoreMemoryCleanup then
				dict4[text].lastMessage = createComputed(function(p)
					local messages = dict4[text].messages(p)
					if #messages > 0 then
						return messages[#messages]
					end
					return nil
				end)
			end
		end
		return dict4[text]
	end

	local function getUserMessages(p: string)
		local userMessageCache = getUserMessageCache(p)
		return userMessageCache.messages
	end

	local function getUserBubbleMessages(p: string)
		local userMessageCache = getUserMessageCache(p)
		return userMessageCache.bubbleMessages
	end

	local function getUserLastMessage(p: string)
		local userMessageCache = getUserMessageCache(p)
		return userMessageCache.lastMessage
	end

	local function createMessagesArraySignal() -- 1 equivalent call inferred from this helper
		return createComputed(function(p)
			local result = readByMessageIdReactive(p) -- inferred equivalent call
			if not result then
				return {}
			end
			local result2 = {}
			for _, v in result do
				table.insert(result2, v)
			end
			return result2
		end)
	end

	local function addSystemMessage(p: string, p2: string, metadata: string?, callback, flag: boolean?, textChannel)
		local result = sanitizeForRichText(p)
		local text
		if GetFFlagExpChatSyntheticSystemMessageRichText() then
			text = generateRichSystemMessageTextFormat(
				result,
				if FFlagExpChatDictation then flag else nil,
				callback
			)
		else
			text = result
		end

		local messageId = HttpService:GenerateGUID(false)
		addMessage({ -- inferred equivalent call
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
			shouldOverrideBubbleChatSettings = false,

			textChannel = textChannel,
			bubbleChatMessageProperties = nil,
			chatWindowMessageProperties = nil,
			textChatMessageInstance = nil,
			partOrModel = nil,
			channelNameOverride = if textChannel == nil then p2 else nil,
			metadata = metadata,
		})
	end

	local function formatPrefixForUniverseChatTabs(p: string, p2: string?, data): string
		if not GetFFlagTextChatEnableUniverseChatTabs() or not p2 or #p == 0 then
			return p
		end

		local nameColor
		if data.TextSource then
			nameColor = computeNameColor(data.TextSource.Username)
		else
			nameColor = computeNameColor(if Players.LocalPlayer then Players.LocalPlayer.Name else "")
		end

		return `<font color="#{nameColor:ToHex()}">{p}</font>`
	end

	local function handleIncomingOrOutgoingMessage(
		data,
		flag: boolean,
		p: string?,
		isUniverseChat: boolean?,
		isHistorical: boolean?
	)
		local text, translation

		if FFlagEnableInExpChatRewrite then
			text, translation = getTextAndTranslation(data)
		else
			if getFFlagExpChatProtectedChatInternalAPIs() then
				text = data.TextInternal
			else
				text = data.Text
			end
			if getFFlagExpChatProtectedChatInternalAPIs() then
				translation = data.TranslationInternal
			else
				translation = data.Translation
			end
		end
		if
			isWhiteSpaceOnly(text)
			and data.Status ~= Enum.TextChatMessageStatus.Floodchecked
			and data.Status ~= Enum.TextChatMessageStatus.MessageTooLong
		then
			return
		end

		local userId
		if data.TextSource then
			userId = tostring(data.TextSource.UserId)
		elseif FFlagExpChatFixLocalUserVerifiedBadge and flag and Players.LocalPlayer then
			userId = tostring(Players.LocalPlayer.UserId)
		end

		if not readByMessageId() then -- inferred equivalent call
			return
		end

		local result = signal6(false)

		local flag3 = userId == nil
			or not (not result and (not FFlagExpChatPresetChatEnabled or (data.PresetId or "") == ""))
				and (
					data.Status == Enum.TextChatMessageStatus.Success
					or data.Status == Enum.TextChatMessageStatus.Sending
				)

		local has
		if userId and getMutedUserIds(false) then
			has = Set.has(getMutedUserIds(false), userId)
		else
			has = false
		end

		local isVisibleInChatWindow = flag3 and not has

		local isVisibleInBubbleChat = false
		local v

		if FFlagExpChatUseChatConfigStore then
			v = GetChatConfigurationStore(false).getIsBubbleChatEnabled(false)
		else
			local store = ExpChatShared.context and ExpChatShared.context.store
			if store then
				local state = store:getState()
				v = state.Messages.isBubbleChatEnabled
			else
				v = signal7(false)
			end
		end

		if
			v
			and isVisibleInChatWindow
			and (not FFlagEnableInExpChatSummaryOnLua or userId ~= nil)
			and (
				data.Status == Enum.TextChatMessageStatus.Success
				or data.Status == Enum.TextChatMessageStatus.Sending
			)
		then
			isVisibleInBubbleChat = true
		end

		if
			FFlagExpChatDisableUniverseBubbleChat
			and GetFFlagTextChatEnableUniverseChatTabs()
			and isUniverseChat == true
			and (not FFlagExpChatGlobalTabDefault or not isGlobalBubbleChatEnabled())
		then
			isVisibleInBubbleChat = false
		end

		if data.Status ~= Enum.TextChatMessageStatus.Success and data.Status ~= Enum.TextChatMessageStatus.Sending then
			isVisibleInChatWindow = false
			isVisibleInBubbleChat = false
		end

		if isHistorical then
			isVisibleInBubbleChat = false
		end

		if
			not isUniverseChat
			and p == nil
			and not shouldRenderTextChannelInDefaultWindow(data.TextChannel, getTextChannelDisplayMode())
		then
			isVisibleInChatWindow = false
		end

		local prefixText = formatPrefixForUniverseChatTabs(
			if getFFlagExpChatProtectedChatInternalAPIs() then data.PrefixTextInternal else data.PrefixText,
			p,
			data
		)

		local state = {
			userId = userId,
			prefixText = prefixText,
			text = text,
			translation = translation,
			useTranslation = getChatTranslationEnabled() and translation ~= nil,
			messageId = data.MessageId,
			status = data.Status,
			timestamp = data.Timestamp,
			shouldOverrideBubbleChatSettings = false,
			isVisibleInBubbleChat = isVisibleInBubbleChat,
			isVisibleInChatWindow = isVisibleInChatWindow,
			textChannel = data.TextChannel,
			bubbleChatMessageProperties = data.BubbleChatMessageProperties,
			chatWindowMessageProperties = data.ChatWindowMessageProperties,
			textChatMessageInstance = if getFFlagExpChatTelemetryEventTrigger() then data else nil,
			partOrModel = data.TextSource and data.TextSource.Parent or nil,
			wasRewritten = if FFlagEnableInExpChatRewrite then data.WasRewritten else nil,
			originalText = if FFlagEnableInExpChatRewrite then data.OriginalText else nil,
			isHistorical = isHistorical,
			channelNameOverride = if GetFFlagTextChatEnableUniverseChatTabs() and p then p else nil,

			chatActionType = if FFlagEnableInExpChatSummaryOnLua then data.ChatActionType else nil,
			isUniverseChat = isUniverseChat,
			presetId = if FFlagExpChatPresetChatEnabled then data.PresetId else nil,
			presetChatVersion = if FFlagExpChatPresetChatEnabled then data.PresetChatVersion else nil,
		}
		local result2 = readByMessageId() -- inferred equivalent call
		local v2 = result2 and result2[state.messageId] ~= nil

		if isHistorical and v2 then
			return
		end

		if FFlagExpChatMessageHistoryExperiment and isHistorical then
			ExpChatMessageHistoryExperimentation.logExposure(signal6(false))
		end

		if state.isVisibleInChatWindow or state.isVisibleInBubbleChat or v2 then
			addMessage(state) -- inferred equivalent call
		end

		if ExpChatPresetChatEmojiEffectExperimentation.isExperimentEnabled then
			logPresetChatEmojiEffectExposure(state)
		end
	end

	local function handleIncomingBubbleChatMessage(data)
		local state = {
			userId = data.bubbleChatMessageUserId,
			prefixText = "",
			text = data.message,
			translation = data.translation,
			useTranslation = getChatTranslationEnabled(),
			textChannel = nil,
			messageId = data.bubbleChatMessageId,
			status = Enum.TextChatMessageStatus.Success,
			timestamp = data.timestamp,
			partOrModel = data.partOrModel,
			shouldOverrideBubbleChatSettings = true,
			isVisibleInBubbleChat = true,
			isVisibleInChatWindow = false,
			bubbleChatMessageProperties = data.bubbleChatMessageProperties, chatWindowMessageProperties = nil,
		}
		addMessage(state) -- inferred equivalent call

		if ExpChatPresetChatEmojiEffectExperimentation.isExperimentEnabled then
			logPresetChatEmojiEffectExposure(state)
		end
	end

	local function handleHiddenMessageReceived(data)
		local result = string.len(if getFFlagExpChatProtectedChatInternalAPIs() then data.TextInternal else data.Text)

		local min = math.max(FIntExpChatRandomCharChangeLowerBound, -(result - 1))

		local randomValue = math.random(min, FIntExpChatRandomCharChangeUpperBound)
		local text = string.rep(Config.DOT_TEXT, result + randomValue)

		addMessage({ -- inferred equivalent call
			userId = nil,
			prefixText = Config.LOCK_EMOJI .. " :",
			text = text,
			textChannel = data.TextChannel,
			messageId = data.MessageId,
			status = data.Status,
			timestamp = data.Timestamp,
			isVisibleInBubbleChat = false,
			isVisibleInChatWindow = true,
			textChatMessageInstance = if getFFlagExpChatTelemetryEventTrigger() then data else nil,
			isHiddenMessage = true,
		})
	end

	local function handlePlayerRemoved(p: string)
		local text = tostring(p)

		maybeBatch(function() -- inferred equivalent call
			writeMessagesBySenderId(text) -- inferred equivalent call

			if FFlagExpChatMessagesStoreMemoryCleanup then
				dict4[text] = nil
			end

			fn5(function(p)
				if not p then
					return {}
				end

				local flag = not Set.has(p, text)

				local v = if FFlagExpChatMessagesStoreUseProxy then proxy2 else signal2(false)
				if #(v[text] or {}) == 0 and flag then
					return p
				end

				local result = signal8(false)
				if result[text] then
					local entry = result[text]

					fn7(function(p)
						return Dictionary.removeKey(p, entry)
					end)

					fn6(function(p)
						return Dictionary.removeKey(p, text)
					end)
				end

				return Set.subtract(p, text)
			end)
		end)
	end

	local function muteUser(p: string)
		fn5(function(p2)
			if not p2 then
				return {}
			end
			local result = Set.add(p2, p)
			return result
		end)
	end

	local function unmuteUser(p: string)
		fn5(function(p2)
			if not p2 then
				return {}
			end
			local subtract = Set.subtract(p2, p)
			return subtract
		end)
	end

	local function clearWindowMessages()
		maybeBatch(function() -- inferred equivalent call
			forEachByMessageId(function(_, p)
				return Dictionary.join(p, { isVisibleInChatWindow = false })
			end)

			fn3(function(_)
				return {}
			end)

			fn4(function(_)
				return {}
			end)

			if FFlagExpChatEnableV2ChatWindow then
				fn9(1)
				sum = 0
				sum2 = 0
				local list = signal11(false)
				for _, item in ipairs(list) do
					local entry = dict[item]
					if entry then
						entry.setter(nil)
					end
				end
			end
		end)
	end

	local function handleHiddenMessagesCleared()
		if not FFlagExpChatClearHiddenMessagesPostAgeCheck then
			return
		end

		forEachByMessageId(function(_, p)
			if p and p.isHiddenMessage then
				return Dictionary.join(p, { isVisibleInChatWindow = false })
			end
			return nil
		end)

		local function isNotHidden(key: string)
			local entry = readByMessageId()[key] -- inferred equivalent call
			return entry and not entry.isHiddenMessage
		end

		fn3(function(p)
			return List.filter(p, isNotHidden)
		end)

		fn4(function(p)
			return Dictionary.map(p, function(p)
				return List.filter(p, isNotHidden)
			end)
		end)
	end

	local function rebuildMessageWithTranslation(data, useTranslation: boolean)
		return {
			prefixText = data.prefixText,
			text = data.text,
			translation = data.translation,
			useTranslation = useTranslation,
			messageId = data.messageId,
			status = data.status,
			timestamp = data.timestamp,
			bubbleChatReceivedAtMillis =
				if isBorderlessBubbleChatEnabled() then data.bubbleChatReceivedAtMillis else nil,

			isVisibleInBubbleChat = data.isVisibleInBubbleChat,
			isVisibleInChatWindow = data.isVisibleInChatWindow,
			partOrModel = data.partOrModel,
			shouldOverrideBubbleChatSettings = data.shouldOverrideBubbleChatSettings,
			bubbleChatMessageProperties = data.bubbleChatMessageProperties,
			chatWindowMessageProperties = data.chatWindowMessageProperties,
			textChatMessageInstance =
				if getFFlagExpChatTelemetryEventTrigger() then data.textChatMessageInstance else nil,

			userId = data.userId,
			textChannel = data.textChannel,
			wasRewritten = if FFlagEnableInExpChatRewrite then data.wasRewritten else nil,
			originalText = if FFlagEnableInExpChatRewrite then data.originalText else nil,
			chatActionType = if FFlagEnableInExpChatSummaryOnLua then data.chatActionType else nil,
			presetId = if FFlagExpChatPresetChatEnabled then data.presetId else nil,
			presetChatVersion = if FFlagExpChatPresetChatEnabled then data.presetChatVersion else nil,

			isHistorical = if FFlagExpChatRenderHistoricalMessages then data.isHistorical else nil,
		}
	end

	local function toggleGlobalTranslation(useTranslation: boolean)
		maybeBatch(function() -- inferred equivalent call
			forEachByMessageId(function(_, data)
				return rebuildMessageWithTranslation(data, useTranslation)
			end)
		end)
	end

	local function toggleMessageTranslation(useTranslation: boolean, p: string)
		updateByMessageId(p, function(data) -- inferred equivalent call
			return rebuildMessageWithTranslation(data, useTranslation)
		end)
	end

	local function handleLegacyBubbleCreated(data)
		local timestamp = data.timestamp

		local timestamp2
		if timestamp then
			timestamp2 = DateTime.fromUnixTimestampMillis(timestamp)
		else
			timestamp2 = DateTime.now()
		end

		addMessage({ -- inferred equivalent call
			userId = data.userId,
			prefixText = "",
			text = data.text,
			messageId = data.id,
			status = Enum.TextChatMessageStatus.Success,
			timestamp = timestamp2,
			partOrModel = data.adornee,
			shouldOverrideBubbleChatSettings = true,
			isVisibleInBubbleChat = true,
			isVisibleInChatWindow = false,
			translation = nil,
			useTranslation = false,
			textChannel = nil,
			bubbleChatMessageProperties = nil,
			chatWindowMessageProperties = nil,
		})
	end

	local function handleLegacyBubbleTextUpdated(p: string, text: string)
		updateByMessageId(p, function(p) -- inferred equivalent call
			return Dictionary.join(p, { text = text })
		end)
	end

	local function registerMessageComponent(key: string)
		if not dict[key] then
			local signal, setter = createSignal(nil)
			dict[key] = {
				getter = signal,
				setter = setter,
			}

			local signal14, setter2 = createSignal(0)
			dict2[key] = {
				getter = signal14,
				setter = setter2,
			}

			fn8(function(p)
				return List.append(p, key)
			end)
		end

		return dict[key].getter
	end

	local function unregisterMessageComponent(key: string)
		local list = signal11(false)
		local foundIndex
		for i, item in ipairs(list) do
			if item == key then
				foundIndex = i
				break
			end
		end

		if dict[key] then
			dict[key] = nil
		end

		if dict2[key] then
			dict2[key] = nil
		end

		if foundIndex then
			maybeBatch(function() -- inferred equivalent call
				fn8(function(p)
					return List.filter(p, function(key2)
						return key2 ~= key
					end)
				end)

				local result = signal11(false)
				local result2 = signal12(false)

				if #result == 0 then
					fn9(1)
				elseif foundIndex < result2 then
					fn9(result2 - 1)
				elseif result2 > #result then
					fn9(1)
				end
			end)
		end
	end

	local function getMessageComponentSignal(key: string)
		local entry = dict[key]
		return if entry then entry.getter else nil
	end

	local function getLayoutOrderSignal(key: string)
		local entry = dict2[key]
		return if entry then entry.getter else nil
	end

	function updateNextMessageComponent(p: string)
		local keys = signal11(false)
		if #keys == 0 then
			return
		end

		local result = signal12(false)
		local key = keys[result]

		if not key then
			fn9(1)
			return
		end

		local entry = dict[key]
		if entry then
			entry.setter(p)
		end

		local v = if FFlagEnableInExpChatRewrite then 10 else 1
		local entry2 = dict2[key]
		if FFlagExpChatRenderHistoricalMessages and isHistoricalWindowMessage(p) then -- inferred equivalent call
			sum2 += v
			if entry2 then
				entry2.setter(sum2 + -1_000_000)
			end
		else
			sum += v
			if entry2 then
				entry2.setter(sum)
			end
		end

		local v2 = result % #keys + 1
		fn9(v2)
	end

	function repopulateMessageComponents()
		maybeBatch(function() -- inferred equivalent call
			local key = signal13(false)

			local list = if key then signal4(false)[key] or {} else signal3(false)

			fn9(1)
			sum = 0
			sum2 = 0

			for _, item in ipairs(list) do
				updateNextMessageComponent(item)
			end

			local keys = signal11(false)
			if #list < #keys then
				local start = signal12(false)
				for i = start, #keys do
					local key2 = keys[i]
					local entry = dict[key2]
					if entry then
						entry.setter(nil)
					end
				end
			end
		end)
	end

	return {
		getByMessageId = if FFlagExpChatMessagesStoreUseProxy then proxy else signal,
		getMessages = if FFlagExpChatMessagesStoreMemoryCleanup then nil else createMessagesArraySignal(), -- inferred equivalent call

		getMessagesBySenderId = if FFlagExpChatMessagesStoreUseProxy then proxy2 else signal2,

		getWindowMessagesInOrder = signal3,
		getWindowMessagesInOrderByTabId = signal4,
		getHistoricalWindowMessageCount = computed,
		getHistoricalWindowUnreadCount = computed2,
		getMutedUserIds = getMutedUserIds,
		getCanLocalUserChat = signal6,
		getIsBubbleChatEnabled = signal7,
		getMockUserIdToPartOrModel = signal8,
		getPartOrModelToMockUserId = signal9,
		getMessage = getMessage,
		getUserMessages = if FFlagExpChatMessagesStoreMemoryCleanup then nil else getUserMessages,
		getUserBubbleMessages = getUserBubbleMessages,
		getUserLastMessage = if FFlagExpChatMessagesStoreMemoryCleanup then nil else getUserLastMessage,

		registerMessageComponent = registerMessageComponent,
		unregisterMessageComponent = unregisterMessageComponent,
		repopulateMessageComponents = repopulateMessageComponents,
		getMessageComponentSignal = getMessageComponentSignal,
		getLayoutOrderSignal = getLayoutOrderSignal,
		updateNextMessageComponent = updateNextMessageComponent,
		getMessageComponentRingBuffer = signal11,
		getNextMessageComponentPointer = signal12,
		setActiveChannelFilter = setActiveChannelFilter,
		getActiveChannelFilter = signal13,
		setCanLocalUserChat = setCanLocalUserChat,
		muteUser = muteUser,
		unmuteUser = unmuteUser,
		handlePlayerRemoved = handlePlayerRemoved,
		clearWindowMessages = clearWindowMessages,
		toggleGlobalTranslation = toggleGlobalTranslation,
		toggleMessageTranslation = toggleMessageTranslation,
		handleIncomingOrOutgoingMessage = handleIncomingOrOutgoingMessage,
		batchWrites = batchWrites,
		handleIncomingBubbleChatMessage = handleIncomingBubbleChatMessage,
		handleLegacyBubbleCreated = handleLegacyBubbleCreated,
		handleLegacyBubbleTextUpdated = handleLegacyBubbleTextUpdated,
		handleHiddenMessageReceived = handleHiddenMessageReceived,
		handleHiddenMessagesCleared = handleHiddenMessagesCleared,
		addSystemMessage = addSystemMessage,
		getChannelTabsConfigurationEnabled = signal10,
		setChannelTabsConfigurationEnabled = setChannelTabsConfigurationEnabled,
	}
end

return createMessagesStore