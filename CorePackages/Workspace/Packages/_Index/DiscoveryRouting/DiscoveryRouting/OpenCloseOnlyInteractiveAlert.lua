local DiscoveryRouting = script:FindFirstAncestor("DiscoveryRouting")
local parent = DiscoveryRouting.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(title: string, body: string, closeAlert, buttonText: string?, showCloseButton: boolean?)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.CloseOnlyInteractiveAlert, {
			title = title,
			body = body,
			closeAlert = closeAlert,
			buttonText = buttonText,
			showCloseButton = showCloseButton,
		}))
	end
end