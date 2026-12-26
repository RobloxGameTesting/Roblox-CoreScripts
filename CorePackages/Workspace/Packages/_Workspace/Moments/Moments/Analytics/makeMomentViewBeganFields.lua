local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)
local GetFFlagMomentsRenderPostAssets = require(parent.MomentsCommon.GetFFlagMomentsRenderPostAssets)
local FFlagMomentsAvatarLookTryOn = require(parent.SharedFlags).FFlagMomentsAvatarLookTryOn
local FFlagMomentsImpressionPrimaryEntity = require(Moments.Flags.FFlagMomentsImpressionPrimaryEntity)
local deriveMomentFromPost = require(Moments.Utils.deriveMomentFromPost)

local _ = {
	Video = 1,
	Screenshot = 2,
	AvatarOutfit = 3,
}

local primaryEntityTypes = {
	[Enum.CaptureType.Video] = 1,
	[Enum.CaptureType.Screenshot] = 2,
}

local function resolveTryOnOutfitId(data, flag: boolean)
	if not FFlagMomentsAvatarLookTryOn or not flag then
		return 0
	end
	if data.metadata.outfitId ~= nil then
		return data.metadata.outfitId
	end
	local postAssetId = if data.postAsset ~= nil then data.postAsset.postAssetId else nil
	if not GetFFlagMomentsRenderPostAssets() or postAssetId == nil or postAssetId <= 0 then
		return 0
	end
	local data2 = MomentsGetPostAssetStore(false).getCachedPostAsset(postAssetId).data(false)
	if data2 == nil then
		return nil
	end
	local momentFromPost = deriveMomentFromPost(data, data2)
	return momentFromPost ~= nil and momentFromPost.metadata.outfitId or 0
end

local function makeMomentViewBeganFields(input, p: string, viewId: string?, flag: boolean?)
	local recommendationMetadata = input.recommendationMetadata
	local feedItemId = recommendationMetadata.feedItemId
	if feedItemId == nil or feedItemId == "" then
		local text = feedItemId == nil and "nil" or "empty"
		MomentsCommon.Analytics.reportMomentSkip("impression", text, { entry = p })
		return nil
	end
	local state = {
		momentId = input.momentId,
		feedItemId = feedItemId,
		feedSessionId = recommendationMetadata.tracingId or "",
		viewMode = "vertical",
		source = p,
	}
	local universeId = input.metadata.universeId
	if universeId ~= nil and universeId > 0 then
		state.destinationUniverseId = tostring(universeId)
	end
	if FFlagMomentsImpressionPrimaryEntity then
		local tryOnOutfitId = resolveTryOnOutfitId(input, flag == true)
		if tryOnOutfitId ~= nil and tryOnOutfitId > 0 then
			state.primaryEntityType = tostring(3)
			state.primaryCtaEntityId = tostring(tryOnOutfitId)
		elseif tryOnOutfitId ~= nil then
			local primaryEntityType = primaryEntityTypes[input.metadata.captureType]
			if primaryEntityType ~= nil then
				state.primaryEntityType = tostring(primaryEntityType)
			end

			if universeId ~= nil and universeId > 0 then
				state.primaryCtaEntityId = tostring(universeId)
			end
		end
	end
	if viewId ~= nil then
		state.viewId = viewId
	end
	return state
end

return makeMomentViewBeganFields