local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)

local function fetchSmartSuggestions(p: string)
	return AppChatNetworking.http.GetSuggestions(nil, p, Constants.SUGGESTION_TYPES, Constants.MAX_SUGGESTIONS)
		:andThen(function(p)
			local responseBody = p and p.responseBody
			return if responseBody then responseBody.suggestions or {} else {}
		end)
end

return fetchSmartSuggestions