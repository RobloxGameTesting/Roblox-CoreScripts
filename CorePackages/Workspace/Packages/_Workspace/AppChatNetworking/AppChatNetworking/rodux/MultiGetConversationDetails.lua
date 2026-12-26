local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent
local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)

local RoduxNetworking = require(script.Parent.RoduxNetworking)

local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

return RoduxNetworking.POST(script.Name, function(callback, p)
	return callback(CHAT_PLATFORM_BASE_URL)
		:path("v1")
		:path("get-conversations")
		:body({
			ids = p,
			include_cards = if GetFFlagEnableSocialCards() then true else false,
			include_participants = true,
			include_user_data = true,
			include_messages = true,
			check_for_group_up = true,
		}):setStatusIds(p)
end)