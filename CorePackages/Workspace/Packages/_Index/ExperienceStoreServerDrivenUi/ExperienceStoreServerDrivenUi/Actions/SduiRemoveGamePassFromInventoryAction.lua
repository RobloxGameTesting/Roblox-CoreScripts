local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local CentralOverlay = require(parent.CentralOverlay)
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local localizeStrings = require(parent.Localization).localizeStrings
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local Signals = require(parent.Signals)
local getSduiPageEntrySnackbarStore = require(parent.SduiSharedUtilities).getSduiPageEntrySnackbarStore

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local FFlagGameItemDetailsHideErrorSnackbarIcon = require(ExperienceStoreServerDrivenUi.Flags.FFlagGameItemDetailsHideErrorSnackbarIcon)

local effects = {}

local function showSnackbarIfRevokeFails(text: string, data)
	local fn = DataHydration.Game.getGamePassStore(false).revokeOwnership(text)

	local key = {}
	local flag = false
	local function stopWatching() -- 1 equivalent call inferred from this helper
		flag = true
		local effect = effects[key]
		effects[key] = nil
		if effect then
			effect()
		end
	end

	local effect = Signals.createEffect(function(p)
		local result = fn(p)
		if result == nil then
			return
		end
		stopWatching() -- inferred equivalent call

		local configKey = data.configKey
		if result.type == "error" and configKey then
			local success, result2 = pcall(function()
				getSduiPageEntrySnackbarStore().show(configKey, {
					title = data.dependencies.localization:Format("Feature.Item.Message.ItemNotDeleted"),
					icon = if FFlagGameItemDetailsHideErrorSnackbarIcon then nil else Foundation.Enums.IconName.X,
				})
			end)
			if not success then
				data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
					name = SduiActionType.RemoveGamePassFromInventory,
					message = tostring(result2),
				}, data.appPage)
			end
		end
	end)
	if flag then
		effect()
	else
		effects[key] = effect
	end
end

local function SduiRemoveGamePassFromInventoryAction(p, _, data)
	local actionParams = p and p.actionParams
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RemoveGamePassFromInventory,
			message = "Missing actionParams",
		}, data.appPage)
		return
	end

	local gamePassId = actionParams.gamePassId
	if gamePassId == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RemoveGamePassFromInventory,
			message = "Missing gamePassId",
		}, data.appPage)
		return
	end

	local localizeStrings2 = localizeStrings(data.dependencies.localization, {
		title = "Feature.Item.Label.DeleteThisItem",
		body = "Feature.Item.Label.DeleteFromInventoryPermanently",
		confirmButtonText = "Feature.Catalog.Action.Delete",
	})

	local dispatch = data.dependencies.dispatch
	dispatch(SetCentralOverlay(CentralOverlayType.ConfirmationDialog, {
		title = localizeStrings2.title,
		body = localizeStrings2.body,
		confirmButtonText = localizeStrings2.confirmButtonText,

		confirmButtonVariant = Foundation.Enums.ButtonVariant.Alert,
		disablePortal = false,
		showCloseButton = true,
		onConfirm = function()
			showSnackbarIfRevokeFails(tostring(gamePassId), data)
			dispatch(CloseCentralOverlay())
		end,
		onCancel = function()
			dispatch(CloseCentralOverlay())
		end,
	}))
end

return SduiRemoveGamePassFromInventoryAction