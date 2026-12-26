local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ConversationListTrailingItems = require(parent.AppChat.ConversationListTrailingItems)

local FriendRequestRowContainer = require(script.Parent.FriendRequestRow.FriendRequestRowContainer)
local InServerUserRowContainer = require(script.Parent.InServerUserRow.InServerUserRowContainer)
local SuggestedUserRowPlaceholder = require(script.Parent.SuggestedUserRowPlaceholder)

local function ImpressionRowObserver(p)
	local ref = React.useRef(p.onRowMounted)
	ref.current = p.onRowMounted

	React.useEffect(function()
		ref.current()
	end, {})

	return p.children
end

local function wrapWithImpressionObserver(children, onRowMounted)
	if onRowMounted == nil then
		return children
	end
	return React.createElement(ImpressionRowObserver, { onRowMounted = onRowMounted }, children)
end

local function renderSuggestedUser(props, onConversationActivated, onRowMounted)
	if props.kind == "suggestedUserPlaceholder" then
		return React.createElement(SuggestedUserRowPlaceholder)
	end
	if props.source == "friendRequest" then
		if props.request == nil then
			return nil
		end
		return wrapWithImpressionObserver(
			React.createElement(FriendRequestRowContainer, {
				request = props.request,
				onConversationActivated = onConversationActivated,
			}),
			onRowMounted
		)
	end
	return wrapWithImpressionObserver(
		React.createElement(InServerUserRowContainer, {
			userId = props.userId,
			onConversationActivated = onConversationActivated,
		}),
		onRowMounted
	)
end

return renderSuggestedUser