local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function SduiOpenSeeAllAction(p, _, p2)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSeeAll,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	local collectionId = tostring(actionParams.collectionId)
	if collectionId == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSeeAll,
			message = `Missing collectionId: {collectionId}`,
			propName = "collectionId",
		}, p2.appPage)
		return
	end
	local collectionPosition = actionParams.collectionPosition
	local isHome = p2.appPage == "Home"

	p2.dependencies.gameAnalytics.reportSeeAllWithId(
		collectionId,
		actionParams.gameSetTargetId,
		collectionPosition
	)

	local v = {
		name = AppPage.GamesList,
		detail = collectionId,
		extraProps = {
			sortPageId = tostring(collectionId),
			sortName = collectionId,
			pageContext = p2.appPage,
			isOmni = isHome,
			sortIndex = if isHome then tonumber(collectionPosition) else nil,
		},
	}
	if FFlagSignalsNavP3Dispatch then
		navigationCommands.down(navigationCommands.fromLegacyPage(v))
	else
		p2.dependencies.dispatch(navigateDown(v))
	end
end

return SduiOpenSeeAllAction