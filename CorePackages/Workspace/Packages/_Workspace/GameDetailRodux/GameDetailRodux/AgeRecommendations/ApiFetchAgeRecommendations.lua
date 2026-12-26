local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Logging = require(parent.AppCommonLib).Logging
local Promise = require(parent.Promise)

local AgeRecommendationDetails = require(GameDetailRodux.AgeRecommendations.AgeRecommendationDetails)

local PerformFetch = require(parent.Http).PerformFetch
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast
local SetAgeRecommendation = require(GameDetailRodux.AgeRecommendations.SetAgeRecommendation)
local SetAgeRecommendationHeaders = require(GameDetailRodux.AgeRecommendations.SetAgeRecommendationHeaders)
local GetAgeRecommendation = require(GameDetailRodux.AgeRecommendations.GetAgeRecommendation)

local ApiFetchAgeRecommendations = {}

local function fetchKeymapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.experience_guidelines.get-age-guidelines" .. p
end

function ApiFetchAgeRecommendations.Fetch(p, p2: string)
	return PerformFetch.Single(fetchKeymapper(p2), function(object) -- inferred equivalent call
		return GetAgeRecommendation(p, p2):andThen(function(err)
			local responseBody = err.responseBody
			if responseBody ~= nil then
				local ageRecommendationDetails = AgeRecommendationDetails.fromJsonData(responseBody.ageRecommendationDetails)
				local unwrapped, v = ageRecommendationDetails:unwrap()

				if unwrapped == false then
					Logging.warn("Failed to parse AgeRecommendationDetails for `" .. p2 .. "`")
					return Promise.reject(err)
				end

				object:dispatch(SetAgeRecommendation(p2, v))

				local headerDisplayName = responseBody.headerDisplayName
				local headerDisplayNameShort = responseBody.headerDisplayNameShort

				object:dispatch(SetAgeRecommendationHeaders(headerDisplayName, headerDisplayNameShort))

				return Promise.resolve(err)
			end
			Logging.warn("Response from GetAgeRecommendation is malformed!")
			return Promise.reject({ HttpError = Enum.HttpError.OK })
		end, function(networkingErrorToast)
			object:dispatch(setNetworkingErrorToast(networkingErrorToast))
			return Promise.reject(networkingErrorToast)
		end)
	end)
end

function ApiFetchAgeRecommendations.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, fetchKeymapper(p2)) -- inferred equivalent call
end

return ApiFetchAgeRecommendations