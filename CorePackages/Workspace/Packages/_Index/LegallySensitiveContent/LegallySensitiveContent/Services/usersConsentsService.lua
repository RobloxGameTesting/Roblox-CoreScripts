local HttpService = game:GetService("HttpService")
local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local Promise = dependencies.Promise
local UrlBuilder = dependencies.UrlBuilder
local UrlBase = dependencies.UrlBase
local Fetch = dependencies.Fetch
local fetch = Fetch.fetch
local Response = Fetch.Response
local ConsentName = require(Package.Enums.ConsentName)

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "user-consents-api/v1/user-consents/one-time",
})

local function grantOneTimeUserConsent(key, ttlSeconds: number?, rbxauditdata: string)
	local consentType = ConsentName[key]
	if not consentType then
		return Promise.reject(`Invalid consent name type: {key}`)
	end

	local result = urlBuilder()
	return Promise.new(function(resolve, reject)
		local success, result2 = pcall(function()
			return fetch(result, {
				method = "POST",
				body = HttpService:JSONEncode({
					consentType = consentType,
					ttlSeconds = ttlSeconds,
				}),
				headers = {
					["Content-Type"] = "application/json",
					Accept = "application/json",
					["rbx-audit-data"] = rbxauditdata,
				},
			}):catch(function(_)
				return Response.error()
			end)
				:expect()
		end)

		if not success then
			reject("Failed to make request: " .. tostring(result2))
			return
		end

		if not result2.ok then
			local text = string.format(
				"Got grant one time user consent HTTP Response: %d - %s",
				result2.status,
				result2.statusText
			)
			reject(text)
			return
		end

		resolve()
	end)
end

return { grantOneTimeUserConsent = grantOneTimeUserConsent }