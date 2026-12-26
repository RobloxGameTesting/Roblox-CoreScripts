local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent
local HttpService = game:GetService("HttpService")

local Url = require(parent.Http).Url

local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local function fetchInlineSurvey(callback, p)
	local text = string.format(
		"%s%s?eventType=%s&surveyType=inline",
		Url.APIS_URL,
		"v1/survey",
		HttpService:UrlEncode(p)
	)
	return callback(text, "GET"):andThen(function(p)
		return p.responseBody
	end)
end

local function submitSurveyResponse(callback, value)
	return callback(Url.APIS_URL .. "v1/survey/response", "POST", { postBody = HttpService:JSONEncode(value) }):andThen(function(p)
		return p.responseBody
	end)
end

return {
	fetchInlineSurvey = fetchInlineSurvey,
	submitSurveyResponse = submitSurveyResponse,
}