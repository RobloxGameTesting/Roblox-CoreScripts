local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local DataHydration = require(parent.DataHydration)
local Functional = require(parent.AppCommonLib).Functional
local GamesMultigetPlaceDetails = require(GameDetailRodux.GamesByPlaceId.GamesMultigetPlaceDetails)
local placeInfoModel = require(parent.PlaceInfoRodux).Models.PlaceInfoModel
local receivedPlacesInfos = require(parent.PlaceInfoRodux).Actions.ReceivedPlacesInfos

local ConvertUniverseIdToString = require(parent.SharedFlags).ConvertUniverseIdToString

return function(p, list)
	return function(object)
		if not list or #list == 0 then
			return
		end

		return GamesMultigetPlaceDetails(p, list):andThen(function(p)
			local responseBody = p.responseBody

			local universeIdToStrings = {}
			local mapped = Functional.Map(responseBody, function(p)
				local result = placeInfoModel.fromWeb(p)
				local universeIdToString = ConvertUniverseIdToString(result.universeId)
				table.insert(universeIdToStrings, universeIdToString)
				return result
			end)

			object:dispatch(receivedPlacesInfos(mapped))

			if #universeIdToStrings > 0 then
				DataHydration.Game.getGameIconStore(false).getAndFetchGameIcons(universeIdToStrings)
			end

			return mapped
		end)
	end
end