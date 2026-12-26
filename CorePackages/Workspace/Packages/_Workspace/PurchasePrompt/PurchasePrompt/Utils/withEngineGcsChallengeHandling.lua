local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)
local GenericChallenges = require(parent.GenericChallenges)
local Middleware = GenericChallenges.Middleware
local ChallengeRequestWrapper = Middleware.ChallengeRequestWrapper
local ChallengeError = Middleware.ChallengeError
local ErrorKind = GenericChallenges.Types.ErrorKind

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local PurchasePromptPromise = require(PurchasePrompt.Promise)
local reportEngineGcsChallenge = require(PurchasePrompt.Telemetry.reportEngineGcsChallenge)

local function withEngineGcsChallengeHandling(options, callback, p)
	local function requestPurchase(_: string, _: string, p)
		local headers = p and p.headers
		if headers then
			reportEngineGcsChallenge("Solved", headers["rblx-challenge-type"])
		end

		local joined = Cryo.Dictionary.join(options or {}, {
			ReturnGcsChallenge = true,
			GcsChallengeHeaders = headers,
		})

		local promise = Promise.new(function(resolve, reject)
			task.spawn(function()
				local success, result = pcall(callback, joined)
				if not success then
					reject(result)
				elseif type(result) == "table" and result.gcsChallenge ~= nil then
					local gcsChallengeHeaders = result.gcsChallenge.Headers
					reportEngineGcsChallenge(
						headers and "ChallengedAgain" or "Shown",
						gcsChallengeHeaders and gcsChallengeHeaders["rblx-challenge-type"]
					)
					reject(result.gcsChallenge)
				else
					resolve(result)
				end
			end)
		end)

		return promise
	end

	local challengeRequestWrapper = ChallengeRequestWrapper(requestPurchase, p)
	return PurchasePromptPromise.new(function(resolve, reject)
		challengeRequestWrapper("", "POST", {}):andThen(resolve, function(err)
			if not ChallengeError.match(err) then
				reject(err)
				return
			end

			local flag = err.kind == ErrorKind.Invalidated and not (err.data and err.data.errorCode)
			reportEngineGcsChallenge(flag and "Cancelled" or "Failed", err.data and err.data.challengeType)
			reject(if flag then PurchaseError.ChallengeCancelled else err)
		end)
	end)
end

return withEngineGcsChallengeHandling