local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local AmpUpsell = require(parent.AmpUpsell)
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer

local onAmpWizardCompletion = require(ServerDrivenUi.Actions.onAmpWizardCompletion)

local FFlagLuaAppDismissUnlockUpsell = require(parent.SharedFlags).FFlagLuaAppDismissUnlockUpsell

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local function noopCompletion(_, _) end

local function SduiOpenAmpWizardAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenAmpWizard,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end
	assert(actionParams, "actionParams must exist")

	local featureName = actionParams.featureName
	if featureName == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenAmpWizard,
			message = "Missing actionParam: featureName",
			propName = "featureName",
		}, p2.appPage)
		return
	end

	local entryPointEventCtx = actionParams.entryPointEventCtx
	local nameSpace = actionParams.nameSpace
	local skipFacialAgeEstimationWebLinkModal = actionParams.skipFacialAgeEstimationWebLinkModal

	local dispatch = p2.dependencies.dispatch

	local completion
	if FFlagLuaAppDismissUnlockUpsell then
		completion = onAmpWizardCompletion
	else
		completion = noopCompletion
	end

	dispatch(
		OpenAmpWizardContainer(
			featureName,
			completion,
			nil,
			entryPointEventCtx,
			nil,
			nameSpace,
			skipFacialAgeEstimationWebLinkModal
		)
	)
end

return SduiOpenAmpWizardAction