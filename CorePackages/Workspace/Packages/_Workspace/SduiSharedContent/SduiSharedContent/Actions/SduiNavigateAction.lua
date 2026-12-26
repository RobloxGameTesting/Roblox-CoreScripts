local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local SduiActionParams = SduiCoreSystem.SduiActionParams
local getStringParam = SduiActionParams.getStringParam

local function SduiNavigateAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.Navigate,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	local stringParam = getStringParam(actionParams, "destination")
	if stringParam == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.Navigate,
			message = "Missing actionParam: destination",
			propName = "destination",
		}, p2.appPage)
		return
	end

	local entry = AppPage[stringParam]
	if entry == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.Navigate,
			message = `Unknown destination: {stringParam}`,
			propName = "destination",
		}, p2.appPage)
		return
	end

	local navigation = p2.dependencies.getNavigation()
	navigation.navigate(entry)
end

return SduiNavigateAction