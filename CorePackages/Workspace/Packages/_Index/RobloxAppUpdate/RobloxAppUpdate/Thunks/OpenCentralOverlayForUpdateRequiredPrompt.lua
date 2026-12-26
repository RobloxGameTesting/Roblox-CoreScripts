local RobloxAppUpdate = script:FindFirstAncestor("RobloxAppUpdate")
local parent = RobloxAppUpdate.Parent

local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

return function(canPerformBinaryUpdate, showInternalChannelMessage, updateMessageType)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.UpdateRequiredPrompt, {
			canPerformBinaryUpdate = canPerformBinaryUpdate,
			showInternalChannelMessage = showInternalChannelMessage,
			updateMessageType = updateMessageType,
		}, { DisableBackButtonClose = true }))
	end
end