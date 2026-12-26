local Types = require(script.Types)
local SlotId = require(script.Enums.SlotId)
local SlotGroup = require(script.Enums.SlotGroup)
local SlotGroupBySlotId = require(script.Config.SlotGroupBySlotId)
local SlotGroupConfigByGroupId = require(script.Config.SlotGroupConfigByGroupId)
local SlotConfigBySlotId = require(script.Config.SlotConfigBySlotId)
local GetNotificationsStore = require(script.Stores.GetNotificationsStore)

local FFlagEnableNotificationsOrchestratorUnifiedLogging = require(script.Flags.FFlagEnableNotificationsOrchestratorUnifiedLogging)

local function submit(p)
	return GetNotificationsStore(false).submit(p)
end

local function revoke(p)
	GetNotificationsStore(false).revoke(p)
end

local function report(p, p2, p3)
	GetNotificationsStore(false).report(p, p2, p3)
end

local function getActiveForSlot(p)
	return GetNotificationsStore(false).getActiveForSlot(p)
end

local function setInExperienceShopOpen(inExperienceShopOpen: boolean)
	GetNotificationsStore(false).setInExperienceShopOpen(inExperienceShopOpen)
end

return {
	SlotId = SlotId,
	SlotGroup = SlotGroup,
	SlotGroupBySlotId = SlotGroupBySlotId,
	GlobalSlotGroupConfig = SlotGroupConfigByGroupId.GlobalSlotGroupConfig,
	SlotGroupConfigByGroupId = SlotGroupConfigByGroupId.SlotGroupConfigByGroupId,
	getSlotGroupConfig = SlotGroupConfigByGroupId.getSlotGroupConfig,
	GlobalSlotConfig = SlotConfigBySlotId.GlobalSlotConfig,
	SlotConfigBySlotId = SlotConfigBySlotId.SlotConfigBySlotId,
	getSlotConfig = SlotConfigBySlotId.getSlotConfig,
	GetNotificationsStore = GetNotificationsStore,
	submit = submit,
	revoke = revoke,
	report = report,
	getActiveForSlot = getActiveForSlot,
	setInExperienceShopOpen = setInExperienceShopOpen,
	Flags = {
		FFlagEnableNotificationsOrchestratorUnifiedLogging = FFlagEnableNotificationsOrchestratorUnifiedLogging,
	},

	["jest.config"] = script["jest.config"],
}