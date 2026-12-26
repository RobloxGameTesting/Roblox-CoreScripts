local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)
local ProductPurchasePromptCounter = IAPExperience.Counters.ProductPurchasePromptCounter.ProductPurchasePromptCounter
local default = require(parent.LoggingProtocol).default
local PromptState = require(PurchasePrompt.Enums.PromptState)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local FFlagFixPurchasingErrorCounter = require(PurchasePrompt.Flags.FFlagFixPurchasingErrorCounter)
local FFlagAddSurfaceAndProductTypeToPromptCounter = require(PurchasePrompt.Flags.FFlagAddSurfaceAndProductTypeToPromptCounter)

local function logProductPurchasePromptCounter(promptState, p, value: string?, value2: string?)
	if FFlagFixPurchasingErrorCounter then
		default:logRobloxTelemetryCounter(ProductPurchasePromptCounter, 1, {
			promptState = tostring(promptState),
			purchaseError = if PurchaseError.isMember(p) then tostring(p) else tostring(PurchaseError.UnknownFailure),
			surface = if FFlagAddSurfaceAndProductTypeToPromptCounter then value or "Unknown" else nil,
			productType = if FFlagAddSurfaceAndProductTypeToPromptCounter then value2 or "Unknown" else nil,
		})
	else
		default:logRobloxTelemetryCounter(ProductPurchasePromptCounter, 1, {
			promptState = tostring(promptState),
			purchaseError = if promptState == PromptState.Error then tostring(p) else "",
			surface = if FFlagAddSurfaceAndProductTypeToPromptCounter then value or "Unknown" else nil,
			productType = if FFlagAddSurfaceAndProductTypeToPromptCounter then value2 or "Unknown" else nil,
		})
	end
end

return logProductPurchasePromptCounter