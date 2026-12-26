local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function()
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.LoginPasswordResetPrompt, {}))
	end
end