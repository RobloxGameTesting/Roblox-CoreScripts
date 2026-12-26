local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local GameTileTypes = require(GameTile.GameTileTypes)

local FFlagLuaAppHomeMomentVideoPrecedence = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoPrecedence
local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry

local function isNonEmptyString(value): boolean -- 2 equivalent calls inferred from this helper
	return type(value) == "string" and value ~= ""
end

local function getMomentVideo(primaryMediaAsset) -- 2 equivalent calls inferred from this helper
	if
		isNonEmptyString(primaryMediaAsset.momentVideoAssetId) -- inferred equivalent call
		and isNonEmptyString(primaryMediaAsset.momentVideoAssetAccessContext) -- inferred equivalent call
	then
		return {
			assetId = primaryMediaAsset.momentVideoAssetId,
			accessContext = primaryMediaAsset.momentVideoAssetAccessContext,
			isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then true else nil,
		}
	end

	return nil
end

local function getLayoutDataVideo(p, assetId: string?)
	local primaryMediaAsset = p and p.primaryMediaAsset

	if FFlagLuaAppHomeMomentVideoPrecedence then
		local momentVideo = if primaryMediaAsset then getMomentVideo(primaryMediaAsset) else nil -- inferred equivalent call
		if momentVideo then
			return momentVideo
		end
	end

	if assetId then
		return { assetId = assetId }
	end

	if not primaryMediaAsset then
		return nil
	end

	if primaryMediaAsset.wideVideoAssetId then
		return { assetId = primaryMediaAsset.wideVideoAssetId }
	end

	if not FFlagLuaAppHomeMomentVideoPrecedence then
		return getMomentVideo(primaryMediaAsset) -- inferred equivalent call
	end

	return nil
end

return getLayoutDataVideo