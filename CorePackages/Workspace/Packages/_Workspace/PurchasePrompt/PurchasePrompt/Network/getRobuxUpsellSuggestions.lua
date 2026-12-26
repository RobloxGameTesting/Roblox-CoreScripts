local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local Promise = require(PurchasePrompt.Promise)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local PaymentPlatform = require(PurchasePrompt.Enums.PaymentPlatform)
local paymentPlatformToUpsellPlatform = require(PurchasePrompt.Utils.paymentPlatformToUpsellPlatform)

local HttpService = game:GetService("HttpService")
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local IAPExperience = PurchasePromptDeps.IAPExperience
local GetUpsellSuggestions = IAPExperience.Api.PaymentsGateway.GetUpsellSuggestions

local UpsellSuggestionsAPIMaxPackages = require(parent.SharedFlags).UpsellSuggestionsAPIMaxPackages

return function(p: number, p2: number, p3: string, flag: boolean, p4: number?, p5: string?, p6: number?, p7: string?)
	local result = paymentPlatformToUpsellPlatform(p3)

	local promise = Promise.new(function(resolve, reject)
		spawn(function()
			local upsellSuggestions, v = GetUpsellSuggestions(
				result,
				p2,
				p,
				UpsellSuggestionsAPIMaxPackages,
				p4,
				p5,
				p6,
				p7,
				flag
			)
			if not upsellSuggestions then
				return reject(PurchaseError.UnknownFailure)
			end

			if not v or not v.products or #v.products == 0 then
				return reject(PurchaseError.UnknownFailure)
			end

			return resolve(v)
		end)
	end)

	return promise
end