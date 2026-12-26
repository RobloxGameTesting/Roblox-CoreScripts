local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")

local CATALOG_URL = require(CatalogNetworking.CATALOG_URL)

local function fetchBundleOwnership(callback, id: number)
	local text = `{CATALOG_URL}/v1/catalog/items/{id}/details?itemType=bundle`
	return callback(text, "GET", {}):andThen(function(p)
		local responseBody = p.responseBody
		if responseBody then
			return { id = tostring(id), owned = responseBody.owned == true }
		end
		return nil
	end)
		:catch(function(err)
			warn("[CatalogNetworking] fetchBundleOwnership failed for bundle", id, ":", tostring(err))
			return nil
		end)
end

return fetchBundleOwnership