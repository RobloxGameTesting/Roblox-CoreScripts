local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local ExperienceQuestionnaireStoreTypes = require(script.Parent.ExperienceQuestionnaireStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function resolveBase(options) -- 2 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network, options2.baseUrl or UrlBase.APIS
end

local function resolveMutatingNetwork(options) -- 1 equivalent call inferred from this helper
	local options2 = options or {}
	return options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
end

local function get(options, text: string, analyticsKey: string)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = v .. "/experience-questionnaire/v1" .. text,
		analyticsKey = analyticsKey,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

local function post(options, p: string, body, analyticsKey: string)
	local _, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "POST",
		url = v .. "/experience-questionnaire/v1" .. p,
		body = body,
		analyticsKey = analyticsKey,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

local FetchExperienceQuestionnaire = {}

function FetchExperienceQuestionnaire.fetchEligibility(p: number, options)
	return get(options, ("/eligibility/%d"):format(p), "experience-questionnaire.get-eligibility")
end

function FetchExperienceQuestionnaire.fetchMetadataStatus(p: number, options)
	return get(options, ("/metadata/%d/status"):format(p), "experience-questionnaire.get-metadata-status")
end

function FetchExperienceQuestionnaire.fetchActiveResponse(p: number, options)
	return get(options, ("/responses/%d"):format(p), "experience-questionnaire.get-active-response")
end

function FetchExperienceQuestionnaire.fetchLatestQuestionnaire(p: number, options)
	return get(
		options,
		("/questionnaires/%d/latest"):format(p),
		"experience-questionnaire.get-latest-questionnaire"
	)
end

function FetchExperienceQuestionnaire.fetchQuestionnaireById(p: string, options)
	return get(options, "/questionnaires/" .. p, "experience-questionnaire.get-questionnaire-by-id")
end

function FetchExperienceQuestionnaire.fetchLatestSubmission(p: number, options)
	return get(
		options,
		("/responses/%d/submissions/latest"):format(p),
		"experience-questionnaire.get-latest-submission"
	)
end

function FetchExperienceQuestionnaire.saveSubmission(p: number, body, options)
	return post(
		options,
		("/responses/%d/submissions"):format(p),
		body,
		"experience-questionnaire.save-submission"
	)
end

function FetchExperienceQuestionnaire.validateResponses(body, options)
	return post(options, "/responses/validate", body, "experience-questionnaire.validate-responses")
end

function FetchExperienceQuestionnaire.previewSubmission(body, options)
	return post(options, "/responses/preview", body, "experience-questionnaire.preview-submission")
end

return FetchExperienceQuestionnaire