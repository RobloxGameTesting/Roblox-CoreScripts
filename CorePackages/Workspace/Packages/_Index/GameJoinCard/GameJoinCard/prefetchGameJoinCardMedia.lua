local ContentProvider = game:GetService("ContentProvider")

local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local DataHydration = require(parent.DataHydration)
local DataStatus = DataHydration.DataStatus
local getGameMediaStore = DataHydration.Game.getGameMediaStore
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameMediaImageType = DiscoveryTypes.GameMediaImageType
local Signals = require(parent.Signals)

local Foundation = require(parent.Foundation)
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize

local BannerImageConstants = require(script.Parent.BannerImageConstants)
local FFlagMobileGameJoinCardThumbnail = require(script.Parent.Flags.FFlagMobileGameJoinCardThumbnail)

local function preloadFirstImage(items)
	if not items then
		return
	end
	for _, item in items do
		if item.assetTypeId == GameMediaImageType.Image and item.imageId then
			local text = string.format(
				"rbxthumb://type=Asset&id=%s&w=%d&h=%d",
				tostring(item.imageId),
				BannerImageConstants.DEFAULT_BANNER_WIDTH,
				BannerImageConstants.DEFAULT_BANNER_HEIGHT
			)
			task.spawn(function()
				pcall(function()
					ContentProvider:PreloadAsync({ text })
				end)
			end)
			return
		end
	end
end

local function prefetchUniverseMedia(universeId: string)
	local fetchGameMedia = getGameMediaStore(false).getAndFetchGameMedia(universeId)

	local status = fetchGameMedia.status(false)
	if status ~= DataStatus.NotReady then
		if status == DataStatus.Ready then
			preloadFirstImage(fetchGameMedia.data(false))
		end
		return
	end

	local effect
	effect = Signals.createEffect(function(p)
		local status = fetchGameMedia.status(p)
		if status == DataStatus.NotReady then
			return
		end
		if effect then
			effect()
			effect = nil
		end
		if status == DataStatus.Ready then
			preloadFirstImage(fetchGameMedia.data(false))
		end
	end)
end

local function preloadGameThumbnail(universeId: string, p) -- 1 equivalent call inferred from this helper
	local v = p or ContentProvider
	local rbxThumb = getRbxThumb(ThumbnailType.GameIcon, universeId, ThumbnailSize.Medium)
	task.spawn(function()
		pcall(function()
			v:PreloadAsync({ rbxThumb })
		end)
	end)
end

local function prefetchGameJoinCardMedia(items, p)
	if not items then
		return
	end

	for _, item in items do
		if item.universeId and item.universeId ~= "" then
			if FFlagMobileGameJoinCardThumbnail then
				preloadGameThumbnail(tostring(item.universeId), p) -- inferred equivalent call
			end
			prefetchUniverseMedia(tostring(item.universeId))
		end
	end
end

return prefetchGameJoinCardMedia