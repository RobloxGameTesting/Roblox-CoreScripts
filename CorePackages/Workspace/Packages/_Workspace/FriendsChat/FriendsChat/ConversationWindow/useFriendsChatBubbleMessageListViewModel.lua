local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MessageList = require(parent.ChatUIPrimitives.MessageList)
local ExpChatShared = require(parent.ExpChatShared)
local GetConversationStore = require(parent.AppChat.GetConversationStore)
local GetConversationMessageListStore = require(parent.AppChat.GetConversationMessageListStore)
local fetchOlderMessages = require(parent.AppChat.fetchOlderMessages)
local useChatPlatform = require(parent.ExpChatIntegration.useChatPlatform)

local FFlagFriendsChatPaginateOlderMessages = require(FriendsChat.Flags.FFlagFriendsChatPaginateOlderMessages)
local FIntFriendsChatBubbleMaxMessages = require(FriendsChat.Flags.FIntFriendsChatBubbleMaxMessages)

local useConversationEnvelopes = require(script.Parent.Parent.Message.BubbleEnvelopes.useConversationEnvelopes)
local getLocalUserId = require(script.Parent.Parent.Utils.getLocalUserId)
local useChatWindowReport = require(script.Parent.Parent.Utils.useChatWindowReport)
local useLocalize = require(script.Parent.Parent.Utils.useLocalize)
local FriendsChatBubbleMessageListView = require(script.Parent.FriendsChatBubbleMessageListView)
local FriendsChatOsaSystemMessage = require(script.Parent.FriendsChatOsaSystemMessage)
local getOsaParticipantUserId = require(script.Parent.getOsaParticipantUserId)

local binding = React.createBinding(0)

local result = ExpChatShared.Logger:new(script.Name)

local function isSameOsaState(a, b): boolean
	return a.hasRecord == b.hasRecord and a.osaUserId == b.osaUserId and a.hasOlderPage == b.hasOlderPage
end

local function isBelowHideThreshold(x: number): boolean
	return x < ExpChatShared.Config.ChatWindowMessageHideRootFadeThreshold
end

local function getTopFadeSequence(list): NumberSequence
	local item, item2 = list[1], list[2]
	if item2 <= 0 or item2 >= item then
		return NumberSequence.new(0)
	end
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(item2 / item, 0),
		NumberSequenceKeypoint.new(1, 0),
	})
end

