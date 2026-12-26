local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")
local LocalizationService = game:GetService("LocalizationService")

local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue

local throttlingPercentage = game:DefineFastInt("SduiPlayerFriendAddThrottlingHundredthsPercent", 10000)

local function firePlayerFriendAddTelemetry(playerId: string, p, p2)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(nil, p, "tilePos")
		or getActionTelemetryFieldValue(nil, p, "itemPosition")
	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(nil, p, "pageContext")
		or (if p2 then p2.appPage else nil)
	local actionTelemetryFieldValue3 = getActionTelemetryFieldValue(nil, p, "eventContext") or "playerSearch"
	local actionTelemetryFieldValue4 = getActionTelemetryFieldValue(nil, p, "contentType") or "User"
	local actionTelemetryFieldValue5 = getActionTelemetryFieldValue(nil, p, "userSearchSessionId")
	local userSearchSessionId = if actionTelemetryFieldValue5 ~= nil then tostring(actionTelemetryFieldValue5) else nil

	local actionTelemetryFieldValue6 = getActionTelemetryFieldValue(nil, p, "collectionId")
	local actionTelemetryFieldValue7 = getActionTelemetryFieldValue(nil, p, "collectionPosition")

	local collectionData = if p and p.getCollectionData then p.getCollectionData() else nil

	local itemsPerRow = if collectionData then collectionData.itemsPerRow else nil
	local startRowNumber = if collectionData then collectionData.startRowNumber else nil

	local v
	local v2
	local rounded
	if
		typeof(actionTelemetryFieldValue) == "number"
		and actionTelemetryFieldValue > 0
		and typeof(itemsPerRow) == "number"
		and itemsPerRow > 0
	then
		rounded = math.ceil(actionTelemetryFieldValue / itemsPerRow)
		v2 = (actionTelemetryFieldValue - 1) % itemsPerRow + 1
		if typeof(startRowNumber) == "number" then
			v = startRowNumber + rounded - 1
		end
	end

	local actionTelemetryFieldValue8 = getActionTelemetryFieldValue(nil, p, "feedRowNumber") or v

	local actionTelemetryFieldValue9 = getActionTelemetryFieldValue(nil, p, "positionInRow") or v2

	local actionTelemetryFieldValue10 = getActionTelemetryFieldValue(nil, p, "rowInSort") or rounded

	TelemetryService:LogEvent({
		eventName = "playerFriendAdd",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 7, 17 },
		description = "Fired when a player tile friend request is sent in an SDUI collection",
	}, {
		eventContext = actionTelemetryFieldValue3,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = {
			playerId = playerId,
			contentType = actionTelemetryFieldValue4,
			actionType = "RequestFriendship",
			interactionUuid = HttpService:GenerateGUID(false),
			tilePos = actionTelemetryFieldValue,
			pageContext = actionTelemetryFieldValue2,
			userSearchSessionId = userSearchSessionId,
			feedRowNumber = actionTelemetryFieldValue8,
			positionInRow = actionTelemetryFieldValue9,
			rowInSort = actionTelemetryFieldValue10,
			sortId = if actionTelemetryFieldValue6 ~= nil then tostring(actionTelemetryFieldValue6) else nil,
			sortPosition = actionTelemetryFieldValue7,
			locale = LocalizationService.RobloxLocaleId,
		},
	})
end

return firePlayerFriendAddTelemetry