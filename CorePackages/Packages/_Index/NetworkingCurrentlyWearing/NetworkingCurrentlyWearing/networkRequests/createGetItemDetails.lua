local parent = script:FindFirstAncestor("NetworkingCurrentlyWearing").Parent
local Dash = require(parent.Dash)

local CATALOG_URL = require(script.Parent.Parent.CATALOG_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "GetItemDetails" }, function(callback, p)
		return callback(CATALOG_URL):path("v1"):path("catalog"):path("items"):path("details"):body({
			items = Dash.map(p, function(id)
				return {
					itemType = "Asset",
					id = id,
				}
			end),
		})
	end)
end