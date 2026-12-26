local PlaceInfoRodux = script:FindFirstAncestor("PlaceInfoRodux")
local parent = PlaceInfoRodux.Parent

local Immutable = require(parent.AppCommonLib).Immutable
local ReceivedPlacesInfos = require(PlaceInfoRodux.Actions).ReceivedPlacesInfos

local ConvertUniverseIdToString = require(parent.SharedFlags).ConvertUniverseIdToString

return function(options, p)
	options = options or {}

	if p.type == ReceivedPlacesInfos.name then
		for _, placesInfo in pairs(p.placesInfos) do
			local universeIdToString = ConvertUniverseIdToString(placesInfo.universeId)

			options = Immutable.Set(options, universeIdToString, placesInfo)
		end
	end

	return options
end