local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)

local RoduxNetworking = require(script.Parent.RoduxNetworking)
local parent = AppChatNetworking.Parent
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

return RoduxNetworking.POST(script.Name, function(callback, p: string)
	return callback(CHAT_PLATFORM_BASE_URL)
		:path("v1")
		:path("get-conversations")
		:body({
			ids = { p },
			include_cards = if GetFFlagEnableSocialCards() then true else false,
			include_participants = true,
			include_user_data = true,
			include_messages = true,
			check_for_group_up = if GetFFlagIsSquadEnabled() then true else false,
		}):setStatusIds({ p })
end)