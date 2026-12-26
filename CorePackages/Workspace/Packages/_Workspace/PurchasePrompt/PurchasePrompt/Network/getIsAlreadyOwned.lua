local Package = script.Parent.Parent
local Players = game:GetService("Players")

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local ProductTypeEnum = require(Package.types).ProductTypeEnum
local SharedFlags = require(Package.Parent.SharedFlags)

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = SharedFlags.FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow

local set = { [ProductTypeEnum.VIPServer] = true }

local function getIsAlreadyOwned(player, p, key, flag: boolean?)
	if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow and flag then
		return Promise.resolve(false)
	end
	if set[key] then
		return Promise.resolve(false)
	end
	return player.getPlayerOwns(Players.LocalPlayer, p, key):catch(function(_)
		return Promise.reject(PurchaseError.UnknownFailure)
	end)
end

return getIsAlreadyOwned