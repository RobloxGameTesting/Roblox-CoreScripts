local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

return function(callback, p: string, kind: string?, flag: boolean?)
	callback = callback or default

	local text = `conversation_id={HttpService:UrlEncode(p)}`
	if kind ~= nil and kind ~= "" then
		text = `{text}&cursor={HttpService:UrlEncode(kind)}`
	end

	local text2 = GetFFlagEnableSocialCards() and "true" or "false"
	text = `{text}&include_cards={text2}`
	if FFlagAppChatRefreshHistoryOnPush and flag then
		text ..= "&include_reactions=true"
	end
	local text3 = `{CHAT_PLATFORM_BASE_URL}/v1/get-conversation-messages?{text}`
	return callback(text3, "GET")
end