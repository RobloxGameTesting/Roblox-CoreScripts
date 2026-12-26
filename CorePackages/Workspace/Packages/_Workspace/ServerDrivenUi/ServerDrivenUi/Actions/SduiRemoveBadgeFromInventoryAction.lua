local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local DataHydration = require(parent.DataHydration)
local localizeStrings = require(parent.Localization).localizeStrings

local function SduiRemoveBadgeFromInventoryAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RemoveBadgeFromInventory,
			message = "Missing action params",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	if actionParams.assetId == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RemoveBadgeFromInventory,
			message = "Missing actionParam: assetId",
		}, p2.appPage)
		return
	end

	local assetId = actionParams.assetId

	local localization = p2.dependencies.localization
	local localizeStrings2 = localizeStrings(localization, {
		RemoveBadgeTitle = "Feature.Item.Label.DeleteItemUndercase",
		RemoveBadgeBody = "Feature.Item.Label.DeleteFromInventoryConfirmUndercaseDelete",
	})

	local dispatch = p2.dependencies.dispatch
	dispatch(setCentralOverlay(CentralOverlayType.ConfirmationDialog, {
		title = localizeStrings2.RemoveBadgeTitle,
		body = localizeStrings2.RemoveBadgeBody,
		disablePortal = false,
		onConfirm = function()
			local badgeInfoStore = DataHydration.Badges.getBadgeInfoStore(false)
			badgeInfoStore.removeBadge(tostring(assetId))
			dispatch(closeCentralOverlay())
		end,
		onCancel = function()
			dispatch(closeCentralOverlay())
		end,
	}))
end

return SduiRemoveBadgeFromInventoryAction