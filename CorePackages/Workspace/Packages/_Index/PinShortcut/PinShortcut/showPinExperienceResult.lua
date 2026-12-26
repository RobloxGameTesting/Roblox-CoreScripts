local PinShortcut = script:FindFirstAncestor("PinShortcut")
local parent = PinShortcut.Parent

local CentralOverlay = require(parent.CentralOverlay)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CentralOverlayType = RobloxAppEnums.CentralOverlayType

local function showPinExperienceResult(callback, status, experienceName: string, p)
	callback(SetCentralOverlay(CentralOverlayType.PinExperienceResultSnackbar, {
		status = status,
		experienceName = experienceName,
		onViewShortcut = if p then p.onViewShortcut else nil,
		onRetry = if p then p.onRetry else nil,
	}))
end

return showPinExperienceResult