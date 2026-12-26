local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local fetchBadgeDetailsPage = require(parent.Badges).fetchBadgeDetailsPage
local getIsBadgeDetailsSheetOpen = require(parent.Badges).BadgeDetailsSheetState.getIsBadgeDetailsSheetOpen
local FFlagEnableGroupAnnouncementReporting = require(parent.SharedFlags).FFlagEnableGroupAnnouncementReporting
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function SduiOpenAbuseReportAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenAbuseReport,
			message = "Missing action params",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	if actionParams.targetId == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenAbuseReport,
			message = "Missing actionParam: targetId",
		}, p2.appPage)
		return
	end

	if actionParams.abuseVector == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenAbuseReport,
			message = "Missing actionParam: abuseVector",
		}, p2.appPage)
		return
	end

	local targetId = actionParams.targetId
	local abuseVector = actionParams.abuseVector

	local assetTypeName = actionParams.assetTypeName
	local universeId = actionParams.universeId
	local groupId
	if FFlagEnableGroupAnnouncementReporting and abuseVector == AbuseVector.GroupAnnouncement then
		if type(targetId) ~= "string" or targetId == "" then
			p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
				name = SduiActionType.OpenAbuseReport,
				message = "Group announcement reports require a nonempty targetId",
			}, p2.appPage)
			return
		end

		local actionParamsGroupId = actionParams.groupId
		if type(actionParamsGroupId) ~= "string" or actionParamsGroupId == "" then
			p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
				name = SduiActionType.OpenAbuseReport,
				message = "Group announcement reports require a nonempty groupId",
			}, p2.appPage)
			return
		end
		groupId = actionParamsGroupId
	end

	local dispatch = p2.dependencies.dispatch

	local isBadgeDetailsSheetOpen = p2.appPage == "BadgeDetails" and getIsBadgeDetailsSheetOpen()

	if isBadgeDetailsSheetOpen then
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back()
		else
			dispatch(NavigateBack())
		end
	end

	local badgeId = if isBadgeDetailsSheetOpen then targetId else nil
	local v = {
		abuseVector = abuseVector,
		targetId = targetId,
		custom = {
			assetTypeName = assetTypeName,
			universeId = universeId,
		},
		onClose = function()
			dispatch(closeCentralOverlay())

			if badgeId then
				local loadTimer = SduiLoadTimer.createLoadTimer("BadgeDetails")
				loadTimer.start("navigate")
				fetchBadgeDetailsPage(badgeId, loadTimer)

				local v = {
					name = AppPage.BadgeDetails,
					extraProps = {
						badgeId = badgeId,
						pageTimer = loadTimer,
					},
				}
				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					dispatch(NavigateDown(v))
				end
			end
		end,
	}
	if groupId then
		v.attributes = { targetId = targetId, groupId = groupId }

		v.analyticsTargetId = targetId
		v.targetId = nil
	end
	dispatch(OpenDynamicAbuseReport(v))
end

return SduiOpenAbuseReportAction