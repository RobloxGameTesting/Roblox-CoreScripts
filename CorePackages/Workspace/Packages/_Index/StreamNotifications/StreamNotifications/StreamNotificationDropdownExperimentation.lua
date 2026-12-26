local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagStreamNotificationUXDropdown = SharedFlags.FFlagStreamNotificationUXDropdown
local ixpHelper = require(parent.NotificationsCommon).ixpHelper
local constants = require(StreamNotifications.constants)

local defineFastString = game:DefineFastString(
	"StreamNotificationUXExposureLayer",
	"Notifications.StreamNotificationUXExposure"
)

local defineFastString2 = game:DefineFastString("StreamNotificationUXDropdownVariant", "enableStreamDropdown")

local function getIsLargeScreen(): boolean -- 2 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera
	return currentCamera ~= nil and currentCamera.ViewportSize.X >= constants.Modal.WidthLimit
end

local function getIsUserInTreatment(): boolean -- 1 equivalent call inferred from this helper
	local ixpLayerData = ixpHelper.getIxpLayerData(defineFastString)

	if ixpLayerData and ixpLayerData[defineFastString2] ~= nil then
		return ixpLayerData[defineFastString2] == true
	end

	return false
end

local function getDropdownEnabled()
	return FFlagStreamNotificationUXDropdown and getIsLargeScreen() and getIsUserInTreatment() -- inferred equivalent call
end

local function logExposure()
	if FFlagStreamNotificationUXDropdown and getIsLargeScreen() then -- inferred equivalent call
		local ixpLayerData = ixpHelper.getIxpLayerData(defineFastString)
		if ixpLayerData and ixpLayerData[defineFastString2] ~= nil then
			ixpHelper.logUserLayerExposure(defineFastString)
		end
	end
end

return {
	getDropdownEnabled = getDropdownEnabled,
	logExposure = logExposure,
}