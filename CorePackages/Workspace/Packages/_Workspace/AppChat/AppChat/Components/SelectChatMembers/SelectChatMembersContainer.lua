local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Constants = require(AppChat.Constants)
local ConversationChannels = require(AppChat.Models.ConversationChannels)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation

local useAppChatIsWideMode = require(AppChat.Hooks.useAppChatIsWideMode)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local isUserInConversation = require(script.Parent.Utils.isUserInConversation)
local searchFilterPredicate = require(script.Parent.Utils.searchFilterPredicate)
local sortComparator = require(script.Parent.Utils.sortComparator)

local useFetchPaginatedFriendIds = require(script.Parent.useFetchPaginatedFriendIds)
local SelectChatMembers = require(script.Parent.SelectChatMembers)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagFixPaginatedChatMembersCutoff = require(AppChat.Flags.FFlagFixPaginatedChatMembersCutoff)

local GetSelectedUsersStore = require(AppChat.Stores.GetSelectedUsersStore)

local v = {
	minSelections = 1,
	maxSelections = Constants.MIN_PARTICIPANT_COUNT,
	maxConversationSize = Constants.MAX_PARTICIPANT_COUNT,
	canOnlyCreateOneToOneChat = false,
	filterPredicate = searchFilterPredicate,
	sortComparator = sortComparator,
	conversation = { participants = {} },
	navigateToToast = function(_) end,
	selectedUsersChanged = function(_, _) end,
	isDebugEnabled = false,
}

function SelectChatMembersContainer(p)
	local union = Cryo.Dictionary.union(v, p)
	local selectedUsersStore = GetSelectedUsersStore(false)

	local screenProps
	if FFlagFixPaginatedChatMembersCutoff then
		local navigation = useNavigation()
		screenProps = navigation.getScreenProps("topBarHeight", 0)
	end

	React.useEffect(function()
		selectedUsersStore.setMaxSize(union.maxSelections)
		return function()
			selectedUsersStore.clearStore()
		end
	end, { union.maxSelections })

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local selectedUserIdsArray = selectedUsersStore.getSelectedUserIdsArray()
			local result = selectedUserIdsArray(p)

			local mapped = Cryo.List.map(result, function(id)
				return { id = id }
			end)

			union.selectedUsersChanged(mapped, union.minSelections)
		end)
		return function()
			effect()
		end
	end, { union.minSelections })

	local localization = useLocalization({
		systemButtonText = union.systemButtonText,
		pageHeaderText = union.pageHeaderText,
		searchFriendsText = "Feature.Chat.Label.SearchFriends",
		networkErrorText = "Feature.Chat.Response.NetworkError",
		tooManyFriendsText = {
			GetFFlagIsSquadEnabled() and "Feature.Chat.Message.AddFriendsPartyLimit"
				or "Feature.Chat.Message.AddFriendsLimit",

			friendNum = Constants.MAX_PARTICIPANT_COUNT,
			connectionsNum = Constants.MAX_PARTICIPANT_COUNT,
		},
		tooManyFriendsTextSingular = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.AddFriendsPartyLimitSingular"
			or "Feature.Chat.Message.GroupFriendLimitSingular",
	})

	local callback = React.useCallback(function()
		local toastTitle
		if union.canOnlyCreateOneToOneChat then
			toastTitle = localization.tooManyFriendsTextSingular
		else
			toastTitle = localization.tooManyFriendsText
		end
		union.navigateToToast({ toastProps = { toastContent = { toastTitle = toastTitle } } })
	end, { union.canOnlyCreateOneToOneChat, union.navigateToToast, localization })
	React.useEffect(function()
		local fn = selectedUsersStore.onMaxSizeExceeded(callback)
		return function()
			fn()
		end
	end, { callback })

	local fetchPaginatedFriendIds, fn, v2 = useFetchPaginatedFriendIds()

	local friendIds = React.useMemo(function()
		return Cryo.List.filter(fetchPaginatedFriendIds, function(fetchPaginatedFriendId)
			return not isUserInConversation(fetchPaginatedFriendId, union.conversation)
		end)
	end, { fetchPaginatedFriendIds, union.conversation })

	local fetchMoreFriends = React.useCallback(function()
		if fn and not v2 then
			fn()
		end
	end, { fn, v2 })

	local shouldShowSelectChatMembersBar = not union.canOnlyCreateOneToOneChat
	local isInExperience = useIsInExperience()
	local flag = not useAppChatIsWideMode(isInExperience)
	return React.createElement(View, {
		Size = UDim2.new(
			1,
			0,
			1,
			if flag then 0 else -(if FFlagFixPaginatedChatMembersCutoff then screenProps else 56)
		),
	}, {
		SelectMembers = React.createElement(SelectChatMembers, {
			friendIds = friendIds,
			fetchMoreFriends = fetchMoreFriends,
			searchFriendsText = localization.searchFriendsText,
			shouldShowSelectChatMembersBar = shouldShowSelectChatMembersBar,
			conversation = union.conversation,
			isDebugEnabled = union.isDebugEnabled,
		}),
	})
end

return React.memo(SelectChatMembersContainer)