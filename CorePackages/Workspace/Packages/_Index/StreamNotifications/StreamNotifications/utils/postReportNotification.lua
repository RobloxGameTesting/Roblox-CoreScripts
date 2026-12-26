local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local Promise = require(parent.Promise)

local HttpService = game:GetService("HttpService")
local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "notifications/v1/report-notification",
})

return function(callback, notificationId)
	if notificationId == nil or notificationId == "" then
		return Promise.reject()
	end

	local result = urlBuilder()

	local value = { notificationId = notificationId }
	return callback(result, "POST", { postBody = HttpService:JSONEncode(value) }):andThen(function(p)
		if p.responseCode == 200 then
			return Promise.resolve()
		end
		return Promise.reject()
	end, function(_)
		return Promise.reject()
	end)
end