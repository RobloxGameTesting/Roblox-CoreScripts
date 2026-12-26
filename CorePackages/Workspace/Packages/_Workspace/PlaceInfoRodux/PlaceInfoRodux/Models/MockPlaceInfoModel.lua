local PlaceInfoRodux = script:FindFirstAncestor("PlaceInfoRodux")
local parent = PlaceInfoRodux.Parent

local GenerateStringId = require(parent.AppCommonLib).GenerateStringId

local PlaceInfoModel = require(script.Parent.PlaceInfoModel)

local MockPlaceInfoModel = {}

function MockPlaceInfoModel.mock()
	local placeInfoModel = PlaceInfoModel.new()

	placeInfoModel.builder = "builder"
	placeInfoModel.builderId = GenerateStringId()
	placeInfoModel.description = "description"
	placeInfoModel.imageToken = GenerateStringId()
	placeInfoModel.isPlayable = true
	placeInfoModel.name = "name"
	placeInfoModel.placeId = GenerateStringId()
	placeInfoModel.price = 0
	placeInfoModel.reasonProhibited = nil
	placeInfoModel.universeId = GenerateStringId()
	placeInfoModel.universeRootPlaceId = GenerateStringId()
	placeInfoModel.url = "url"

	return placeInfoModel
end

setmetatable(MockPlaceInfoModel, { __index = PlaceInfoModel })

return MockPlaceInfoModel