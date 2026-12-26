local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)

local RoduxNetworking = require(script.Parent.RoduxNetworking)
local parent = AppChatNetworking.Parent
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

return RoduxNetworking.GET(script.Name, function(callback, cursor: string?)
	return callback(CHAT_PLATFORM_BASE_URL):path("v1"):path("get-user-conversations"):queryArgs({
		cursor = cursor,
		include_cards = if GetFFlagEnableSocialCards() then true else false,
		include_user_data = true,
		include_messages = true,
		check_for_group_up = if GetFFlagIsSquadEnabled() then true else false,
	})
end)