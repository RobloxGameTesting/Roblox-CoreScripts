local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local ChatLandingTelemetryLayer = require(parent.AppChat.ChatLandingTelemetryLayer)
local ChatLandingTelemetryState = require(parent.AppChat.ChatLandingTelemetryState)
local useGetAndSetRef = require(parent.AppChat.useGetAndSetRef)

local function FriendsChatLandingTelemetryProviders(props)
	local get, set = useGetAndSetRef({})
	local value = React.useCallback(function()
		local result = get()
		return {
			chatLandingListCount = result.chatLandingListCount,
			pendingConversationCount = result.pendingConversationCount,
			unfilteredConversationCount = result.unfilteredConversationCount,
			searchSessionId = result.searchSessionId,
			activeFilters = result.activeFilters,
		}
	end, { get })

	return React.createElement(ChatLandingTelemetryState.Provider, {
		value = {
			get = get,
			set = set,
		},
	}, {
		Layer = React.createElement(ChatLandingTelemetryLayer.Provider, { value = value }, props.children),
	})
end

return FriendsChatLandingTelemetryProviders