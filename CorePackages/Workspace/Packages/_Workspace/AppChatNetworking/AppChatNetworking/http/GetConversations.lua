local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default
local Object = require(parent.LuauPolyfill).Object
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local options = {
	include_participants = true,
	include_user_data = true,
	include_messages = true,
}

return function(callback, p: string, options2)
	callback = callback or default
	local result = Object.assign({}, options, options2 or {})

	local postBody = HttpService:JSONEncode({
		ids = { p },
		include_participants = result.include_participants,
		include_user_data = result.include_user_data,
		include_messages = result.include_messages,
		check_for_group_up = if FFlagAppChatEnableReactions then result.check_for_group_up else nil,

		include_cards = if GetFFlagEnableSocialCards() then true else false,
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/get-conversations`
	return callback(text, "POST", { postBody = postBody })
end