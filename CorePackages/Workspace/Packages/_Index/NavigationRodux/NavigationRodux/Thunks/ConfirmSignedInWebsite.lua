local NavigationRodux = script:FindFirstAncestor("NavigationRodux")
local parent = NavigationRodux.Parent

local CentralOverlay = require(parent.CentralOverlay)
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

return function(callback)
	return function(object)
		object:dispatch(CentralOverlay.Actions.SetCentralOverlay(CentralOverlayType.LeaveRobloxAlert, {
			bodyTextKey = "Feature.GameDetails.Message.RobloxWebsiteSignedInWarning",
			continueFunc = function()
				object:dispatch(CentralOverlay.Thunks.CloseCentralOverlay())
				callback()
			end,
		}))
	end
end