local Package = script.Parent.Parent
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local parent = Package.Parent
local Constants = require(Package.Misc.Constants)
local PurchaseError = require(Package.Enums.PurchaseError)
local ProductTypeEnum = require(Package.types).ProductTypeEnum
local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local GetFFlagEnableCreatorStorePurchasingCutover = require(Package.Flags.GetFFlagEnableCreatorStorePurchasingCutover)

local FFlagPurchasePromptSkipThirdPartyCheckForMissingCreator = require(Package.Flags.FFlagPurchasePromptSkipThirdPartyCheckForMissingCreator)

local function meetsPrerequisites(data, flag, flag2, p, p2)
	local isCollectibleItem = data.ProductType == Constants.ProductType.CollectibleItem
	local isLimited = if data.CollectiblesItemDetails then data.CollectiblesItemDetails.IsLimited else nil

	if isCollectibleItem then
		if not isLimited and flag then
			return false, PurchaseError.AlreadyOwn
		end
	elseif flag then
		return false, PurchaseError.AlreadyOwn
	end

	if p2 == nil and not data.IsForSale and not data.IsPublicDomain then
		return false, PurchaseError.NotForSale
	end

	if GetFFlagEnableCreatorStorePurchasingCutover() and data.IsFiatPriced == true then
		return false, PurchaseError.NotForSale
	end

	if p2 == nil and data.CanBeSoldInThisGame == false then
		return false, PurchaseError.NotForSaleHere
	end

	if
		p2 == nil
		and (isCollectibleItem and isLimited or data.IsLimited or data.IsLimitedUnique)
		and (data.Remaining == nil or data.Remaining == 0)
	then
		return false, PurchaseError.Limited
	end

	if
		data.MinimumMembershipLevel == Enum.MembershipType.Premium.Value
		and Players.LocalPlayer.MembershipType ~= Enum.MembershipType.Premium
	then
		return false, PurchaseError.PremiumOnly
	end

	if data.ContentRatingTypeId == 1 and Players.LocalPlayer:GetUnder13() then
		return false, PurchaseError.Under13
	end

	local v
	if p.getLuaUseThirdPartyPermissions() then
		v = p.isThirdPartyPurchaseAllowed()
	else
		v = Workspace.AllowThirdPartySales
	end

	local isDeveloperSubscription = FFlagEnableUnifiedPurchaseFlowForDevSubs
		and data.ProductType == ProductTypeEnum.DeveloperSubscription

	local v2 = FFlagPurchasePromptSkipThirdPartyCheckForMissingCreator and data.Creator == nil

	if
		data.ProductType ~= Constants.ProductType.DeveloperProduct
		and not isDeveloperSubscription
		and not v2
		and flag2
		and not v
	then
		local isGroup = game.CreatorType == Enum.CreatorType.Group
		local isGroup2 = data.Creator.CreatorType == "Group"
		local creatorTargetId = tonumber(data.Creator.CreatorTargetId)

		if creatorTargetId ~= 1 and (isGroup ~= isGroup2 or creatorTargetId ~= game.CreatorId) then
			warn(("AllowThirdPartySales has blocked the purchase prompt for %d created by %d. To sell this asset made by a different %s, you will need to enable AllowThirdPartySales."):format(
				data.AssetId,
				creatorTargetId,
				isGroup and "group" or "user"
			))
			return false, PurchaseError.ThirdPartyDisabled
		end
	end

	return true, nil
end

return meetsPrerequisites