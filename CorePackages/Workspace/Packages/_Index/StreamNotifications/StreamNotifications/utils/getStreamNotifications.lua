local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local Promise = require(parent.Promise)

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.NOTIFICATION_URL,
	path = "v2/stream-notifications/get-recent",
	query = {
		maxRows = "{maxRows}",
		startIndex = "{startIndex}",
	},
})

return function(callback, maxRows: number?, startIndex: number?)
	maxRows = maxRows or 10
	startIndex = startIndex or 0

	local result = urlBuilder({
		maxRows = maxRows,
		startIndex = startIndex,
	})

	return callback(result, "GET"):andThen(function(p)
		local responseBody = p.responseBody or nil
		if p.responseCode == 200 and responseBody ~= nil then
			return Promise.resolve(responseBody)
		end
		return Promise.reject()
	end, function(err)
		return Promise.reject(err)
	end)
end