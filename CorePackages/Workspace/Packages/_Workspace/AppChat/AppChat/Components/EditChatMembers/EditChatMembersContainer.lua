local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local SocialLibraries = require(AppChat.SocialLibraries)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Promise = require(parent.Promise)
local memo = React.memo
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useState = React.useState
local useRef = React.useRef

local AppChatNetworking = require(parent.AppChatNetworking)
local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local parseCreateConversationErrors = require(AppChat.Conversations.Thunks.parseCreateConversationErrors)
local expandToGroupConversation = require(AppChat.Conversations.Thunks.expandToGroupConversation)
local useAnalytics = require(AppChat.Analytics.useAnalytics)

local ResponseIndicator = SocialLibraries.Components.ResponseIndicator
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local SelectChatMembersContainer = require(AppChat.Components.SelectChatMembers.SelectChatMembersContainer)

local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)

local v = {
	systemButtonText = GetFFlagIsSquadEnabled() and "Feature.Chat.Action.Create"
		or "Feature.Chat.Action.StartChatWithFriends",

	pageHeaderText = GetFFlagIsSquadEnabled() and "Feature.Chat.Heading.PartyWithConnections"
		or "Feature.Chat.Heading.ChatWithConnections",
	minSelections = 1,
	maxSelections = 5,
	maxConversationSize = 5,
	topBarHeight = nil,
	conversation = nil,

	setSystemButtonActivated = function(_) end,
	setSystemButtonEnabled = function(_) end,
}

local function EditChatMembersContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local ref = useRef({})
	local ref2 = useRef(false)
	local state, setState = useState(false)
	local analytics = useAnalytics()

	local localUserId = useSelector(useCallback(function(p)
		return p.LocalUserId
	end, {}))

	local dispatch = useDispatch()

	local callback = useCallback(function(a, b)
		return dispatch(AppChatNetworking.rodux.AddUserToConversation.API(b, a))
	end, { dispatch })

	local callback2 = useCallback(function(p)
		return dispatch(createConversation("group", p, analytics, "userAddedParticipantToOneToOne"))
	end, { dispatch })

	local callback3 = useCallback(function(toastTitle)
		joined.navigateToToast({
			toastProps = {
				toastContent = { toastTitle = toastTitle },
			},
		})
	end, { joined.navigateToToast })

	local function selectedUsersChanged(list, p)
		ref.current = Cryo.List.map(list, function(item)
			return item.id
		end)

		local current = p <= #list
		if ref2.current ~= current then
			ref2.current = current
			joined.setSystemButtonEnabled(current)
		end
	end

	local function fn(data)
		if state then
			return Promise.resolve()
		end
		local id = joined.conversation.id
		local conversationType = joined.conversation.conversationType
		local function fn2(p) -- 1 equivalent call inferred from this helper
			local text
			if parseCreateConversationErrors(p) == "participant_chat_disabled" then
				text = data.invalidParticipantText
			else
				text = data.networkErrorText
			end

			callback3(text)
			setState(false)
		end

		setState(true)

		if conversationType == Conversation.Type.MULTI_USER_CONVERSATION then
			return callback(ref.current, id):andThen(function()
				joined.navigateToConversation(id)
			end, fn2)
		elseif conversationType == Conversation.Type.ONE_TO_ONE_CONVERSATION then
			if
				joined.conversation.hasGroupUp
				and joined.conversation.moderationType == ConversationChannels.ModerationType.TrustedComms
			then
				callback3(data.cannotExpandToGroupChatActivePartyText)
				setState(false)
				return Promise.reject(
					"Cannot expand to group chat while there is an active party if the chat has expanded chat features"
				)
			end

			local filtered = Cryo.List.filter(
				Cryo.List.join(ref.current, joined.conversation.participants),
				function(p)
					return p ~= localUserId
				end
			)

			if joined.conversation.source == "channels" or joined.conversation.source == "chat" then
				return dispatch(expandToGroupConversation(id, filtered, analytics)):andThen(function(p)
					joined.navigateToConversation(p.id)
				end, fn2)
			end
			return callback2(filtered):andThen(function(p)
				joined.navigateToConversation(p.id)
			end, fn2)
		end

		fn2({ Body = "conversationType not supported", StatusCode = 400 }) -- inferred equivalent call
		return Promise.reject(string.format("conversationType not supported: %q", tostring(conversationType)))
	end

	local systemButtonActivated = useCallback(fn, {
		dispatch,
		state,
		setState,
		ref,
		joined.navigateToConversation,
		joined.conversation.id,
		joined.conversation.conversationType,
		joined.conversation.participants,
		joined.conversation.source,
		callback3,
		analytics,
	})

	useEffect(function()
		joined.setSystemButtonActivated(systemButtonActivated)
	end, { joined.setSystemButtonActivated, systemButtonActivated })

	return React.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Active = true,
		AutoButtonColor = false,
	}, {
		responseIndicator = state and React.createElement(ResponseIndicator, {
			soakAreaColor3 = Color3.fromRGB(25, 25, 25),
			soakAreaTransparency = 0.8,
		}),
		selectChatMembers = React.createElement(
			SelectChatMembersContainer,
			Cryo.Dictionary.join(joined, {
				maxSelections = joined.maxSelections - #joined.conversation.participants + 1,
				selectedUsersChanged = selectedUsersChanged,
				localUserId = localUserId,
			})
		),
	})
end

return memo(EditChatMembersContainer)