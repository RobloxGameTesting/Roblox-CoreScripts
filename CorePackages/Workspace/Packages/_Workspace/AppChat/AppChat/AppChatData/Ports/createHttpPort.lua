local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Http = require(parent.Http)
local LuauPolyfill = require(parent.LuauPolyfill)

local function createHttpPort(callback)
	local http = AppChatNetworking.http

	local function requestFor(p: string) -- 10 equivalent calls inferred from this helper
		if callback == nil then
			return nil
		end
		return function(p2: string, p3: string, p4)
			return callback(p, p2, p3, p4)
		end
	end

	return {
		SendChatTextMessage = function(p, p2, p3)
			return http.SendChatTextMessage(requestFor("SendChatTextMessage"), p, p2, p3) -- inferred equivalent call
		end,
		GetConversationMessages = function(a, b)
			return http.GetConversationMessages(requestFor("GetConversationMessages"), a, b) -- inferred equivalent call
		end,
		GetUserConversations = function(p)
			return http.GetUserConversations(requestFor("GetUserConversations"), p) -- inferred equivalent call
		end,
		GetConversations = function(a, b)
			return http.GetConversations(requestFor("GetConversations"), a, b) -- inferred equivalent call
		end,
		SearchConversations = function(p, p2, p3)
			return http.SearchConversations(requestFor("SearchConversations"), p, p2, p3) -- inferred equivalent call
		end,
		CreateConversation = function(p, p2, p3)
			return http.CreateConversation(
				requestFor("CreateConversation"), -- inferred equivalent call
				p,
				p2,
				p3
			)
		end,
		MarkConversationRead = function(p)
			return http.MarkConversationRead(requestFor("MarkConversationRead"), p) -- inferred equivalent call
		end,
		ClearGlobalUnreadCount = function()
			return http.ClearGlobalUnreadCount(requestFor("ClearGlobalUnreadCount")) -- inferred equivalent call
		end,
		RecordModalSequenceResponse = function(p)
			return http.RecordModalSequenceResponse(requestFor("RecordModalSequenceResponse"), p) -- inferred equivalent call
		end,
		GetMetadata = function()
			return http.GetMetadata(requestFor("GetMetadata")) -- inferred equivalent call
		end,
	}
end

return createHttpPort