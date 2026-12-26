local HttpService = game:GetService("HttpService")

local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

return function(callback, query: string, kind: string?, limit: number?, placement: string?)
	callback = callback or default

	local postBody = HttpService:JSONEncode({
		query = query,
		limit = limit,
		cursor = if kind ~= nil and kind ~= "" then kind else nil,
		placement = placement,
		include_user_data = true,
		include_participants = true,
		include_messages = true,
		include_cards = if GetFFlagEnableSocialCards() then true else false,
		check_for_group_up = if GetFFlagIsSquadEnabled() then true else false,
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/search-conversations`

	return callback(text, "POST", { postBody = postBody })
end