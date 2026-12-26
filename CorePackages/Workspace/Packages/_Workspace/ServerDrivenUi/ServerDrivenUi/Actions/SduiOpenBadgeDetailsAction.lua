local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local IXPService = game:GetService("IXPService")
local parent = ServerDrivenUi.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local FFlagLuaAppBadgeDetailsEnabled = require(parent.SharedFlags).FFlagLuaAppBadgeDetailsEnabled
local fetchBadgeDetailsPage = require(parent.Badges).fetchBadgeDetailsPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer

local FFlagLuaAppBadgeDetailsLogExposure = require(parent.SharedFlags).FFlagLuaAppBadgeDetailsLogExposure
local FStringLuaAppBadgeDetailsIxpLayer = require(parent.SharedFlags).FStringLuaAppBadgeDetailsIxpLayer

local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local result = UrlBuilder.fromString("www:badges")()

local function SduiOpenBadgeDetailsAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenBadgeDetails,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	if actionParams.badgeId == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenBadgeDetails,
			message = "Missing actionParam: badgeId",
		}, p2.appPage)
		return
	end

	if FFlagLuaAppBadgeDetailsLogExposure then
		IXPService:LogFlagLinkedUserLayerExposure(FStringLuaAppBadgeDetailsIxpLayer)
	end

	if FFlagLuaAppBadgeDetailsEnabled then
		local loadTimer = SduiLoadTimer.createLoadTimer("BadgeDetails")
		loadTimer.start("navigate")

		fetchBadgeDetailsPage(actionParams.badgeId, loadTimer)

		local v = {
			name = AppPage.BadgeDetails,
			extraProps = {
				badgeId = actionParams.badgeId,
				pageTimer = loadTimer,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			p2.dependencies.dispatch(NavigateDown(v))
		end
	else
		local detail = `{result}/{actionParams.badgeId}`
		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
			extraProps = {
				title = actionParams.titleText,
				transitionAnimation = "SlideInFromRight",
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			p2.dependencies.dispatch(NavigateDown(v))
		end
	end
end

return SduiOpenBadgeDetailsAction