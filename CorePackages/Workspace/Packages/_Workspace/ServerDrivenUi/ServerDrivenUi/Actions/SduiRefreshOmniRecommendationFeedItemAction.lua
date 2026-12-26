local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local refreshOmniRecommendationFeedItem = require(ServerDrivenUi.Actions.refreshOmniRecommendationFeedItem)
local refreshHomePageFeedItem = require(parent.Home.refreshHomePageFeedItem)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage
local FFlagSduiRefreshFeedItemIsOmissionExpected = SharedFlags.FFlagSduiRefreshFeedItemIsOmissionExpected

local function reportInvalidActionParams(p, message: string, propName: string?) -- 6 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.RefreshOmniRecommendationFeedItem,
		message = message,
		propName = propName,
	}, p.appPage)
end

local function SduiRefreshOmniRecommendationFeedItemAction(p, _, p2)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		reportInvalidActionParams(p2, "Missing actionParams") -- inferred equivalent call
		return
	end
	assert(actionParams, "actionParams must exist")

	local topicId = actionParams.topicId
	if typeof(topicId) ~= "string" or topicId == "" then
		reportInvalidActionParams(p2, `Invalid or missing topicId: {topicId}`, "topicId") -- inferred equivalent call
		return
	end

	local feedItemKey = actionParams.feedItemKey
	if typeof(feedItemKey) ~= "string" or feedItemKey == "" then
		reportInvalidActionParams(p2, `Invalid or missing feedItemKey: {feedItemKey}`, "feedItemKey") -- inferred equivalent call
		return
	end

	local requestIntent = actionParams.requestIntent
	if typeof(requestIntent) ~= "string" or requestIntent == "" then
		reportInvalidActionParams(p2, `Invalid requestIntent: {requestIntent}`, "requestIntent") -- inferred equivalent call
	end

	local contextFeatures

	local selectedOption = actionParams.selectedOption
	if selectedOption ~= nil then
		if typeof(selectedOption) ~= "string" or selectedOption == "" then
			reportInvalidActionParams(p2, `Invalid selectedOption: {selectedOption}`, "selectedOption") -- inferred equivalent call
		else
			contextFeatures = { selected_option = selectedOption }
		end
	end

	local v
	if FFlagSduiRefreshFeedItemIsOmissionExpected then
		local isOmissionExpected = actionParams.isOmissionExpected
		if isOmissionExpected ~= nil and typeof(isOmissionExpected) ~= "boolean" then
			reportInvalidActionParams(p2, `Invalid isOmissionExpected: {isOmissionExpected}`, "isOmissionExpected") -- inferred equivalent call
		else
			v = isOmissionExpected
		end
	end

	if FFlagLuaAppEnableSduiHomePage then
		return refreshHomePageFeedItem(topicId, feedItemKey, requestIntent, function(a, b)
			p2.dependencies.logger.reportError(a, b, p2.appPage)
		end, {
			contextFeatures = contextFeatures,
			isOmissionExpected = if FFlagSduiRefreshFeedItemIsOmissionExpected then v else nil,
		})
	end

	return refreshOmniRecommendationFeedItem(
		p2.dependencies.networking,
		p2.appPage,
		topicId,
		feedItemKey,
		requestIntent,
		function(a, b)
			p2.dependencies.logger.reportError(a, b, p2.appPage)
		end,
		{ contextFeatures = contextFeatures }
	)
end

return SduiRefreshOmniRecommendationFeedItemAction