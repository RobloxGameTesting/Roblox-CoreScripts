local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local SduiCapabilities = require(parent.SduiSharedUtilities).SduiCapabilities

local function isPinShortcutAvailable()
	return SduiCapabilities.isEnabled("CAPABILITY_SUPPORTS_PIN_SHORTCUT_ACTION")
end

return isPinShortcutAvailable