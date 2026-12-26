local Players = game:GetService("Players")

local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameConnectionsPlayedChipClicked = DiscoveryAnalytics.Events.gameConnectionsPlayedChipClicked

local AppPage = require(parent.RobloxAppEnums).AppPage

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function SduiOpenSocialProofUserListSheetAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSocialProofUserListSheet,
			message = "Missing action params",
		}, p2.appPage)
		return
	end

	local userIds = actionParams.userIds
	if userIds == nil or typeof(userIds) ~= "table" then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSocialProofUserListSheet,
			message = "Missing or invalid userIds",
		}, p2.appPage)
		return
	end

	local sheetTitle = actionParams.sheetTitle

	local universeId = actionParams.universeId
	local placeId = actionParams.placeId
	local totalConnections = actionParams.totalConnections
	local analyticsSource = actionParams.analyticsSource

	if universeId and placeId and totalConnections and analyticsSource then
		local userId = Players.LocalPlayer and Players.LocalPlayer.UserId
		gameConnectionsPlayedChipClicked({
			uid = if userId then tostring(userId) else "",
			universeId = universeId,
			placeId = placeId,
			totalConnections = totalConnections,
		}, analyticsSource)
	end

	local userIds2 = {}
	for _, userId in userIds do
		local userId2 = tonumber(if typeof(userId) == "table" then userId.userId else userId)
		if userId2 then
			table.insert(userIds2, userId2)
		end
	end

	local navigation = p2.dependencies.getNavigation()
	navigation.navigate(AppPage.SocialProofVerticalUserListSheet, {
		extraProps = {
			userIds = userIds2,
			title = sheetTitle,
		},
	})
end

return SduiOpenSocialProofUserListSheetAction