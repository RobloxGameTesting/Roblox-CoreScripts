local AppStoreAgeSignalsManager = script:FindFirstAncestor("AppStoreAgeSignalsManager")
local parent = AppStoreAgeSignalsManager.Parent

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Fetch = require(parent.Fetch)
local Promise = require(parent.Promise)
local fetch = Fetch.fetch
local Response = Fetch.Response

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "app-signals-service/v1/app-signals/get-eligibility",
	query = { signalSource = "{signalSource}" },
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "app-signals-service/v1/app-signals/store-result",
})

local function checkEligibility()
	local fetch2 = fetch
	local name = UserInputService:GetPlatform().Name
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({ signalSource = name })
		local result2 = fetch2(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(string.format("Eligibility check failed with HTTP status: %d", result2.status))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject("Failed to decode eligibility response as JSON")
			return
		end

		resolve({
			eligible = result3.eligible,
			signalSource = name,
		})
	end)
end

local function publishResult(signalSource: string, encodedSignals: string, resultType: string)
	local fetch2 = fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder2()
		local result2 = fetch2(result, {
			method = "POST",
			body = HttpService:JSONEncode({
				signalSource = signalSource,
				encodedSignals = encodedSignals,
				resultType = resultType,
			}),
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(string.format("Publish result failed with HTTP status: %d", result2.status))
			return
		end

		resolve()
	end)
end

return {
	checkEligibility = checkEligibility,
	publishResult = publishResult,
}