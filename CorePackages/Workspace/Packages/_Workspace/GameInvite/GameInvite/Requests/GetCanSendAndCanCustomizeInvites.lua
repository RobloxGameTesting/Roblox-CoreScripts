local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local Url = require(parent.Http).Url

return function(callback, trigger, recipientUserId)
	local queryString = Url:makeQueryString({
		RecipientUserId = recipientUserId,
		Trigger = trigger,
		PlaceId = game.PlaceId,
	})

	local text = string.format("%snotifications/v1/can-prompt-experience-invite?%s", Url.APIS_URL, queryString)
	return callback(text, "GET")
end