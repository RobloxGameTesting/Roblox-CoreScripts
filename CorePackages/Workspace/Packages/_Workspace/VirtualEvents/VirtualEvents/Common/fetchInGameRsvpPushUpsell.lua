local HttpService = game:GetService("HttpService")

local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent

local NotificationsUpsell = require(parent.NotificationsUpsell)
local Promise = require(parent.Promise)
local UrlBuilder = require(parent.UrlBuilder)
local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local InGameRsvpPushUpsellTypes = require(VirtualEvents.Common.InGameRsvpPushUpsellTypes)
local logger = require(VirtualEvents.logger)
local FIntInGameRsvpPushUpsellTimeoutMs = require(VirtualEvents.Flags.FIntInGameRsvpPushUpsellTimeoutMs)

local promptType = {
	OsPrompt = "PushNotificationsUpsellInGameOsPrompt",
	Settings = "PushNotificationsUpsellInGameSettings",
}

local list = { "title", "body", "confirm" }

local FetchInGameRsvpPushUpsell = {}

FetchInGameRsvpPushUpsell.PromptType = promptType

function FetchInGameRsvpPushUpsell._sendRequest(p, callback)
	local internal = HttpService:RequestInternal(p)
	internal:Start(function(_, p)
		callback(p)
	end)
end
function FetchInGameRsvpPushUpsell._buildClientAttributes()
	return NotificationsUpsell.PushPermissionClientAttributes.build()
end

local function getPromptsUrl(value): string
	local result = urlBuilder.new({
		base = UrlBase.APIS,
		path = "modals-api/v1/prompts",
		query = {
			entryPoint = "InExperienceEventRsvpGoing",
			promptStyle = "Modal",
		},
	})()
	local urlEncode = HttpService:UrlEncode(HttpService:JSONEncode(value))
	return `{result}&clientAttributes={urlEncode}`
end

local function asTable(p) -- 4 equivalent calls inferred from this helper
	return if type(p) == "table" then p else nil
end

local function readTranslations(p)
	local translations = {}
	local tbl = asTable(p) -- inferred equivalent call
	local tbl2 = asTable(if tbl then tbl.translations or tbl.Translations else nil) -- inferred equivalent call
	if tbl2 then
		for k, translation in tbl2 do
			if type(k) == "string" and type(translation) == "string" then
				translations[k] = translation
			end
		end
	end
	return translations
end

local function parsePrompt(result)
	local tbl = asTable(result) -- inferred equivalent call
	local tbl2 = asTable(if tbl then tbl.customPrompts else nil) -- inferred equivalent call
	if tbl2 == nil then
		return nil
	end

	for _, path in { "OsPrompt", "Settings" } do
		local promptType2 = promptType[path]
		local entry = tbl2[promptType2]
		if entry ~= nil then
			local translations = readTranslations(entry)

			for _, item in list do
				if translations[item] == nil or translations[item] == "" then
					logger:warning("In-game RSVP push upsell {} has no {} translation", promptType2, item)
					return nil
				end
			end
			return {
				promptType = promptType2,
				path = path,
				translations = translations,
			}
		end
	end
	return nil
end

local function request(url: string, method: string, body: string?) -- 2 equivalent calls inferred from this helper
	return Promise.new(function(resolve, reject)
		FetchInGameRsvpPushUpsell._sendRequest({
			Url = url,
			Method = method,
			Headers =
				if method == "POST" then { ["Content-Type"] = "application/json" } else { Accept = "application/json" },
			Body = body,
		}, function(p)
			local statusCode = p.StatusCode

			local v
			if method == "POST" then
				v = typeof(statusCode) == "number" and statusCode >= 200 and statusCode < 300
			else
				v = statusCode == 200
			end
			if v then
				resolve(p)
			else
				reject(`{method} {url} failed: {tostring(p.StatusCode)}`)
			end
		end)
	end)
end

function FetchInGameRsvpPushUpsell.fetch()
	return Promise.new(function(resolve)
		local flag = false
		local function settle(p) -- 2 equivalent calls inferred from this helper
			if not flag then
				flag = true
				resolve(p)
			end
		end

		task.delay(FIntInGameRsvpPushUpsellTimeoutMs / 1000, function()
			if not flag then
				logger:warning(
					"In-game RSVP push upsell request timed out after {} ms",
					FIntInGameRsvpPushUpsellTimeoutMs
				)
				settle(nil) -- inferred equivalent call
			end
		end)

		FetchInGameRsvpPushUpsell._buildClientAttributes()
			:andThen(function(items)
				if next(items) == nil then
					return nil
				end
				return request(getPromptsUrl(items), "GET"):andThen(function(p) -- inferred equivalent call
					local success, result = pcall(function()
						return HttpService:JSONDecode(p.Body)
					end)
					if not success then
						return Promise.reject("invalid prompts response")
					end
					return parsePrompt(result)
				end)
			end)
			:andThen(settle, function(err)
				if not flag then
					logger:warning("In-game RSVP push upsell request failed: {}", tostring(err))
					settle(nil) -- inferred equivalent call
				end
			end)
	end)
end

local function postPromptEvent(path: string, p: string)
	local url = urlBuilder.new({
		base = UrlBase.APIS,
		path = path,
	})()
	local body = HttpService:JSONEncode({
		promptType = p,
		promptId = p,
	})
	request(url, "POST", body):catch(function(err) -- inferred equivalent call
		logger:warning("In-game RSVP push upsell event failed: {}", tostring(err))
	end)
end

function FetchInGameRsvpPushUpsell.reportImpression(p: string)
	postPromptEvent("modals-api/v1/prompts/impression", p)
end

function FetchInGameRsvpPushUpsell.reportDismiss(p: string)
	postPromptEvent("modals-api/v1/prompts/dismiss", p)
end

return FetchInGameRsvpPushUpsell