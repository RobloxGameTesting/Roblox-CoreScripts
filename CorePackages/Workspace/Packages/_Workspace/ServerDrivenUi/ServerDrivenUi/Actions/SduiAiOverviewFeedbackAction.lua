local HttpService = game:GetService("HttpService")

local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local CentralOverlay = require(parent.CentralOverlay)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local UserSignals = require(parent.UserSignals)

local ButtonVariant = Foundation.Enums.ButtonVariant
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local PostSendUserSignal = UserSignals.PostSendUserSignal
local UserSignalTypes = UserSignals.UserSignalTypes

local aiOverviewSentiment = DiscoveryAnalytics.Events.aiOverviewSentiment
local aiOverviewExplicitFeedback = DiscoveryAnalytics.Events.aiOverviewExplicitFeedback

local AiOverviewSentiment = DiscoveryAnalytics.Constants.AiOverviewSentiment

local sentimentSet = {
	[AiOverviewSentiment.ThumbsUp] = true,
	[AiOverviewSentiment.ThumbsDown] = true,
}

local function reportInvalidParam(p, message: string, propName: string?) -- 2 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.AiOverviewFeedback,
		message = message,
		propName = propName,
	}, p.appPage)
end

local function sendUserSignal(p, networking, id: string, productSurface: string, p2, value)
	local success, result = pcall(function()
		PostSendUserSignal(networking, { stringValue = HttpService:JSONEncode(value) }, {
			id = id,
			assetType = UserSignalTypes.AssetType.PowerSearch,
			signalOrigin = {
				productSurface = productSurface,
				topicId = "PowerSearch",
				subIds = { "PowerSearch" },
			},
		}, UserSignalTypes.SignalValueType.String, p2):catch(function(message)
			p.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
				name = SduiActionType.AiOverviewFeedback,
				message = tostring(message),
			}, p.appPage)
		end)
	end)

	if not success then
		p.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
			name = SduiActionType.AiOverviewFeedback,
			message = tostring(result),
		}, p.appPage)
	end
end

local function SduiAiOverviewFeedbackAction(p, p2, p3, _)
	local actionParams = if p then p.actionParams else nil
	if actionParams == nil then
		reportInvalidParam(p3, "Missing actionParams") -- inferred equivalent call
		return
	end

	local sentiment = actionParams.sentiment
	if typeof(sentiment) ~= "string" or not sentimentSet[sentiment] then
		reportInvalidParam(p3, `Invalid or missing sentiment: {tostring(sentiment)}`, "sentiment") -- inferred equivalent call
		return
	end

	local productSurface = actionParams.productSurface
	local productSurface2 =
		if typeof(productSurface) == "string" and productSurface ~= "" then productSurface else "Unknown"

	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("searchSessionId", p2) or ""
	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("searchQuery", p2) or ""
	local analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors("universeIds", p2)
	local appPage = p3.appPage
	local networking = p3.dependencies.networking

	sendUserSignal(
		p3,
		networking,
		analyticsFieldInAncestors,
		productSurface2,
		UserSignalTypes.SignalType.AiOverviewSentiment,
		{
			sentiment = sentiment,
			query = analyticsFieldInAncestors2,
			universe_ids = analyticsFieldInAncestors3,
		}
	)

	p3.dependencies.dispatch(SetCentralOverlay(CentralOverlayType.TextFeedbackFormModal, {
		dialogTitle = actionParams.dialogTitle or "",
		dialogText = actionParams.dialogText,
		placeholderText = actionParams.placeholderText,
		buttonVariant = ButtonVariant.Emphasis,
		showTermsOfUseDisclaimer = true,
		onSubmit = function(p: string)
			sendUserSignal(
				p3,
				networking,
				analyticsFieldInAncestors,
				productSurface2,
				UserSignalTypes.SignalType.AiOverviewExplicitFeedback,
				{
					sentiment = sentiment,
					feedback_text = p,
					query = analyticsFieldInAncestors2,
				}
			)

			aiOverviewExplicitFeedback({
				sentiment = sentiment,
				searchSessionId = analyticsFieldInAncestors,
				query = analyticsFieldInAncestors2,
				didSubmit = true,
				feedbackText = p,
			}, appPage)
		end,
		onClose = function(flag: boolean?)
			if flag then
				return
			end

			sendUserSignal(
				p3,
				networking,
				analyticsFieldInAncestors,
				productSurface2,
				UserSignalTypes.SignalType.AiOverviewExplicitFeedback,
				{
					sentiment = sentiment,
					feedback_text = "",
					query = analyticsFieldInAncestors2,
				}
			)

			aiOverviewExplicitFeedback({
				sentiment = sentiment,
				searchSessionId = analyticsFieldInAncestors,
				query = analyticsFieldInAncestors2,
				didSubmit = false,
			}, appPage)
		end,
	}))

	aiOverviewSentiment({
		sentiment = sentiment,
		searchSessionId = analyticsFieldInAncestors,
		query = analyticsFieldInAncestors2,
		universeIds = analyticsFieldInAncestors3,
	}, appPage)
end

return SduiAiOverviewFeedbackAction