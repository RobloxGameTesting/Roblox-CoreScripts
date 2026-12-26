local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)

local function toRejection(errorMessage) -- 2 equivalent calls inferred from this helper
	if typeof(errorMessage) == "table" and typeof(errorMessage.errorMessage) == "string" then
		return errorMessage
	end
	return { errorMessage = tostring(errorMessage) }
end

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function pollAnalyticsOperation(data)
	local delay = data.delay or Promise.delay

	return Promise.new(function(resolve, reject, onCancel)
		local flag = false
		local currentPromise
		local v

		onCancel(function()
			flag = true
			if currentPromise ~= nil then
				currentPromise:cancel()
			end
			if v ~= nil then
				v:cancel()
			end
		end)

		local function postQuery(n: number)
			if flag then
				return
			end
			local promise = asPromise(fetch({
				network = data.network,
				method = "POST",
				url = data.url,
				body = data.body,
				analyticsKey = data.analyticsKey,
				decode = function(p)
					return p and p.operation or {}
				end,
			}))
			currentPromise = promise
			promise:andThen(function(p)
				if flag then
					return
				end

				if p.done ~= true then
					if n >= 6 then
						reject({ errorMessage = data.timeoutMessage })
						return
					end
					local result = delay(2)
					v = result
					result:andThen(function()
						postQuery(n + 1)
					end)
					return
				end

				if p.error ~= nil then
					reject({
						responseCode = p.error.code,
						errorMessage = p.error.message or "analytics operation returned an error",
					})
					return
				end

				local success, result = pcall(data.mapResult, p)
				if success then
					resolve(result)
				else
					reject(toRejection(result)) -- inferred equivalent call
				end
			end, function(errorMessage)
				reject(toRejection(errorMessage)) -- inferred equivalent call
			end)
		end

		postQuery(1)
	end)
end

return pollAnalyticsOperation