local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function pollAnalyticsOperation(data)
	local delay = data.delay or Promise.delay

	local function postQuery(n: number)
		local fetched = fetch({
			network = data.network,
			method = "POST",
			url = data.url,
			body = data.body,
			analyticsKey = data.analyticsKey,
			decode = function(p)
				return p and p.operation or {}
			end,
		})
		return asPromise(fetched):andThen(function(p)
			if p.done ~= true then
				if n >= 6 then
					return Promise.reject({ errorMessage = data.timeoutMessage })
				end
				return delay(2):andThen(function()
					return postQuery(n + 1)
				end)
			end

			if p.error ~= nil then
				return Promise.reject({
					responseCode = p.error.code,
					errorMessage = p.error.message,
				})
			end

			return Promise.resolve(data.mapResult(p))
		end)
	end

	return postQuery(1)
end

return pollAnalyticsOperation