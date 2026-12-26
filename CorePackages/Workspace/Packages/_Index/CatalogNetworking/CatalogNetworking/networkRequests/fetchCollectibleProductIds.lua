local HttpService = game:GetService("HttpService")

local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = CatalogNetworking.Parent

local buildApiSiteUrl = require(parent.SocialCommon).Utils.buildApiSiteUrl
local Dash = require(parent.Dash)

local text = buildApiSiteUrl("apis") .. "/marketplace-items/v1/items/details"

local function fetchCollectibleProductIds(callback, itemIds)
	local postBody = HttpService:JSONEncode({ itemIds = itemIds })
	return callback(text, "POST", { postBody = postBody }):andThen(function(p)
		return Dash.collectArray(p.responseBody or {}, function(_, data)
			if data.collectibleItemId and data.collectibleProductId then
				return {
					collectibleItemId = data.collectibleItemId,
					collectibleProductId = data.collectibleProductId,
					resaleProductId = data.lowestAvailableResaleProductId,
				}
			end
			return nil
		end)
	end)
		:catch(function(err)
			warn("[CatalogNetworking] fetchCollectibleProductIds failed:", tostring(err))
			return {}
		end)
end

return fetchCollectibleProductIds