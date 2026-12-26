local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local reportPromptDismiss = require(SduiSharedContent.Actions.reportPromptDismiss)

local function SduiDismissPromptAction(player, _, p)
	local actionParams = player and player.actionParams or nil
	if actionParams == nil then
		p.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "DismissPrompt", message = "Missing actionParams" },
			p.appPage
		)
		return
	end

	assert(actionParams, "actionParams must exist")

	local promptType = actionParams.promptType
	if typeof(promptType) ~= "string" then
		p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "DismissPrompt",
			message = `Invalid or missing promptType: {promptType}`,
			propName = "promptType",
		}, p.appPage)
		return
	end

	local promptId = actionParams.promptId
	if promptId ~= nil and typeof(promptId) ~= "string" then
		p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = "DismissPrompt",
			message = `Invalid promptId: {promptId}`,
			propName = "promptId",
		}, p.appPage)
		return
	end

	local sduiApiStore = getSduiApiStore()
	local configKeys = sduiApiStore.dismissEntry(promptType)

	local networking = p.dependencies.networking

	reportPromptDismiss(networking, promptType, promptId)
		:andThen(function()
			for _, configKey in configKeys do
				sduiApiStore.refreshFromApi({
					configKey = configKey,
					loadTimer = SduiLoadTimer.createLoadTimer(configKey),
				})
			end
		end)
		:catch(function(err)
			p.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
				name = "DismissPrompt",
				message = "reportPromptDismiss failed: " .. SduiParseHelpers.stringifyValue(err),
			}, p.appPage)
		end)
end

return SduiDismissPromptAction