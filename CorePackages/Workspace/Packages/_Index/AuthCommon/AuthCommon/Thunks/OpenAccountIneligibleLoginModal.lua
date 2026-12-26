local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(onDismiss, portalToFoundationOverlay: boolean?, options)
	return function(object)
		local options2 = options or {}
		object:dispatch(setCentralOverlay(CentralOverlayType.AccountIneligibleLoginModal, {
			onDismiss = onDismiss,
			portalToFoundationOverlay = portalToFoundationOverlay,
			titleKey = options2.titleKey,
			descriptionKey = options2.descriptionKey,
			actionKey = options2.actionKey,
		}))
	end
end