local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Promise = require(parent.Promise)

local HttpRequest = {}
HttpRequest.__index = HttpRequest

function HttpRequest.new(http)
	local self = setmetatable({}, HttpRequest)
	self.http = http or game:GetService("HttpService")
	return self
end

function HttpRequest:get(url: string)
	return Promise.new(function(resolve, reject)
		local internal = self.http:RequestInternal({
			Url = url,
			Method = "GET",
			Headers = { Accept = "application/json" },
		})

		internal:Start(function(_, p)
			if p.StatusCode == 200 then
				resolve(self.http:JSONDecode(p.Body))
			else
				reject({
					status = p.StatusCode,
					body = p.Body,
				})
			end
		end)
	end)
end

function HttpRequest:post(url: string, value)
	return Promise.new(function(resolve, reject)
		local internal = self.http:RequestInternal({
			Url = url,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
			Body = self.http:JSONEncode(value),
		})

		internal:Start(function(_, p)
			if p.StatusCode == 200 then
				resolve(self.http:JSONDecode(p.Body))
			else
				reject({
					status = p.StatusCode,
					body = p.Body,
				})
			end
		end)
	end)
end

return HttpRequest