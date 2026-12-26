local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local SetAvatarPreviewDetails = require(Package.Actions.SetAvatarPreviewDetails)
local UpdateBulkPuchaseResults = require(Package.Actions.UpdateBulkPuchaseResults)
local AvatarExperienceModel = require(CorePackages.Workspace.Packages.AvatarExperienceModel)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local FFlagAXEnableFetchAvatarPreview = require(Package.Flags.FFlagAXEnableFetchAvatarPreview)

local FFlagAXEnableInspectAndBuyBulkPurchase = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAXEnableInspectAndBuyBulkPurchase

return Rodux.createReducer(
	{},
	{
		[UpdateBulkPuchaseResults.name] = if FFlagAXEnableInspectAndBuyBulkPurchase
			then function(p, p2)
				local robuxSpent = p2.result.RobuxSpent
				local totalPrice = p.totalPrice
				local totalPrice2 = totalPrice - robuxSpent
				return Cryo.Dictionary.join(p, { totalPrice = totalPrice2 })
			end
			else nil,

		[SetAvatarPreviewDetails.name] = if FFlagAXEnableFetchAvatarPreview
			then function(p, p2)
				local mapped = {}
				local totalPrice
				local totalValue

				if p2.avatarPreviewDetails and p2.avatarPreviewDetails.look then
					local look = p2.avatarPreviewDetails.look

					totalPrice = look.totalPrice
					totalValue = look.totalValue

					if look.items then
						mapped = Cryo.List.map(look.items, function(item)
							return {
								id = tostring(item.id),
								itemType = if item.itemType == ItemTypeEnum.Asset
									then ItemTypeEnum.Asset
									else ItemTypeEnum.Bundle,
								noPriceStatus = item.noPriceStatus,
								quantityOwned = item.quantityOwned,
							}
						end)
					end
				end

				return Cryo.Dictionary.join(p, {
					totalPrice = totalPrice,
					totalValue = totalValue,
					items = mapped,
				})
			end
			else nil,
	}
)