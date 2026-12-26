local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FriendsRequests = require(parent.DataHydration.FriendsRequests)
local React = require(parent.React)

local ConversationListItemKind = require(script.Parent.ConversationListItemKind)

local function sectionHeader(p: string, text: string)
	return {
		id = "trailing:" .. p,
		kind = ConversationListItemKind.SectionHeader,
		text = text,
	}
end

local function statusText(p: string, text: string)
	return {
		id = "trailing:" .. p,
		kind = ConversationListItemKind.StatusText,
		text = text,
	}
end

local function suggestedUser(data)
	return {
		id = `trailing:suggestedUser:{data.userId}`,
		kind = ConversationListItemKind.SuggestedUser,
		userId = data.userId,
		source = data.source,
		request = data.request,
	}
end

local function suggestedUserPlaceholder(p: number)
	return {
		id = `trailing:suggestedUserPlaceholder:{p}`,
		kind = ConversationListItemKind.SuggestedUserPlaceholder,
	}
end

return table.freeze({
	sectionHeader = sectionHeader,
	statusText = statusText,
	suggestedUser = suggestedUser,
	suggestedUserPlaceholder = suggestedUserPlaceholder,
})