local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(Game, anchorSpaceSize, anchorSpacePosition)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.PlacesList, {
			game = Game,
			anchorSpaceSize = anchorSpaceSize,
			anchorSpacePosition = anchorSpacePosition,
		}))
	end
end