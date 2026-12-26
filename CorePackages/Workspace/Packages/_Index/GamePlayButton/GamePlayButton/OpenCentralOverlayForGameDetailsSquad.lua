local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(landscapeMenuDirection, menuAnchorPosition, menuAnchorSize, referralSource, universeId)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.GameDetailsSquad, {
			landscapeMenuDirection = landscapeMenuDirection,
			menuAnchorPosition = menuAnchorPosition,
			menuAnchorSize = menuAnchorSize,
			referralSource = referralSource,
			universeId = universeId,
		}))
	end
end