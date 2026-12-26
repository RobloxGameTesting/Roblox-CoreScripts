local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local parent = InExperienceOffers.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url
local Errors = require(script.Parent.Errors)
local OffersDebugLogger = require(InExperienceOffers.Internal.OffersDebugLogger)
local logCounter = require(InExperienceOffers.Internal.logCounter)
local GetAllUserOffersFailedCounter = require(InExperienceOffers.Events.GetAllUserOffersFailedCounter)
local Types = require(InExperienceOffers.Types)

local text = Url.APIS_URL .. "checkout/v1/offers"

local function buildUserOffersUrl(list): string -- 1 equivalent call inferred from this helper
	local queryString = Url:makeQueryString({ featureKeys = table.concat(list, ",") })
	return `{text}?{queryString}`
end

local function getAllUserOffers(list)
	return Promise.new(function(resolve, reject)
		local function rejectFetch(err) -- 3 equivalent calls inferred from this helper
			local v = { errorKind = err.kind }
			logCounter(GetAllUserOffersFailedCounter, 1, v)
			reject(err)
		end

		task.spawn(function()
			local userOffersUrl = buildUserOffersUrl(list) -- inferred equivalent call

			OffersDebugLogger.logLazy(function()
				return "getAllUserOffers: GET " .. userOffersUrl
			end)
			local result = OffersDebugLogger.startTimer()

			local success, result2 = pcall(function()
				return HttpRbxApiService:GetAsyncFullUrl(userOffersUrl)
			end)
			if not success then
				OffersDebugLogger.logElapsed("getAllUserOffers: HTTP error", result)
				OffersDebugLogger.logLazy(function()
					return "getAllUserOffers: HTTP error detail=" .. tostring(result2)
				end)
				rejectFetch(Errors.networkError("getAllUserOffers: HTTP request failed", result2)) -- inferred equivalent call
				return
			end

			OffersDebugLogger.logElapsed("getAllUserOffers: HTTP response received", result)

			local success2, result3 = pcall(function()
				return HttpService:JSONDecode(result2)
			end)
			if not success2 then
				OffersDebugLogger.logLazy(function()
					return "getAllUserOffers: JSON parse error=" .. tostring(result3)
				end)

				rejectFetch(Errors.parseError("getAllUserOffers: response body is not valid JSON", result3)) -- inferred equivalent call

				return
			end

			if typeof(result3) ~= "table" or typeof(result3.offers) ~= "table" then
				OffersDebugLogger.log("getAllUserOffers: schema error, missing offers")

				rejectFetch(Errors.schemaError( -- inferred equivalent call
					"getAllUserOffers: malformed response, expected { offers = ... }",
					result3
				))
			else
				resolve(result3)
			end
		end)
	end)
end

return getAllUserOffers