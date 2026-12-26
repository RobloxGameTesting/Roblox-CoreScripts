local PurchasePromptLite = script:FindFirstAncestor("PurchasePromptLite")
local parent = PurchasePromptLite.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(p)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.UnifiedProductPurchaseModal, p))
	end
end