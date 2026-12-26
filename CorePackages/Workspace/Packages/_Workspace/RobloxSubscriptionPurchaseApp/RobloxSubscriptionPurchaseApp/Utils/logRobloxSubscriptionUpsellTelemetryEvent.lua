local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local SurfaceName = require(RobloxSubscriptionPurchaseApp.Enums.SurfaceName)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local types = require(RobloxSubscriptionPurchaseApp.types)

function logRobloxSubscriptionUpsellTelemetryEvent(p, items)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local entryContext = robloxSubscriptionStore.getEntryContext()

	local surface = if entryContext then entryContext.surfaceName else SurfaceName.Unspecified

	local dict = { surface = surface }

	if items then
		for k, item in items do
			dict[k] = item
		end
	end

	LoggingProtocol.default:logRobloxTelemetryEvent(p, {}, dict)
end

return logRobloxSubscriptionUpsellTelemetryEvent