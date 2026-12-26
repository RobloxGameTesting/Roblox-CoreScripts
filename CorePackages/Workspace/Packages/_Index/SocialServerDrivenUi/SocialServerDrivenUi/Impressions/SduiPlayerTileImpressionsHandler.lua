local TelemetryService = game:GetService("TelemetryService")
local LocalizationService = game:GetService("LocalizationService")

local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors

local throttlingPercentage = game:DefineFastInt("SduiPlayerTileImpressionsThrottlingHundredthsPercent", 10000)

local function SduiPlayerTileImpressionsHandler(player, list, list2, data, value: number?)
	if not data then
		player.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.FailedToLogPlayerTileImpressions,
			{ name = "SduiPlayerTileImpressionsHandler", message = "Missing collectionAnalyticsData" },
			player.appPage
		)
		return
	end

	if #list == 0 or #list2 == 0 then
		return
	end

	local list3 = {}
	local playerIds = {}
	local playerNames = {}
	local list4 = {}
	local itemsPerRow = data.itemsPerRow

	for _, item in list do
		local item2 = list2[item]
		local playerId = if item2 then item2.playerId else nil
		if playerId == nil then
			continue
		end

		table.insert(list3, item)
		table.insert(playerIds, playerId)
		table.insert(playerNames, item2.playerName or item2.name or item2.username or "")
		if typeof(value) == "number" and typeof(itemsPerRow) == "number" and itemsPerRow > 0 then
			table.insert(list4, value + math.ceil(item / itemsPerRow) - 1)
		end
	end

	if #playerIds == 0 then
		return
	end

	local userSearchSessionId = data.userSearchSessionId

	TelemetryService:LogEvent({
		eventName = "playerTileImpressions",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 7, 17 },
		description = "Fired when player tiles are visible in an SDUI collection",
	}, {
		eventContext = data.eventContext or "playerSearch",
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = {
			tilePos = table.concat(list3, ","),
			playerId = table.concat(playerIds, ","),
			playerName = table.concat(playerNames, ","),
			userSearchSessionId = if userSearchSessionId ~= nil then tostring(userSearchSessionId) else nil,
			sortId = if data.collectionId ~= nil then tostring(data.collectionId) else nil,

			sortPosition = data.collectionPosition,
			pageContext = data.pageContext or player.appPage,
			rowInSort = if #list4 > 0 then table.concat(list4, ",") else nil,
			locale = LocalizationService.RobloxLocaleId,
		},
	})
end

return SduiPlayerTileImpressionsHandler