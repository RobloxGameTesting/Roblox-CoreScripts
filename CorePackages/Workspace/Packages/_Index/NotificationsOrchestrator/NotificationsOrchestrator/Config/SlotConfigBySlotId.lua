local NotificationsOrchestrator = script:FindFirstAncestor("NotificationsOrchestrator")
local SlotId = require(NotificationsOrchestrator.Enums.SlotId)
local Types = require(NotificationsOrchestrator.Types)

local globalSlotConfig = {
	lifecycle = {
		frequency = {
			maxImpressions = 10,
			window = "session",
			cooldownSeconds = 60,
		},
		visibility = {
			delayMs = 0,
			autoDismissAfterMs = 0,
		},
	},
}

local slotConfigBySlotId = {}

local function getSlotConfig(key)
	return slotConfigBySlotId[key] or globalSlotConfig
end

return {
	GlobalSlotConfig = globalSlotConfig,
	SlotConfigBySlotId = slotConfigBySlotId,
	getSlotConfig = getSlotConfig,
}