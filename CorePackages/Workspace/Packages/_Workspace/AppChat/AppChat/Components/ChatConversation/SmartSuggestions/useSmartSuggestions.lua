local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local OrderedMap = require(parent.AppCommonLib).OrderedMap
local useCanAccessParty = require(parent.Squads.useCanAccessParty)

local roactRodux = require(parent.RoactUtils).Hooks.RoactRodux
local useSelector = roactRodux.useSelector
local useStore = roactRodux.useStore

local Constants = require(AppChat.Components.EventReceivers.Constants)
local PlatformChatConversationTypes = require(AppChat.Components.EventReceivers.PlatformChatConversationTypes)

local useRealtimePlatformChatConversation = require(AppChat.Components.EventReceivers.useRealtimePlatformChatConversation)
local getDeepValue = require(AppChat.Utils.getDeepValue)
local MessageModel = require(AppChat.Models.MessageModel)
local Types = require(script.Parent.Types)
local SmartSuggestionActionHandler = require(script.Parent.SmartSuggestionActionHandler)
local fetchSmartSuggestions = require(script.Parent.fetchSmartSuggestions)
local useStartPartySuggestion = require(script.Parent.useStartPartySuggestion)

local createSmartSuggestionActionHandler = SmartSuggestionActionHandler.createSmartSuggestionActionHandler
local SuggestionType = Types.SuggestionType

local function getConversationMessages(p, p2: string?) -- 2 equivalent calls inferred from this helper
	if p2 == nil then
		return nil
	end

	local deepValue = getDeepValue(p, `ChatAppReducer.Conversations.{p2}`)
	if deepValue == nil or deepValue.messages == nil then
		return nil
	end

	return deepValue.messages
end

local function getLatestUserMessageId(p, userId: string?)
	local conversationMessages = getConversationMessages(p, userId) -- inferred equivalent call
	if conversationMessages == nil or conversationMessages.keys == nil or conversationMessages.values == nil then
		return nil
	end

	for i = OrderedMap.Length(conversationMessages), 1, -1 do
		local result = OrderedMap.GetByIndex(conversationMessages, i)
		if result and result.senderType == MessageModel.SenderTypes.User then
			return result.id
		end
	end

	return nil
end

local function isMessageCommitted(state, p: string, messageId: string): boolean -- 2 equivalent calls inferred from this helper
	local conversationMessages = getConversationMessages(state, p) -- inferred equivalent call
	return conversationMessages ~= nil
		and conversationMessages.values ~= nil
		and OrderedMap.Get(conversationMessages, messageId) ~= nil
end

local function useSmartSuggestions(p: string, sendMessage, sendGameLinkChatMessage)
	local canAccessParty = useCanAccessParty()
	local startPartySuggestion = useStartPartySuggestion(p, canAccessParty)
	local canStartParty = startPartySuggestion.canStartParty
	local startParty = startPartySuggestion.startParty
	local store = useStore()
	local callback = React.useCallback(function(p2)
		return getLatestUserMessageId(p2, p)
	end, { p })
	local previousNewestUserMessageId = useSelector(callback)
	local smartSuggestionActionHandler = React.useMemo(function()
		return createSmartSuggestionActionHandler({
			sendMessage = sendMessage,
			sendGameLinkChatMessage = sendGameLinkChatMessage,
			startParty = startParty,
		})
	end, { sendMessage, sendGameLinkChatMessage, startParty })

	local state, setState = React.useState({})
	local areSuggestionsDismissed, setAreSuggestionsDismissed = React.useState(false)
	local suggestions = React.useMemo(function()
		return Cryo.List.filter(state, function(p)
			return p.type ~= SuggestionType.StartParty or canStartParty
		end)
	end, { state, canStartParty })

	local ref = React.useRef({
		requestId = 0,
		pendingRealtimeNotification = nil,
		previousNewestUserMessageId = previousNewestUserMessageId,
		newestMessageConversationId = p,
	})

	local callback2 = React.useCallback(function()
		if p == nil then
			return
		end
		ref.current.requestId += 1
		local requestId = ref.current.requestId
		fetchSmartSuggestions(p)
			:andThen(function(p)
				if ref.current.requestId ~= requestId then
					return
				end
				setState(p)
				setAreSuggestionsDismissed(false)
			end)
			:catch(function() end)
	end, { p })

	React.useEffect(function()
		setState({})
		setAreSuggestionsDismissed(false)
		callback2()
		return function()
			ref.current.requestId += 1
			ref.current.pendingRealtimeNotification = nil
		end
	end, { p, callback2 })

	local callback3 = React.useCallback(
		function(data)
			if data.Type ~= Constants.PlatformChatConversation.Types.ConversationSuggestionsGenerated then
				return
			end
			if p == nil or data.ConversationId ~= p then
				return
			end

			local state = store:getState()
			local latestUserMessageId = getLatestUserMessageId(state, p)
			if data.MessageId ~= latestUserMessageId then
				if isMessageCommitted(state, p, data.MessageId) then -- inferred equivalent call
					return
				end
				ref.current.pendingRealtimeNotification = {
					conversationId = p,
					messageId = data.MessageId,
				}
				return
			end

			if
				ref.current.newestMessageConversationId ~= p
				or ref.current.previousNewestUserMessageId ~= data.MessageId
			then
				ref.current.pendingRealtimeNotification = {
					conversationId = p,
					messageId = data.MessageId,
				}
				return
			end
			callback2()
		end,
		{ p, store, callback2 }
	)
	useRealtimePlatformChatConversation(callback3, { callback3 })

	React.useEffect(function()
		local previousNewestUserMessageId2 = ref.current.previousNewestUserMessageId
		local newestMessageConversationId = ref.current.newestMessageConversationId
		ref.current.previousNewestUserMessageId = previousNewestUserMessageId
		ref.current.newestMessageConversationId = p

		if previousNewestUserMessageId2 == previousNewestUserMessageId then
			return
		end

		if newestMessageConversationId ~= p then
			return
		end

		ref.current.requestId += 1
		setState({})
		setAreSuggestionsDismissed(false)

		local pendingRealtimeNotification = ref.current.pendingRealtimeNotification
		if pendingRealtimeNotification == nil or pendingRealtimeNotification.conversationId ~= p then
			return
		end

		if pendingRealtimeNotification.messageId == previousNewestUserMessageId then
			ref.current.pendingRealtimeNotification = nil
			callback2()
		elseif isMessageCommitted(store:getState(), p, pendingRealtimeNotification.messageId) then -- inferred equivalent call
			ref.current.pendingRealtimeNotification = nil
		end
	end, { previousNewestUserMessageId, p, store, callback2 })

	local onActivated = React.useCallback(function(p2)
		setAreSuggestionsDismissed(true)

		local result = smartSuggestionActionHandler(p2, p)
		if typeof(result) == "table" and typeof(result.catch) == "function" then
			result:catch(function()
				setAreSuggestionsDismissed(false)
			end)
		end
	end, { smartSuggestionActionHandler, p })

	return {
		suggestions = suggestions,
		areSuggestionsDismissed = areSuggestionsDismissed,
		onActivated = onActivated,
	}
end

return useSmartSuggestions