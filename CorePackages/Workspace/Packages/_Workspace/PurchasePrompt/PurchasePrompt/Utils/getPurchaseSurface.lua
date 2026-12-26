local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local AppContext = require(PurchasePrompt.Utils.AppContext)
local productPurchaseSurface = require(parent.PurchasePromptLite).Enums.ProductPurchaseSurface

local function getPurchaseSurface(player)
	if player and player.surface then
		return player.surface
	elseif AppContext.get() == AppContext.Enum.IN_EXPERIENCE then
		return productPurchaseSurface.InExperience
	end
	return productPurchaseSurface.Unknown
end

return getPurchaseSurface