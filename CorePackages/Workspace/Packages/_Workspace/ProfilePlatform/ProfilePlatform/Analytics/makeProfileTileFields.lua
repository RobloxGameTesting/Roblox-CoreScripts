local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local function buildTileFields(p, surfaceId: string, parentEntity: string, tileIndex: number, interactionType: string?)
	local recommendationMetadata = p.recommendationMetadata
	local feedItemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil
	if feedItemId == nil or feedItemId == "" then
		local text = feedItemId == nil and "nil" or "empty"

		MomentsCommon.Analytics.reportMomentSkip("tile", text, { entry = "profile", parentEntity = parentEntity })
		return nil
	end
	local state = {
		surface = "profile",
		parentEntity = parentEntity,
		surfaceId = surfaceId,
		feedItemId = feedItemId,
		tileIndex = tostring(tileIndex),
	}
	if interactionType ~= nil then
		state.interactionType = interactionType
	end
	return state
end

local function makeProfileTileImpressionFields(p, surfaceId: string, parentEntity: string, tileIndex: number)
	return buildTileFields(p, surfaceId, parentEntity, tileIndex, nil)
end

local function makeProfileTileInteractionFields(p, surfaceId: string, parentEntity: string, tileIndex: number)
	return buildTileFields(p, surfaceId, parentEntity, tileIndex, "open")
end

return {
	makeProfileTileImpressionFields = makeProfileTileImpressionFields,
	makeProfileTileInteractionFields = makeProfileTileInteractionFields,
	INTERACTION_OPEN = "open",
}