local PlaceInfoRodux = script:FindFirstAncestor("PlaceInfoRodux")
local parent = PlaceInfoRodux.Parent

local Functional = require(parent.AppCommonLib).Functional
local GetPlaceInfos = require(PlaceInfoRodux.Requests).GetPlaceInfos

local PlaceInfoModel = require(PlaceInfoRodux.Models).PlaceInfoModel
local ReceivedMultiplePlaceInfos = require(PlaceInfoRodux.Actions).ReceivedMultiplePlaceInfos

return function(a, b)
	return function(object)
		return GetPlaceInfos(a, b):andThen(function(p)
			local responseBody = p.responseBody

			local mapped = Functional.Map(responseBody, function(p)
				return PlaceInfoModel.fromWeb(p)
			end)

			object:dispatch(ReceivedMultiplePlaceInfos(mapped))

			return mapped
		end):catch(function(err)
			warn("ApiFetchlaceInfos failed with error code " .. tostring(err.HttpError))
		end)
	end
end