local IdentityVerification = script:FindFirstAncestor("IdentityVerification")
local parent = IdentityVerification.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Fetch = require(parent.Fetch)
local Promise = require(parent.Promise)
local fetch = Fetch.fetch
local Response = Fetch.Response

local Cryo = require(parent.Cryo)

local UniversalFeatureRestrictions = require(parent.UniversalFeatureRestrictions)
local showFeatureRestriction = UniversalFeatureRestrictions.showFeatureRestriction
local AbuseVector = UniversalFeatureRestrictions.AbuseVector

local buildAgeVerificationFeatureRestrictionOverrides = require(IdentityVerification.Utils.buildAgeVerificationFeatureRestrictionOverrides)

local FFlagEnableFeatureRestrictionOnAgeVerificationAttempt = require(IdentityVerification.Flags.FFlagEnableFeatureRestrictionOnAgeVerificationAttempt)

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "age-verification-service/v1/persona-id-verification/verified-status",
	query = { token = "{token}" },
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "age-verification-service/v1/persona-id-verification/start-verification",
})

local urlBuilder3 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "age-verification-service/v1/persona-id-verification/start-liveness-verification",
})

local result = urlBuilder3()

local function getHttpStatusFromWrappedNetworkingError(data) -- 1 equivalent call inferred from this helper
	if type(data) == "table" then
		return data.StatusCode or data.responseCode or data.status or data.statusCode
	end

	return nil
end

local function maybeShowAgeVerificationFeatureRestriction(status: number?) -- 2 equivalent calls inferred from this helper
	if not FFlagEnableFeatureRestrictionOnAgeVerificationAttempt or status ~= 403 then
		return
	end

	showFeatureRestriction(AbuseVector.AgeVerification, buildAgeVerificationFeatureRestrictionOverrides())
end

local function getVerifiedStatus(token)
	local fetch2 = fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({ token = token })
		local result2 = fetch2(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(
				string.format("Got verified-status verification HTTP Response: %d", result2.status)
			)
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject("Failed to decode HTTP response as JSON for get IDV Verification status")
			return
		end

		resolve({
			isPending = result3.isPending,
			sessionStatus = result3.sessionStatus,
			sessionErrorCode = result3.sessionErrorCode,
			isVerified = result3.isVerified,
			ageEstimationNextStep = result3.ageEstimationNextStep,
		})
	end)
end

local function startVerificationWithWrappedNetworking(callback, options)
	return Promise.new(function(resolve, reject)
		local result = urlBuilder2()

		local joined = Cryo.Dictionary.join({ generatedLink = true }, options or {})

		callback(result, "POST", { postBody = HttpService:JSONEncode(joined) }):catch(function(data)
			maybeShowAgeVerificationFeatureRestriction(getHttpStatusFromWrappedNetworkingError(data)) -- inferred equivalent call

			reject("Got error on start-verificatin")
		end)
			:andThen(function(list)
				if not list or not list[1] then
					reject("Got start-verification HTTP with no valid response")
					return
				end

				local item = list[1]
				if not item then
					reject("Failed to decode HTTP response as JSON for IDV Verification")
					return
				end

				resolve({
					emailSent = item.emailSent,
					sessionIdentifier = item.sessionIdentifier,
					daysUntilNextVerification = item.daysUntilNextVerification,
					verificationLink = item.verificationLink,
					sessionToken = item.sessionToken,
				})
			end)
	end)
end

local function startVerification(options, p: string?)
	local v = p or urlBuilder2()
	local flag = v ~= result

	local fetch2 = fetch
	return Promise.new(function(resolve, reject)
		local result = fetch2(v, {
			method = "POST",
			body = HttpService:JSONEncode(Cryo.Dictionary.join({ generatedLink = true }, options or {})),
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result.ok then
			if flag then
				maybeShowAgeVerificationFeatureRestriction(result.status) -- inferred equivalent call
			end
			reject(string.format("Got start-verification HTTP Response: %d", result.status))
			return
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject("Failed to decode HTTP response as JSON for IDV Verification")
			return
		end

		resolve({
			emailSent = result2.emailSent,
			sessionIdentifier = result2.sessionIdentifier,
			daysUntilNextVerification = result2.daysUntilNextVerification,
			verificationLink = result2.verificationLink,
			sessionToken = result2.sessionToken,
		})
	end)
end

local function startLivenessVerification(options)
	return startVerification(options, result)
end

return {
	startVerification = startVerification,
	startVerificationWithWrappedNetworking = startVerificationWithWrappedNetworking,
	startLivenessVerification = startLivenessVerification,
	getVerifiedStatus = getVerifiedStatus,
}