local HttpService = game:GetService("HttpService")
local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local Url = require(parent.Http).Url

game:DefineFastFlag("LuaAppExperienceJoinIdempotencyKey", false)

return function(
	callback,
	recipientUserId: string,
	placeId: string,
	trigger: string,
	inviteMessageId: string?,
	launchData: string?
)
	local postBody = HttpService:JSONEncode({
		recipientUserId = recipientUserId,
		inviteMessageId = inviteMessageId,
		placeId = placeId,
		launchData = launchData,
		trigger = trigger,
		idempotencyKey =
			if game:GetFastFlag("LuaAppExperienceJoinIdempotencyKey") then HttpService:GenerateGUID(false) else nil,
	})

	local text = string.format("%snotifications/v1/send-experience-invite", Url.APIS_URL)
	return callback(text, "POST", { postBody = postBody })
end