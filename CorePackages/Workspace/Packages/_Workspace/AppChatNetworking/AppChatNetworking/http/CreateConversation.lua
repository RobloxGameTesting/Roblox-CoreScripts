local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local default = require(AppChatNetworking.url.HttpRequest).default
local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)

return function(callback, kind: string, p, name: string?)
	callback = callback or default
	local mapped = LuauPolyfill.Array.map(p, function(p)
		return tonumber(p)
	end)

	local postBody = HttpService:JSONEncode({
		conversations = {
			{
				type = kind,
				name = name,
				participant_user_ids = mapped,
			},
		},
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/create-conversations`
	return callback(text, "POST", { postBody = postBody })
end