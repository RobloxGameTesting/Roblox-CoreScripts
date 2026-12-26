local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local v = {
	eventName = "PurchasePromptNonCollectiblePurchase",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 10, 1 },
	description = "Counts confirmed asset and bundle purchases sent to MarketplaceService:PerformPurchase without a collectible item id, so the engine buys them through the legacy economy endpoint.",
	links = "https://roblox.atlassian.net/browse/CLI-220689",
}

local set = {}
for _, enumItem in Enum.AvatarAssetType:GetEnumItems() do
	set[enumItem.Value] = true
end

local function reportPurchasePromptNonCollectiblePurchase(infoType, p)
	if infoType == Enum.InfoType.Asset then
		if not set[p.assetTypeId] then
			return
		end
		LoggingProtocol.default:logRobloxTelemetryCounter(v, 1, {
			infoType = "Asset",
			assetTypeId = tostring(p.assetTypeId),
			productType = p.productType or "",
		})
	elseif infoType == Enum.InfoType.Bundle then
		LoggingProtocol.default:logRobloxTelemetryCounter(v, 1, { infoType = "Bundle" })
	end
end

return reportPurchasePromptNonCollectiblePurchase