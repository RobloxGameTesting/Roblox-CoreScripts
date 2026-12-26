local parent = script.Parent
local Constants = require(parent.Constants)

local GetFFlagIBEnableCollectiblesSystemSupport = require(parent.Flags.GetFFlagIBEnableCollectiblesSystemSupport)

local UtilityFunctions = {}

function UtilityFunctions.getBundleId(p)
	if p.parentBundleId ~= nil then
		return p.parentBundleId
	end
	return nil
end

function UtilityFunctions.isCollectibles(p)
	return p and p.productType and p.productType == Constants.ProductType.CollectibleItem
end

function UtilityFunctions.hasLimitedQuantity(data)
	if not data then
		return nil
	end

	local isLimited = data.isLimited
	local isLimitedUnique = if GetFFlagIBEnableCollectiblesSystemSupport() then data.isLimitedUnique else nil
	local collectibleIsLimited = data.collectibleIsLimited

	return isLimited or isLimitedUnique or collectibleIsLimited
end

function UtilityFunctions.isLimited1Point0(p)
	if not p then
		return nil
	end

	return p.isLimited or p.isLimitedUnique
end

function UtilityFunctions.isLimited1Point0_LimitedUnique(p)
	if not p then
		return nil
	end

	return p.isLimitedUnique
end

function UtilityFunctions.isLimited2Point0_Or_LimitedCollectible(p)
	if not p then
		return nil
	end

	return p.collectibleIsLimited
end

function UtilityFunctions.isUnlimitedCollectibleAsset(p: string?, data): boolean?
	if not p or not data then
		return nil
	end

	local flag = not UtilityFunctions.hasLimitedQuantity(data)
	local isCollectibleItem = data.productType == Constants.ProductType.CollectibleItem
	local isAsset = p == Constants.ItemType.Asset

	return flag and isCollectibleItem and isAsset
end

function UtilityFunctions.isLimitedBundle(p: string?, p2)
	if not p or not p2 then
		return nil
	end

	local collectibleIsLimited = p2.collectibleIsLimited
	local isBundle = p == Constants.ItemType.Bundle

	return collectibleIsLimited and isBundle
end

function UtilityFunctions.isUnlimitedCollectibleBundle(p: string?, p2): boolean?
	if not p or not p2 then
		return nil
	end

	local flag = not p2.collectibleIsLimited
	local isCollectibleItem = p2.productType == Constants.ProductType.CollectibleItem
	local isBundle = p == Constants.ItemType.Bundle

	return flag and isCollectibleItem and isBundle
end

function UtilityFunctions.isLimitedCollectible(data)
	if not data then
		return nil
	end

	local limitedQuantity = UtilityFunctions.hasLimitedQuantity(data)
	local isCollectibleItem = data.productType == Constants.ProductType.CollectibleItem

	return limitedQuantity and isCollectibleItem
end

return UtilityFunctions