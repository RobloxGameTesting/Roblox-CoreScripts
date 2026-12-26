local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local Url = Http.Url
local HttpClient = require(parent.HttpClient)
local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local GameIconConstants = require(script.Parent.GameIconConstants)
local sizeString = GameIconConstants.sizeString

local SharedFlags = require(parent.SharedFlags)
local FFlagGetGameIconsFromThumbnailsDeliveryApiIxp = SharedFlags.FFlagGetGameIconsFromThumbnailsDeliveryApiIxp
local FFlagForceGetGameIconsFromThumbnailsDeliveryApi = SharedFlags.FFlagForceGetGameIconsFromThumbnailsDeliveryApi
local FIntGameIconSmallSizePx = GameIconConstants.FIntGameIconSmallSizePx

local function resolveThumbnailHost() -- 1 equivalent call inferred from this helper
	if FFlagForceGetGameIconsFromThumbnailsDeliveryApi then
		return Url.THUMBNAILSDELIVERY_URL
	elseif FFlagGetGameIconsFromThumbnailsDeliveryApiIxp then
		local layerData = IXPServiceWrapper:GetLayerData(AppUserLayers.ServeThumbnailsFromEdge)
		if layerData and layerData.get_gamesicons_from_edge then
			return Url.THUMBNAILSDELIVERY_URL
		end
	end
	return Url.THUMBNAILS_URL
end

local function fetchGameIcons(list, size: string?, options)
	local options2 = options or {}
	local url = UrlBuilder.addQueryString(string.format("%sv1/games/icons", resolveThumbnailHost()), { -- inferred equivalent call
		universeIds = table.concat(list, ","),
		format = "png",
		size = size or sizeString(FIntGameIconSmallSizePx),
	})

	local fetched = fetch({
		network = options2.network,
		method = "GET",
		url = url,
		analyticsKey = "games-icons.get",
		decode = function(p)
			return p.data or {}
		end,
	})
	return asPromise(fetched)
end

return fetchGameIcons