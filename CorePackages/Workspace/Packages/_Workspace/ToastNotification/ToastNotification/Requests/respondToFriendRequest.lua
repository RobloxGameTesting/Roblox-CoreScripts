local ToastNotification = script:FindFirstAncestor("ToastNotification")
local parent = ToastNotification.Parent

local HttpService = game:GetService("HttpService")

local HttpRequest = require(parent.HttpRequest)
local Url = require(parent.Http).Url

return function(p, flag: boolean)
	local config = HttpRequest.config({
		requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
		maxRetryCount = 0,
	})
	local text = flag and "accept" or "decline"
	local text2 = string.format("%s/users/%s/%s-friend-request", Url.FRIEND_URL, tostring(p), text)
	return config(text2, "POST", { postBody = HttpService:JSONEncode({}) })
end