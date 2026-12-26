local RunService = game:GetService("RunService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Http = require(parent.Http)
local Url = Http.Url
local HttpClient = require(parent.HttpClient)
local Types = require(InExperienceShop.Types)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)
local parseGamePassTrialAvailabilities = require(script.Parent.parseGamePassTrialAvailabilities)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function emptyAvailabilities()
	return { available = {}, active = {}, redeemed = {} }
end

local function trialAvailabilitiesUrl(p: number): string -- 1 equivalent call inferred from this helper
	return `{Url.APIS_URL}game-passes/v1/universes/{p}/trial-availabilities`
end

local function fetchGamePassTrialAvailabilities(p: number)
	if FFlagLuaAppEnableGamePassFreeTrials and RunService:IsStudio() and game.GameId == 0 then
		ShopDebugLogger.logLazy(function()
			return "fetchGamePassTrialAvailabilities: skipped unpublished Studio universeId=" .. tostring(p)
		end)
		return Promise.resolve(emptyAvailabilities())
	end

	local fetched = fetch({
		method = "GET",
		url = trialAvailabilitiesUrl(p), -- inferred equivalent call
		analyticsKey = "game-pass-trial-availabilities.get",
		decode = function(p)
			if typeof(p) ~= "table" or typeof(p.trialAvailabilities) ~= "table" then
				error("fetchGamePassTrialAvailabilities: malformed response, expected { trialAvailabilities = ... }")
			end
			return parseGamePassTrialAvailabilities(p.trialAvailabilities)
		end,
	})
	return asPromise(fetched)
end

return { fetchGamePassTrialAvailabilities = fetchGamePassTrialAvailabilities }