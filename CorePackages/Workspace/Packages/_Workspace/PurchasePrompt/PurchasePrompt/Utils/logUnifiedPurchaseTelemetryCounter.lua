local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local PurchasePromptLite = require(parent.PurchasePromptLite)

local ProductPurchaseSurface = PurchasePromptLite.Enums.ProductPurchaseSurface
local AppContext = require(PurchasePrompt.Utils.AppContext)
local types = require(PurchasePrompt.types)

local function logUnifiedPurchaseTelemetryCounter(player, surface, productType)
	LoggingProtocol.default:logRobloxTelemetryCounter(player, 1, {
		appContext = AppContext.get(),
		surface = surface or ProductPurchaseSurface.Unknown,
		productType = productType or types.ProductTypeEnum.Unknown,
	})
end

return logUnifiedPurchaseTelemetryCounter