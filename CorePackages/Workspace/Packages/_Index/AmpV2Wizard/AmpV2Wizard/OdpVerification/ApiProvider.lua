local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Fetch = require(parent.Fetch)
local Promise = require(parent.Promise)

local Types = require(AmpV2Wizard.OdpVerification.Types)

local fetch = Fetch.fetch
local Response = Fetch.Response

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "age-verification-service/v1/age-verification/start-odp-verification",
})

local function startOdpVerification(p)
	return Promise.new(function(resolve, reject)
		local result = fetch(urlBuilder(), {
			method = "POST",
			body = HttpService:JSONEncode({
				sessionId = p.sessionId,
				verificationType = p.verificationType,
			}),
			headers = { ["Content-Type"] = "application/json" },
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result.ok then
			reject(`start-odp-verification failed with status: {result.status}`)
			return
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject("Failed to decode start-odp-verification response")
			return
		end

		resolve({
			sessionIdentifier = result2.sessionIdentifier,
			verificationLink = result2.verificationLink,
		})
	end)
end

return { startOdpVerification = startOdpVerification }