local HttpService = game:GetService("HttpService")

local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

local function appendQueryArgs(text: string, items): string
	local texts = {}
	for k, item in items do
		if item ~= nil then
			table.insert(texts, `{HttpService:UrlEncode(k)}={HttpService:UrlEncode(tostring(item))}`)
		end
	end

	if #texts == 0 then
		return text
	end

	return `{text}?{table.concat(texts, "&")}`
end

return function(callback, kind: string?)
	callback = callback or default

	local items = {
		cursor = if kind ~= nil and kind ~= "" then kind else nil,
		include_cards = if GetFFlagEnableSocialCards() then true else false,
		include_user_data = true,
		check_for_group_up = if GetFFlagIsSquadEnabled() then true else false,
	}
	local result = appendQueryArgs(`{CHAT_PLATFORM_BASE_URL}/v1/get-user-conversations`, items)

	return callback(result, "GET")
end