local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = CatalogNetworking.Parent
local Cryo = require(parent.Cryo)

local CATALOG_URL = require(CatalogNetworking.CATALOG_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("GetItemDetails", function(callback, p)
		return callback(CATALOG_URL):path("v1"):path("catalog"):path("items"):path("details"):body({
			items = Cryo.List.map(p, function(p)
				return {
					itemType = p.itemType,
					id = p.assetId,
				}
			end),
		})
	end)
end