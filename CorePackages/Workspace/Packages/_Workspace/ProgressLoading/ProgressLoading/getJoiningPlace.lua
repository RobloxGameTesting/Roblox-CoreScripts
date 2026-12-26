local ProgressLoading = script:FindFirstAncestor("ProgressLoading")

local EngineFeatureEnableDeferredAssetManagerService = require(ProgressLoading.Flags.EngineFeatureEnableDeferredAssetManagerService)

local DeferredAssetManagerService =
	if EngineFeatureEnableDeferredAssetManagerService then game:GetService("DeferredAssetManagerService") else nil

local function getJoiningPlaceId()
	if not EngineFeatureEnableDeferredAssetManagerService or not DeferredAssetManagerService then
		return 0
	end
	return DeferredAssetManagerService.JoiningPlaceId or 0
end

local function getJoiningUniverseId()
	if not EngineFeatureEnableDeferredAssetManagerService or not DeferredAssetManagerService then
		return 0
	end
	return DeferredAssetManagerService.JoiningUniverseId or 0
end

return {
	getJoiningPlaceId = getJoiningPlaceId,
	getJoiningUniverseId = getJoiningUniverseId,
}