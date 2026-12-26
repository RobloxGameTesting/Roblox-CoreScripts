local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local Promise = require(parent.Promise)
local Cryo = require(parent.Cryo)
local IsChallengeHttpResponse = require(script.Parent.IsChallengeHttpResponse)
local InterceptChallenge = require(script.Parent.InterceptChallenge)
local Http = require(parent.Http)

return function(callback, p)
	local fn = InterceptChallenge
	if p ~= nil then
		fn = p
	end
	return function(p: string, p2: string, p3)
		local v, v2 = callback(p, p2, p3)

		return v:andThen(function(p)
			return Promise.resolve(p)
		end)
			:catch(function(err)
				if
					err.StatusCode ~= nil
					and err.Headers ~= nil
					and IsChallengeHttpResponse(err.StatusCode, err.Headers)
				then
					local v = {
						retryRequestCallback = function(headers)
							return callback(p, p2, Cryo.Dictionary.join(p3, { headers = headers }))
						end,
						rawResponseHeaders = err.Headers,
					}

					return fn(v)
				end

				return Promise.reject(err)
			end), v2
	end
end