local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)
local IsChallengeHttpResponse = require(script.Parent.IsChallengeHttpResponse)
local InterceptChallenge = require(script.Parent.InterceptChallenge)
local ChallengeError = require(script.Parent.ChallengeError)
local ErrorKind = require(GenericChallenges.Types.ErrorKind)

local FFlagExternalIdentityAccessChallengeSupport = require(script.Parent.Flags.FFlagExternalIdentityAccessChallengeSupport)

local function markChallengeNotCompleted(p, p2) -- 2 equivalent calls inferred from this helper
	if not FFlagExternalIdentityAccessChallengeSupport then
		return p
	end
	local v = if ChallengeError.match(p2) then p2.kind else ErrorKind.Unknown
	local clone = table.clone(p)
	clone.challengeErrorKind = ErrorKind.toRawValue(v)
	return clone
end

return function(p, p2)
	local callback = p2 or InterceptChallenge

	local function request(p3, callback2)
		local flag = false
		local done = false
		local fn

		local function settle(flag2: boolean, p) -- 5 equivalent calls inferred from this helper
			if flag or done then
				return
			end
			done = true
			callback2(flag2, p)
		end

		local function retryWithChallengeHeaders(items)
			if flag then
				return Promise.reject()
			end
			return Promise.new(function(resolve)
				local clone = if p3.headers then table.clone(p3.headers) else {}
				for k, item in items do
					clone[k] = item
				end

				local clone2 = table.clone(p3)
				clone2.headers = clone
				fn = p.request(clone2, function(success, response)
					resolve({ success = success, response = response })
				end)
			end)
		end

		fn = p.request(p3, function(p, p4)
			fn = nil
			if flag then
				return
			end
			if not p then
				settle(p, p4) -- inferred equivalent call
				return
			end

			local headers = p4.headers
			if not headers or not IsChallengeHttpResponse(p4.statusCode, headers) then
				settle(p, p4) -- inferred equivalent call
				return
			end

			local success, result = pcall(callback, {
				rawResponseHeaders = headers,
				retryRequestCallback = retryWithChallengeHeaders,
			})
			if success then
				result:andThen(function(p)
					settle(p.success, p.response) -- inferred equivalent call
				end)
					:catch(function(err)
						settle(p, markChallengeNotCompleted(p4, err)) -- inferred equivalent call
					end)
			else
				settle(p, markChallengeNotCompleted(p4)) -- inferred equivalent call
			end
		end)

		return function()
			flag = true
			if fn ~= nil then
				fn()
				fn = nil
			end
		end
	end

	return { request = request }
end