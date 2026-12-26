local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local navigateToDevStoreSeeAll = require(parent.ExperienceStoreServerDrivenUi).navigateToDevStoreSeeAll

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function SduiOpenExperienceStoreSeeAllAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenExperienceStoreSeeAll,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	local universeId = actionParams.universeId
	if typeof(universeId) ~= "string" or universeId == "" then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenExperienceStoreSeeAll,
			message = `Invalid or missing universeId: {tostring(universeId)}`,
			propName = "universeId",
		}, p2.appPage)
		return
	end

	navigateToDevStoreSeeAll(p2.dependencies.getNavigation(), universeId)
end

return SduiOpenExperienceStoreSeeAllAction