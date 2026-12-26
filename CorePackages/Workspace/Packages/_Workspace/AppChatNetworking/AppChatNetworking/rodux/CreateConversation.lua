local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)

local RoduxNetworking = require(script.Parent.RoduxNetworking)

local SharedTypes = require(AppChatNetworking.responses.SharedTypes)

return RoduxNetworking.POST(script.Name, function(callback, kind, statusIds, name: string?)
	local mapped = LuauPolyfill.Array.map(statusIds, function(statusId)
		return tonumber(statusId)
	end)

	return callback(CHAT_PLATFORM_BASE_URL)
		:path("v1")
		:path("create-conversations")
		:body({
			conversations = {
				{
					type = kind,
					name = name,
					participant_user_ids = mapped,
				},
			},
		}):setStatusIds(statusIds)
end)