local BuildExperience = script:FindFirstAncestor("BuildExperience")

local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local action = {
	AcceptSuggestedRating = "accept_suggested_rating",
	ArchiveGame = "archive_game",
	AudienceChange = "audience_change",
	ExperienceDetailsSave = "experience_details_save",
	Publish = "publish",
	Share = "share",
	UpdateRating = "update_rating",
	VersionDetailsSave = "version_details_save",
}

local stage = {
	RefreshEligibility = "refresh_eligibility",
	RefreshSummary = "refresh_summary",
	SaveAndPublish = "save_and_publish",
	SetAudience = "set_audience",
}

local failureReason = {
	AccountTooNew = "account_too_new",
	AudienceNotPublic = "audience_not_public",
	ContentUnrated = "content_unrated",
	Forbidden = "forbidden",
	RatingRequired = "rating_required",
	RequestFailed = "request_failed",
	Stale = "stale",
}

local context = {
	AudienceBanner = "audience_banner",
	GamesList = "games_list",
	PublishFooter = "publish_footer",
	PublishSnackbar = "publish_snackbar",
	Settings = "settings",
	SuggestedRatingCard = "suggested_rating_card",
}

local function getIsInExperience(): string -- 1 equivalent call inferred from this helper
	return game.GameId == 0 and "false" or "true"
end

local function getEventParameters(action: string, context: string?, eventParameters) -- 3 equivalent calls inferred from this helper
	local eventParameters2 = {
		action = action,
		context = if context ~= nil then context else "unknown",
		isInExperience = getIsInExperience(), -- inferred equivalent call
	}
	if eventParameters ~= nil then
		for k, eventParameter in eventParameters do
			eventParameters2[k] = eventParameter
		end
	end
	return eventParameters2
end

local function sendClick(action: string, p, context: string?, items)
	sendBuildExperienceEvent("CONFIGURATION_ACTION_CLICK", p, getEventParameters(action, context, items)) -- inferred equivalent call
end

local function sendSuccess(action: string, p, context: string?, items)
	sendBuildExperienceEvent(
		"CONFIGURATION_ACTION_SUCCESS",
		p,
		getEventParameters(action, context, items) -- inferred equivalent call
	)
end

local function sendFailure(action: string, p, data, context: string?, items)
	local eventParameters = getEventParameters(action, context, items) -- inferred equivalent call
	eventParameters.reason = data.reason
	local stage = data.stage
	if stage ~= nil then
		eventParameters.stage = stage
	end

	local err = if type(data.error) == "table" then data.error else nil
	local responseCode = if err ~= nil then tonumber(err.responseCode) else nil
	local response = if err ~= nil and type(err.response) == "table" then err.response else nil

	local statusCode = if response ~= nil then tonumber(response.statusCode) else nil
	if responseCode ~= nil then
		eventParameters.errorCode = tostring(responseCode)
	end
	if statusCode ~= nil then
		eventParameters.httpStatus = tostring(statusCode)
	end

	sendBuildExperienceEvent("CONFIGURATION_ACTION_FAILURE", p, eventParameters)
end

local function getChangedFields(flag: boolean, flag2: boolean): string
	if flag and flag2 then
		return "title,description"
	elseif flag then
		return "title"
	end
	return "description"
end

return {
	Action = action,
	Context = context,
	FailureReason = failureReason,
	Stage = stage,
	getChangedFields = getChangedFields,
	getIsInExperience = getIsInExperience,
	sendClick = sendClick,
	sendSuccess = sendSuccess,
	sendFailure = sendFailure,
}