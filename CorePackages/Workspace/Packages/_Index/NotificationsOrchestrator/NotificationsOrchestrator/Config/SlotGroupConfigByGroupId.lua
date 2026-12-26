local NotificationsOrchestrator = script:FindFirstAncestor("NotificationsOrchestrator")
local SlotGroup = require(NotificationsOrchestrator.Enums.SlotGroup)
local Types = require(NotificationsOrchestrator.Types)

local globalSlotGroupConfig = {
	frequency = { maxImpressions = 10, window = "session", cooldownSeconds = 60 },
	capacity = 1,
}

local slotGroupConfigByGroupId = {}

local function getSlotGroupConfig(key)
	return slotGroupConfigByGroupId[key] or globalSlotGroupConfig
end

return {
	GlobalSlotGroupConfig = globalSlotGroupConfig,
	SlotGroupConfigByGroupId = slotGroupConfigByGroupId,
	getSlotGroupConfig = getSlotGroupConfig,
}