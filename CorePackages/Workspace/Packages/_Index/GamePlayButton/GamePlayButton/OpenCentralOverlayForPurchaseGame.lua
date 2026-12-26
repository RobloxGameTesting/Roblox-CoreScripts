local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(universeId, gameName, price, productId, sellerId, pageFilter)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.PurchaseGame, {
			universeId = universeId,
			gameName = gameName,
			price = price,
			productId = productId,
			sellerId = sellerId,
			pageFilter = pageFilter,
		}))
	end
end