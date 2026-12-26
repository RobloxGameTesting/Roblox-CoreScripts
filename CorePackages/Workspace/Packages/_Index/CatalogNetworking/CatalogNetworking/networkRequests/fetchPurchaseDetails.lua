local HttpService = game:GetService("HttpService")

local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")

local LOOK_API_URL = require(CatalogNetworking.LOOK_API_URL)

local function fetchPurchaseDetails(callback, assets)
	local postBody = HttpService:JSONEncode({ assets = assets })
	return callback(LOOK_API_URL, "POST", { postBody = postBody }):andThen(function(p)
		return p.responseBody
	end)
		:catch(function(err)
			warn("[CatalogNetworking] fetchPurchaseDetails failed:", tostring(err))
			return nil
		end)
end

return fetchPurchaseDetails