local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SocialUpsell = require(parent.SocialUpsell)

local startFacialAgeEstimation = SocialUpsell.Thunks.startFacialAgeEstimation
local SocialUpsellType = SocialUpsell.Enums.SocialUpsellType
local UpsellEntrySurfaceType = SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType

local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local function SduiOpenFacialAgeEstimationAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenFacialAgeEstimation,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	local source = actionParams.source
	if source == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenFacialAgeEstimation,
			message = "Missing actionParam: source",
			propName = "source",
		}, p2.appPage)
	end
	local text
	if source == AppPage.ProfilePlatform then
		text = SocialUpsellType.FacialAgeEstimation .. UpsellEntrySurfaceType.ProfileCompletion
	else
		text = SocialUpsellType.FacialAgeEstimation .. UpsellEntrySurfaceType.Unknown
	end

	local dispatch = p2.dependencies.dispatch
	dispatch(startFacialAgeEstimation(text, nil, nil, source, false))
end

return SduiOpenFacialAgeEstimationAction