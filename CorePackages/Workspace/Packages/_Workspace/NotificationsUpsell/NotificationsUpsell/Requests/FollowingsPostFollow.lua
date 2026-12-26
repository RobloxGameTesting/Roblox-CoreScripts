local parent = script.Parent.Parent.Parent
local Url = require(parent.Http).Url
local HttpService = game:GetService("HttpService")

local function FollowingsPostFollow(callback, value, value2)
	assert(type(value) == "string", "FollowingsPostFollow request expects userId to be a string")
	assert(type(value2) == "string", "FollowingsPostFollow request expects universeId to be a string")

	local text = string.format("%s/v1/users/%s/universes/%s", Url.FOLLOWINGS_URL, value, value2)

	return callback(text, "POST", { postBody = HttpService:JSONEncode({}) })
end

return FollowingsPostFollow