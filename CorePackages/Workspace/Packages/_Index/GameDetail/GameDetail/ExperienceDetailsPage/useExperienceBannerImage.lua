local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameMediaImageType = DiscoveryTypes.GameMediaImageType

local DataHydration = require(parent.DataHydration)
local DataStatus = DataHydration.DataStatus
local getGameMediaStore = DataHydration.Game.getGameMediaStore

local Http = require(parent.Http)
local Url = Http.Url

local defineFastFlag = game:DefineFastFlag("ExperienceBannerImageAllowCustomDimensions", false)
local defineFastFlag2 = game:DefineFastFlag("ExperienceBannerImageDefaultFallback", false)

local _ = {
	Loading = "Loading",
	Success = "Success",
	NotFound = "NotFound",
	Fallback = "Fallback",
	Failed = "Failed",
}

local function useExperienceBannerImage(p: string, kind: string?, p2: number?, p3: number?)
	local fetchGameMedia = getGameMediaStore(false).getAndFetchGameMedia(p)
	local signalState = SignalsReact.useSignalState(fetchGameMedia.data)
	local signalState2 = SignalsReact.useSignalState(fetchGameMedia.status)
	local v = defineFastFlag and p2 or 768
	local v2 = defineFastFlag and p3 or 432
	return React.useMemo(function()
		if signalState2 == DataStatus.NotReady then
			return { status = "Loading", url = nil }
		end

		if defineFastFlag2 then
			if signalState2 == DataStatus.Failed then
				return { status = "Failed", url = nil }
			end

			if signalState then
				for _, state in signalState do
					if state.assetTypeId == GameMediaImageType.Image and state.imageId then
						local url = string.format(
							"rbxthumb://type=Asset&id=%s&w=%d&h=%d",
							tostring(state.imageId),
							v,
							v2
						)
						return { status = "Success", url = url }
					end
				end
			end

			if kind ~= nil and kind ~= "" then
				return {
					status = "Fallback",
					url = Url:getPlaceDefaultThumbnailUrl(kind, v, v2),
				}
			end

			return { status = "NotFound", url = nil }
		end
		if signalState2 == DataStatus.Failed or not signalState then
			return { status = "NotFound", url = nil }
		end

		for _, state in signalState do
			if state.assetTypeId == GameMediaImageType.Image and state.imageId then
				local url = string.format(
					"rbxthumb://type=Asset&id=%s&w=%d&h=%d",
					tostring(state.imageId),
					v,
					v2
				)
				return { status = "Success", url = url }
			end
		end

		return { status = "NotFound", url = nil }
	end, { signalState2, signalState, v, v2, kind })
end
return useExperienceBannerImage