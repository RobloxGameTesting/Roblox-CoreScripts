local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local OutfitTypes = require(AvatarExperienceCommon.Enums.OutfitTypes)
local CategoryTypes = require(AvatarExperienceCommon.Types.CategoryTypes.CategoryTypes)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local InventoryOutfitType = AvatarExperienceModel.Enums.InventoryOutfitType

local function getInventoryOutfitType(p, flag: boolean?)
	if p == OutfitTypes.Avatar then
		return if flag ~= false then InventoryOutfitType.Avatar else InventoryOutfitType.Body
	elseif p == OutfitTypes.DynamicHead then
		return InventoryOutfitType.DynamicHead
	elseif p == OutfitTypes.Shoes then
		return InventoryOutfitType.Shoes
	elseif p == OutfitTypes.Animations then
		return InventoryOutfitType.Animations
	elseif p == OutfitTypes.Makeup then
		return if flag ~= false then InventoryOutfitType.CreatedMakeup else InventoryOutfitType.PurchasedMakeup
	end
	return nil
end

return getInventoryOutfitType