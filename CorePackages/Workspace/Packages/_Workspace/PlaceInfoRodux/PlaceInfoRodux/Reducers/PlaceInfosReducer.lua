local PlaceInfoRodux = script:FindFirstAncestor("PlaceInfoRodux")
local parent = PlaceInfoRodux.Parent

local ReceivedMultiplePlaceInfos = require(PlaceInfoRodux.Actions).ReceivedMultiplePlaceInfos

local Immutable = require(parent.AppCommonLib).Immutable

return function(options, p)
	options = options or {}
	if p.type == ReceivedMultiplePlaceInfos.name then
		local placeInfosByPlaceId = {}
		for _, placeInfo in ipairs(p.placeInfos) do
			placeInfosByPlaceId[placeInfo.placeId] = placeInfo
		end

		options = Immutable.JoinDictionaries(options, placeInfosByPlaceId)
	end
	return options
end