local function useFriendsChatBubbleMessageListViewModel(data)
	local localize = useLocalize()
	local state, setState = React.useBinding(0)

	local onMaskAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	local ref = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current
		if current then
			onMaskAbsoluteSizeChanged(current)
		end
	end, { onMaskAbsoluteSizeChanged })

	local state2, setState2 = React.useBinding(0)
	local onCanvasPositionChanged = React.useCallback(function(vector2: Vector2)
		local y = math.clamp(vector2.Y, 0, 16)
		if y ~= state2:getValue() then
			setState2(y)
		end
	end, { state2, setState2 })

	local topFade = React.useMemo(function()
		return React.joinBindings({ state, state2 }):map(getTopFadeSequence)
	end, { state, state2 })

	local conversationId = data.conversationId
	local conversationEnvelopes = useConversationEnvelopes({
		conversationId = conversationId,
		shouldReadMessages = data.hasConversationId,
	})

	local conversationId2 = if FFlagFriendsChatPaginateOlderMessages and FIntFriendsChatBubbleMaxMessages == 0 and data.isRealConversation
		then conversationId
		else nil

	local flag = conversationId2 ~= nil
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local conversation = GetConversationStore(p).getConversation(conversationId, p)

			local metadata = if flag then GetConversationMessageListStore(p).getMetadata(conversationId, p) else nil

			return {
				hasRecord = conversation ~= nil,
				osaUserId = getOsaParticipantUserId(conversation),
				hasOlderPage = metadata ~= nil and metadata.nextPageCursor ~= nil and not metadata.fetchedOldest,
			}
		end, isSameOsaState)
	end, { conversationId, flag })
	local signalState = SignalsReact.useSignalState(computed)
	local osaUserId = signalState.osaUserId

	local initialScrollPosition = osaUserId ~= nil and data.shouldOpenToOsaSystemMessage and "start" or "end"

	local isEnd = (not data.isRealConversation or signalState.hasRecord)
		and (initialScrollPosition == "end" or data.hasLoadedNewestPage)

	local v = data.shouldOpenToOsaSystemMessage
	if FFlagFriendsChatPaginateOlderMessages then
		local ref2 = React.useRef(nil)
		if isEnd and (ref2.current == nil or ref2.current.conversationId ~= conversationId) then
			ref2.current = {
				conversationId = conversationId,
				atDisclosure = data.shouldOpenToOsaSystemMessage,
			}
		end
		local current = ref2.current
		if current ~= nil and current.conversationId == conversationId then
			v = current.atDisclosure
		end
	end

	local v2 = not flag or data.hasLoadedNewestPage and (v or not signalState.hasOlderPage)
	local userId = if v2 then osaUserId else nil
	local chatWindowSettings = data.chatWindowSettings
	local isSpatialUIEnabled = data.isSpatialUIEnabled

	local header = React.useMemo(function()
		if userId == nil then
			return nil
		end

		return React.createElement(FriendsChatOsaSystemMessage, {
			conversationId = conversationId,
			userId = userId,
			chatWindowSettings = chatWindowSettings,
			isSpatialUIEnabled = isSpatialUIEnabled,
			localize = localize,
		})
	end, { conversationId, userId, chatWindowSettings, isSpatialUIEnabled, localize })

	local getTransparencyStore = useChatPlatform().getTransparencyStore
	local onUserScrollInput = React.useCallback(function()
		getTransparencyStore(false).resetAllTransparency()
	end, { getTransparencyStore })

	local localUserId = getLocalUserId()
	local messageListProps = React.useMemo(
		function()
			local onNearOldestMessage
			if conversationId2 ~= nil then
				local conversationId = conversationId2
				onNearOldestMessage = function()
					fetchOlderMessages(conversationId):catch(function(err)
						result:warning(`Failed to fetch older messages for {conversationId}: {tostring(err)}`)
					end)
				end
			end
			return {
				displayMode = "bubble",
				getMessageEnvelopes = conversationEnvelopes.getEnvelopes,
				maxGroupGapMs = 300_000,
				observingUserId = if localUserId then tostring(localUserId) else nil,
				header = header,
				initialScrollPosition = initialScrollPosition,
				onUserScrollInput = onUserScrollInput,
				onCanvasPositionChanged = onCanvasPositionChanged,
				onNearOldestMessage = onNearOldestMessage,
			}
		end,
		{
			conversationEnvelopes,
			localUserId,
			header,
			initialScrollPosition,
			onUserScrollInput,
			onCanvasPositionChanged,
			conversationId2,
		}
	)

	local textTransparency = data.textTransparency or binding
	local messagesVisible = React.useMemo(function()
		return textTransparency:map(isBelowHideThreshold)
	end, { textTransparency })

	local onSlotAbsoluteSizeChanged = useChatWindowReport(data.onAbsoluteSizeChanged)
	local onSlotAbsolutePositionChanged = useChatWindowReport(data.onAbsolutePositionChanged)

	return {
		layoutOrder = data.layoutOrder,
		conversationId = conversationId,
		isReady = isEnd,
		topInset = data.topInset,
		textTransparency = textTransparency,
		messagesVisible = messagesVisible,
		topFade = topFade,
		maskRef = ref,
		onMaskAbsoluteSizeChanged = onMaskAbsoluteSizeChanged,
		onSlotAbsoluteSizeChanged = onSlotAbsoluteSizeChanged,
		onSlotAbsolutePositionChanged = onSlotAbsolutePositionChanged,
		onHovered = data.onHovered,
		onUnhovered = data.onUnhovered,
		messageListProps = messageListProps,
	}
end

return useFriendsChatBubbleMessageListViewModel