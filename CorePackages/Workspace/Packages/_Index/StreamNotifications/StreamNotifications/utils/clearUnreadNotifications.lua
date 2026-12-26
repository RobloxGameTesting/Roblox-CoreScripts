local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local Promise = require(parent.Promise)

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.NOTIFICATION_URL,
	path = "v2/stream-notifications/clear-unread",
})

return function(callback)
	local result = urlBuilder()

	return callback(result, "POST", { postBody = "{}" }):andThen(function(p)
		if p.responseCode == 200 then
			return Promise.resolve()
		end
		return Promise.reject()
	end, function(err)
		return Promise.reject(err)
	end)
end