local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local createUiStateStore = require(AvatarWorkshop.Stores.Creators.createUiStateStore)

local InventoryOutfitType = AvatarExperienceModel.Enums.InventoryOutfitType

local byAssetType = {
	[Enum.AvatarAssetType.IdleAnimation] = "idle",
	[Enum.AvatarAssetType.WalkAnimation] = "walk",
	[Enum.AvatarAssetType.RunAnimation] = "run",
	[Enum.AvatarAssetType.JumpAnimation] = "jump",
	[Enum.AvatarAssetType.FallAnimation] = "fall",
	[Enum.AvatarAssetType.ClimbAnimation] = "climb",
	[Enum.AvatarAssetType.SwimAnimation] = "swim",
}

local function getPreviewAnimationRequest(p, assetId: number?)
	local outfitInventoryTypes = p.outfitInventoryTypes
	if outfitInventoryTypes and table.find(outfitInventoryTypes, InventoryOutfitType.Animations) then
		return { kind = "Pack", animation = "all" }
	end
	local assetType = if p.assetTypes then p.assetTypes[1] else nil
	if assetType == Enum.AvatarAssetType.EmoteAnimation then
		return if assetId then { kind = "Emote", assetId = assetId } else nil
	end
	local animation = if assetType then byAssetType[assetType] else nil
	if animation then
		return { kind = "Pack", animation = animation }
	end
	return nil
end

return getPreviewAnimationRequest