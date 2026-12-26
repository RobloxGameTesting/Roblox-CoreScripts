local PlaceInfoModel = {}

function PlaceInfoModel.new()
	return {}
end

function PlaceInfoModel.fromWeb(options)
	local options2 = options or {}
	options2.placeId = tostring(options2.placeId)

	return options2
end

return PlaceInfoModel