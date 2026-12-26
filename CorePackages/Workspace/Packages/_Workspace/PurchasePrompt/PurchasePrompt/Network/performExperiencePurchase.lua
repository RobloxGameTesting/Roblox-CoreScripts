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
local types = require(PurchasePrompt.types)

local class = {}

local _ = { InsufficientFunds = "InsufficientFunds" }

function class.new()
	return {
		purchased = false,
		productId = 0,
		reason = "",
		title = "",
		showDivId = "",
		shortfallPrice = 0,
		statusCode = 0,
	}
end

function class.fromJsonData(data)
	local object = class.new()

	ArgCheck.isType(data, "table", "PurchaseExperienceProduct.fromJsonData's jsonData")
	ArgCheck.isType(data.purchased, "boolean", "PurchaseExperienceProduct.fromJsonData's jsonData.purchased")
	ArgCheck.isType(data.productId, "number", "PurchaseExperienceProduct.fromJsonData's jsonData.productId")
	ArgCheck.isTypeOrNil(data.reason, "string", "PurchaseExperienceProduct.fromJsonData's jsonData.reason")
	ArgCheck.isTypeOrNil(data.title, "string", "PurchaseProduct.fromJsonData's jsonData.title")
	ArgCheck.isTypeOrNil(data.showDivId, "string", "PurchaseProduct.fromJsonData's jsonData.showDivId")
	ArgCheck.isTypeOrNil(data.shortfallPrice, "number", "PurchaseProduct.fromJsonData's jsonData.shortfallPrice")
	ArgCheck.isTypeOrNil(data.statusCode, "number", "PurchaseProduct.fromJsonData's jsonData.statusCode")

	object.purchased = data.purchased == true
	object.productId = tonumber(data.productId)
	object.reason = data.reason
	object.title = data.title
	object.showDivId = data.showDivId
	object.shortfallPrice = data.shortfallPrice
	object.statusCode = data.statusCode

	return object
end

local function performExperiencePurchase(player, p: number, p2)
	return player.performExperiencePurchase(p, p2):andThen(function(data)
		if type(data) ~= "table" then
			Logging.warn("Response from performExperiencePurchase is malformed!")
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		if isEconomicRestrictionResponse(data) then
			return Promise.reject(data)
		end

		local result = class.fromJsonData(data)

		if result.purchased then
			return Promise.resolve(result)
		end

		if result.reason and result.reason == "InsufficientFunds" then
			return Promise.reject(PurchaseError.NotEnoughRobux)
		end

		return Promise.reject(PurchaseError.UnknownFailure)
	end, function(err)
		return Promise.reject(err)
	end)
end

return performExperiencePurchase