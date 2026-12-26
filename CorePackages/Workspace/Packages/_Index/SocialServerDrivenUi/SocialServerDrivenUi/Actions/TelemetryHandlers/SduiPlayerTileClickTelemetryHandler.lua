local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")
local LocalizationService = game:GetService("LocalizationService")

local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue
local calculateRowPositionFields = require(parent.UnifiedLogging).calculateRowPositionFields

local throttlingPercentage = game:DefineFastInt("SduiPlayerTileClickThrottlingHundredthsPercent", 10000)

local function SduiPlayerTileClickTelemetryHandler(player, p, p2)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(player, p, "profileType")
	if actionTelemetryFieldValue ~= nil and actionTelemetryFieldValue ~= "User" then
		return
	end

	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(player, p, "playerId")
	if actionTelemetryFieldValue2 == nil then
		return
	end

	local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(player, p, "tilePos")
		or getActionTelemetryFieldValue(player, p, "itemPosition")
	local actionTelemetryFieldValue4 = getActionTelemetryFieldValue(player, p, "userSearchSessionId")
	local userSearchSessionId = if actionTelemetryFieldValue4 ~= nil then tostring(actionTelemetryFieldValue4) else nil

	local actionTelemetryFieldValue5 = getActionTelemetryFieldValue(player, p, "collectionId")
	local actionTelemetryFieldValue6 = getActionTelemetryFieldValue(player, p, "collectionPosition")

	local collectionData = if p and p.getCollectionData then p.getCollectionData() else nil

	local itemsPerRow = if collectionData then collectionData.itemsPerRow else nil
	local startRowNumber = if collectionData then collectionData.startRowNumber else nil
	local rowPositionFields = calculateRowPositionFields(actionTelemetryFieldValue3, itemsPerRow, startRowNumber)

	local actionTelemetryFieldValue7 = getActionTelemetryFieldValue(player, p, "feedRowNumber")
		or (if rowPositionFields.rowOnPage ~= -1 then rowPositionFields.rowOnPage else nil)
	local actionTelemetryFieldValue8 = getActionTelemetryFieldValue(player, p, "positionInRow")
		or (if rowPositionFields.positionInRow ~= -1 then rowPositionFields.positionInRow else nil)
	local actionTelemetryFieldValue9 = getActionTelemetryFieldValue(player, p, "rowInSort")
		or (if rowPositionFields.rowInSort ~= -1 then rowPositionFields.rowInSort else nil)

	TelemetryService:LogEvent({
		eventName = "playerTileClick",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 7, 17 },
		description = "Fired when a player tile is clicked in an SDUI collection",
	}, {
		eventContext = getActionTelemetryFieldValue(player, p, "eventContext") or "playerSearch",

		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = {
			playerId = actionTelemetryFieldValue2,
			tilePos = actionTelemetryFieldValue3,
			contentType = getActionTelemetryFieldValue(player, p, "contentType") or "User",
			actionType = "OpenProfile",

			pageContext = getActionTelemetryFieldValue(player, p, "pageContext") or p2.appPage,
			interactionUuid = HttpService:GenerateGUID(false),
			locale = LocalizationService.RobloxLocaleId,
			userSearchSessionId = userSearchSessionId,
			feedRowNumber = actionTelemetryFieldValue7,
			positionInRow = actionTelemetryFieldValue8,
			rowInSort = actionTelemetryFieldValue9,
			sortId = if actionTelemetryFieldValue5 ~= nil then tostring(actionTelemetryFieldValue5) else nil,
			sortPosition = actionTelemetryFieldValue6,
		},
	})
end

return SduiPlayerTileClickTelemetryHandler