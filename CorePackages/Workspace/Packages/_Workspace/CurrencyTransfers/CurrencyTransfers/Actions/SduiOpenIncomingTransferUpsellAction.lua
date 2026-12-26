local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local IncomingTransferHomepagePromptDismiss = require(CurrencyTransfers.Utils.IncomingTransferHomepagePromptDismiss)

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FFlagSduiDismissPromptPageScope = SharedFlags.FFlagSduiDismissPromptPageScope

local function parseTransferRequestIdFromUrl(url: string): string?
	local lowerUrl = string.lower(url)

	local start = string.find(lowerUrl, "transferrequestid=", 1, true)
	if not start then
		return nil
	end
	local text = string.sub(url, start + 18)
	local start2 = string.find(text, "&", 1, true)
	local text2 = if start2 then string.sub(text, 1, start2 - 1) else text
	if text2 == "" then
		return nil
	end
	return text2
end

local function resolveTransferId(actionParams) -- 1 equivalent call inferred from this helper
	local transferId = actionParams.transferId
	if typeof(transferId) == "string" and transferId ~= "" then
		return transferId
	end
	local url = actionParams.url
	if typeof(url) == "string" and url ~= "" then
		return parseTransferRequestIdFromUrl(url)
	end
	return nil
end

local function SduiOpenIncomingTransferUpsellAction(p, _, data)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenIncomingTransferUpsell,
			message = "Missing actionParams",
		}, data.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	local transferId = resolveTransferId(actionParams) -- inferred equivalent call
	if transferId == nil then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenIncomingTransferUpsell,
			message = "Invalid or missing transferId (set transferId or url with transferrequestid)",
			propName = "transferId",
		}, data.appPage)
		return
	end

	local promptType = actionParams.promptType
	if typeof(promptType) ~= "string" then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenIncomingTransferUpsell,
			message = `Invalid or missing promptType: {promptType}`,
			propName = "promptType",
		}, data.appPage)
		return
	end

	local promptId = actionParams.promptId
	if promptId ~= nil and typeof(promptId) ~= "string" then
		data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenIncomingTransferUpsell,
			message = `Invalid promptId: {promptId}`,
			propName = "promptId",
		}, data.appPage)
		return
	end

	local networking = data.dependencies.networking

	local callbacks = IncomingTransferHomepagePromptDismiss.createCallbacks({
		networking = networking,
		promptId = promptId,
		optimisticHidePromptType = promptType,
		onReportPromptDismissFailed = function(player)
			data.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
				name = SduiActionType.OpenIncomingTransferUpsell,
				message = "reportPromptDismiss failed: " .. SduiParseHelpers.stringifyValue(player),
			}, data.appPage)
		end,
		configKey = if FFlagSduiDismissPromptPageScope then data.configKey else nil,
	})

	local v = {
		name = AppPage.TransferRobuxFlow,
		extraProps = {
			direction = "receive",
			transferId = transferId,
			onPromptOptimisticHide = callbacks.optimisticHide,
			onPromptDismissCommitted = callbacks.commitDismiss,
		},
	}

	if FFlagSignalsNavP3Dispatch then
		navigationCommands.down(navigationCommands.fromLegacyPage(v))
	else
		data.dependencies.dispatch(NavigateDown(v))
	end
end

return SduiOpenIncomingTransferUpsellAction