local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)

local SocialLibraries = require(AppChat.SocialLibraries)

local ResponseIndicator = SocialLibraries.Components.ResponseIndicator

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local Promise = require(parent.Promise)
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useIsGroupChatEnabled = require(AppChat.Hooks.useIsGroupChatEnabled)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local useState = React.useState
local useRef = React.useRef
local AppNavBar = require(parent.AppNavBar)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local parseCreateConversationErrors = require(AppChat.Conversations.Thunks.parseCreateConversationErrors)
local SelectChatMembersContainer = require(AppChat.Components.SelectChatMembers.SelectChatMembersContainer)

local EventNames = require(AppChat.Analytics.EventNames)
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local CreateConversationError = require(AppChat.Analytics.Enums.CreateConversationError)
local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagAppIaScrollAwayFixSocial = SharedFlags.FFlagAppIaScrollAwayFixSocial
local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled
local FFlagFixPaginatedChatMembersCutoff = require(AppChat.Flags.FFlagFixPaginatedChatMembersCutoff)

local v = {
	systemButtonText = GetFFlagIsSquadEnabled() and "Feature.Chat.Action.Create"
		or "Feature.Chat.Action.StartChatWithFriends",

	pageHeaderText = if GetFFlagIsSquadEnabled()
		then UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() and "Feature.Chat.Title.NewChat" or "Feature.Chat.Heading.PartyWithFriends"
		else "Feature.Chat.Heading.ChatWithConnections",
	topBarHeight = nil,
	minSelections = 1,
	maxSelections = 5,
	maxConversationSize = 5,

	conversation = Conversation.empty(),

	setSystemButtonActivated = function(_) end,
	setSystemButtonEnabled = function(_) end,
}

function CreateNewChatContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local ref = useRef({})
	local ref2 = useRef(false)
	local state, setState = useState(false)

	local isInExperience
	if FFlagAppIaScrollAway and not FFlagAppIaScrollAwayFixSocial then
		isInExperience = useIsInExperience()
	end

	local maxSelections = joined.maxSelections
	local maxConversationSize = joined.maxConversationSize
	local canOnlyCreateOneToOneChat = false
	local isGroupChatEnabled = useIsGroupChatEnabled()
	if not isGroupChatEnabled then
		maxSelections = 1
		maxConversationSize = 1
		canOnlyCreateOneToOneChat = true
	end

	local dispatch = useDispatch()

	local callback = useCallback(function(toastTitle)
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

	local analytics = useAnalytics()

	local function fn(p)
		if state or not ref.current then
			return Promise.resolve()
		end

		setState(true)

		local text = #ref.current == 1 and "one_to_one" or "group"

		return dispatch(
			createConversation(
				text,
				ref.current,
				analytics,
				"userCreatedNewConversation"
			)
		)
			:andThen(function(p)
				joined.navigateToConversation(p.id)
			end)
			:catch(function(err)
				local text
				if parseCreateConversationErrors(err) == "participant_chat_disabled" then
					text = p.invalidParticipantText
				else
					text = p.networkErrorText
				end

				callback(text)
				setState(false)

				if analytics then
					analytics.fireAnalyticsEvent(EventNames.NewConversationCreated, {
						createConversationResult = CreateConversationError.FetchConversationError,
					})
				end
			end)
	end

	local systemButtonActivated = useCallback(fn, {
		dispatch,
		state,
		setState,
		ref,
		joined.navigateToConversation,
		callback,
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
		Selectable = if FFlagFixPaginatedChatMembersCutoff then false else nil,
	}, {
		UIPadding = if FFlagAppIaScrollAway and not FFlagAppIaScrollAwayFixSocial and not isInExperience and AppNavBar.getScrollAwayEnabled() and joined.topBarHeight ~= nil
			then React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, joined.topBarHeight),
			})
			else nil,

		responseIndicator = state and React.createElement(ResponseIndicator, {
			soakAreaColor3 = Color3.fromRGB(25, 25, 25),
			soakAreaTransparency = 0.8,
		}),

		selectChatMembers = React.createElement(
			SelectChatMembersContainer,
			Cryo.Dictionary.join(joined, {
				selectedUsersChanged = selectedUsersChanged,
				maxSelections = maxSelections,
				maxConversationSize = maxConversationSize,
				canOnlyCreateOneToOneChat = canOnlyCreateOneToOneChat,
			})
		),
	})
end

return memo(CreateNewChatContainer)