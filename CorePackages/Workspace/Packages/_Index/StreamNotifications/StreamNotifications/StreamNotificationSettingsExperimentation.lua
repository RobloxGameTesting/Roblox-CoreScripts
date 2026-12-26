local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagStreamNotificationUXSettingsHeader = SharedFlags.FFlagStreamNotificationUXSettingsHeader
local GetFStringNotificationsStreamNotificationUXLayer = SharedFlags.GetFStringNotificationsStreamNotificationUXLayer
local ixpHelper = require(parent.NotificationsCommon).ixpHelper

local defineFastString = game:DefineFastString("StreamNotificationUXSettingsGearVariant", "enableStreamSettingsGear")

local function getLayerVariables() -- 1 equivalent call inferred from this helper
	return ixpHelper.getIxpLayerData(GetFStringNotificationsStreamNotificationUXLayer())
end

local function getIsUserInTreatment(): boolean -- 1 equivalent call inferred from this helper
	local layerVariables = getLayerVariables() -- inferred equivalent call
	if layerVariables and layerVariables[defineFastString] ~= nil then
		return layerVariables[defineFastString] == true
	end

	return false
end

local function getSettingsGearEnabled()
	return FFlagStreamNotificationUXSettingsHeader and getIsUserInTreatment() -- inferred equivalent call
end
return { getSettingsGearEnabled = getSettingsGearEnabled }