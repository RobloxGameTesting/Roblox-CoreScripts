local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getStringParam = SduiCoreSystem.SduiActionParams.getStringParam

local BuildInspirationPageScopeFields = require(script.Parent.BuildInspirationPageScopeFields)
local getBuildInspirationPageScopeHandler = require(script.Parent.getBuildInspirationPageScopeHandler)

local function SduiOpenBuildInspirationSeeMoreAction(p, _, p2, _)
	local actionParams = p and p.actionParams
	local stringParam = if actionParams then getStringParam(actionParams, "sort") else nil
	if stringParam == nil or string.match(stringParam, "^%s*$") then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenBuildInspirationSeeMore,
			message = "Missing or blank sort",
			propName = "sort",
		}, p2.appPage)
		return
	end

	local buildInspirationPageScopeHandler = getBuildInspirationPageScopeHandler(
		p2,
		BuildInspirationPageScopeFields.OpenSeeMore,
		SduiActionType.OpenBuildInspirationSeeMore
	)
	if buildInspirationPageScopeHandler then
		buildInspirationPageScopeHandler(stringParam)
	end
end

return SduiOpenBuildInspirationSeeMoreAction