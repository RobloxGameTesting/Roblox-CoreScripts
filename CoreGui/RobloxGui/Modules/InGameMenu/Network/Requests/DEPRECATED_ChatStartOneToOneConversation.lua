local HttpService = game:GetService("HttpService")

local parent = script.Parent.Parent.Parent
local Url = require(parent.Network.Url)

return function(callback, participantuserId, _)
	local postBody = HttpService:JSONEncode({ participantuserId = participantuserId })

	local text = string.format("%s/start-one-to-one-conversation", Url.CHAT_URL)

	return callback(text, "POST", { postBody = postBody })
end