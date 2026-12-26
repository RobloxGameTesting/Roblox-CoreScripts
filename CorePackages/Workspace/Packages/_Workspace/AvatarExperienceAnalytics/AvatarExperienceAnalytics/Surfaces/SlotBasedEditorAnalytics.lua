local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent
local AnalyticsService = require(AvatarExperienceAnalytics.AnalyticsService)
local ImpressionEnums = require(AvatarExperienceAnalytics.Enums.ImpressionEnums)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXExtendUndoRedoTracking = AvatarExperienceFlags.FFlagAXExtendUndoRedoTracking
local FFlagAXResetAvatarButton = AvatarExperienceFlags.FFlagAXResetAvatarButton
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local function trackSlotClick(p)
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		subcategory = p.editorSubcategory,
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackSaveClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "SaveAvatarButton",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackSlotsCustomizeFtuxPrompt()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "SlotsCustomizeFtuxPrompt",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackSlotsAvatarSwitcherFtuxPrompt()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "SlotsAvatarSwitcherFtuxPrompt",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackSaveBlockPromptLeaveClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "SaveAvatarBlockPrompt_Leave",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackSaveBlockPromptSaveClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "SaveAvatarBlockPrompt_Save",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackControlBarClick(p: string)
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = `ControlBar_{p}`,
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackAdvancedCustomizationControlBarClick(p: string)
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = `ControlBar_AdvancedCustomization_{p}`,
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackAdvancedCustomizationControlBarClickFromSurface(p: string, p2: string)
	local surface = mapAvatarScreenToSurface(p2)

	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = `ControlBar_AdvancedCustomization_{p}`,
		surface = surface,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

function mapAvatarScreenToSurface(p: string)
	local v = ImpressionEnums.MarketplaceSurfaceType.HOMEPAGE
	if p == AvatarScreen.Catalog then
		v = ImpressionEnums.MarketplaceSurfaceType.HOMEPAGE
	elseif p == AvatarScreen.CatalogSearch then
		v = ImpressionEnums.MarketplaceSurfaceType.SEARCH
	elseif p == AvatarScreen.AvatarEditor then
		v = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY
	end
	return v
end

local function trackUndoRedoClick(flag: boolean, p: string?)
	local text = flag and "Undo" or "Redo"

	local v
	if FFlagAXExtendUndoRedoTracking and p then
		v = mapAvatarScreenToSurface(p)
	else
		v = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY
	end

	local v2 = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = `UndoRedo_{text}`,
		surface = if FFlagAXExtendUndoRedoTracking
			then v
			else ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v2)
end

local function trackUndoHistoryCount(p: string, p2: number)
	local surface = mapAvatarScreenToSurface(p)

	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = `UndoRedo_history_count_{p2}`,
		surface = surface,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackAvatarRestoreClick(p: string)
	local surface = mapAvatarScreenToSurface(p)

	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarRestoreSaved",
		surface = surface,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackAvatarRemoveAllClick(p: string)
	local surface = mapAvatarScreenToSurface(p)

	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarRemoveAll",
		surface = surface,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackAddNewAvatarClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarSwitcher_AddNewAvatar",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackUpdateAvatarClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarSwitcher_UpdateAvatar",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackManageAvatarsClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarSwitcher_ManageAvatars",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackDeleteAvatarAttemptClick(flag: boolean)
	local group = flag and "AvatarSwitcher_DeleteAvatar_Attempt_Mass" or "AvatarSwitcher_DeleteAvatar_Attempt_Single"
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = group,
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackDeleteAvatarConfirm()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarSwitcher_DeleteAvatar_Confirm",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

local function trackSettingsTileClick()
	local v = {
		actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
		group = "AvatarSwitcher_SettingsTile",
		surface = ImpressionEnums.MarketplaceSurfaceType.MARKETPLACE_USER_INVENTORY,
	}
	AnalyticsService.EventStream:sendTelemetryEvent("SlotBasedEditor", "marketplaceOrganicFELog", v)
end

return {
	trackSlotClick = trackSlotClick,
	trackSaveClick = trackSaveClick,
	trackControlBarClick = trackControlBarClick,
	trackAdvancedCustomizationControlBarClick = trackAdvancedCustomizationControlBarClick,
	trackAdvancedCustomizationControlBarClickFromSurface = trackAdvancedCustomizationControlBarClickFromSurface,
	trackSaveBlockPromptLeaveClick = trackSaveBlockPromptLeaveClick,
	trackSaveBlockPromptSaveClick = trackSaveBlockPromptSaveClick,
	trackUndoRedoClick = trackUndoRedoClick,
	trackSlotsCustomizeFtuxPrompt = trackSlotsCustomizeFtuxPrompt,
	trackSlotsAvatarSwitcherFtuxPrompt = trackSlotsAvatarSwitcherFtuxPrompt,
	trackAddNewAvatarClick = trackAddNewAvatarClick,
	trackUpdateAvatarClick = trackUpdateAvatarClick,
	trackManageAvatarsClick = trackManageAvatarsClick,
	trackDeleteAvatarAttemptClick = trackDeleteAvatarAttemptClick,
	trackDeleteAvatarConfirm = trackDeleteAvatarConfirm,
	trackSettingsTileClick = trackSettingsTileClick,
	trackUndoHistoryCount = if FFlagAXExtendUndoRedoTracking then trackUndoHistoryCount else nil,
	trackAvatarRemoveAllClick = if FFlagAXResetAvatarButton then trackAvatarRemoveAllClick else nil,
	trackAvatarRestoreClick = if FFlagAXResetAvatarButton then trackAvatarRestoreClick else nil,
}