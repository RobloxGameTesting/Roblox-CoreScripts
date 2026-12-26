local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local HttpService = game:GetService("HttpService")
local parent = PurchasePrompt.Parent

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Http = require(parent.Http)
local ArgCheck = require(parent.ArgCheck)
local Promise = require(PurchasePrompt.Promise)
local IAPExperience = require(parent.IAPExperience)
local Logging = require(parent.AppCommonLib).Logging

local Url = Http.Url
local PerformFetch = Http.PerformFetch
local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse
local parseDevProductPurchaseError = require(PurchasePrompt.Utils.parseDevProductPurchaseError)

local FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase = require(parent.SharedFlags).FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase
local types = require(PurchasePrompt.types)

local class = {}

function class.new()
	return {
		price = 0,
		productId = 0,
		purchased = false,
		receipt = "",
		success = false,
		transactionStatus = "",
	}
end

function class.fromJsonData(data)
	local object = class.new()

	ArgCheck.isType(data, "table", "PurchaseDeveloperProductModel.fromJsonData's jsonData")
	ArgCheck.isType(data.price, "number", "PurchaseDeveloperProductModel.fromJsonData's jsonData.price")
	ArgCheck.isType(data.productId, "number", "PurchaseDeveloperProductModel.fromJsonData's jsonData.productId")
	ArgCheck.isType(data.purchased, "boolean", "PurchaseDeveloperProductModel.fromJsonData's jsonData.purchased")
	ArgCheck.isTypeOrNil(data.receipt, "string", "PurchaseDeveloperProductModel.fromJsonData's jsonData.receipt")
	ArgCheck.isTypeOrNil(data.success, "boolean", "PurchaseDeveloperProductModel.fromJsonData's jsonData.success")
	ArgCheck.isTypeOrNil(
		data.transactionStatus,
		"string",
		"PurchaseDeveloperProductModel.fromJsonData's jsonData.transactionStatus"
	)

	object.price = data.price
	object.productId = data.productId
	object.purchased = data.purchased == true
	object.receipt = data.receipt
	object.success = data.success == true
	object.transactionStatus = data.transactionStatus

	return object
end

local function performDevProductEdpPurchase(player, p: number, p2)
	return player.performDevProductEdpPurchase(p, p2):andThen(function(data)
		if type(data) ~= "table" then
			Logging.warn("Response from PurchaseDeveloperProduct is malformed!")
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		if isEconomicRestrictionResponse(data) then
			return Promise.reject(data)
		end

		if FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase then
			local devProductPurchaseError = parseDevProductPurchaseError(data)
			if devProductPurchaseError == PurchaseError.PendingProductsLimitExceeded then
				return Promise.reject(devProductPurchaseError)
			end
		end

		local result = class.fromJsonData(data)

		if result.purchased then
			return Promise.resolve(result)
		end

		return Promise.reject(PurchaseError.UnknownFailure)
	end, function(err)
		return Promise.reject(err)
	end)
end

return performDevProductEdpPurchase