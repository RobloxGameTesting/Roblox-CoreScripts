local HttpService = game:GetService("HttpService")

local Package = script.Parent.Parent
local HttpRequest = require(Package.HttpRequest)
local SharedFlags = require(Package.SharedFlags)
local Url = require(Package.CoreScriptsCommon).Url

local parent = script.Parent
local PlatformLeaderboardTypes = require(parent.PlatformLeaderboardTypes)

local text = Url.APIS_URL .. "platform-leaderboards-api"
local GameId = game.GameId
local text2 = `{text}/v1/rcc/universes/{GameId}/leaderboard`
local LeaderboardType = PlatformLeaderboardTypes.LeaderboardType
local maxRetryCount = game:DefineFastInt("PlatformLeaderboardFetcherHttpRetryCount", 0)
local defineFastInt = game:DefineFastInt("PlatformLeaderboardFetcherDefaultCount", 100)
local defineFastFlag = game:DefineFastFlag("PlatformLeaderboardDisplayNameEnabled", false)

local defineFastFlag2 = game:DefineFastFlag("PlatformLeaderboardBadgeMetadataEnabled", false)
local FFlagPlatformLeaderboardDebugLogging = SharedFlags.FFlagPlatformLeaderboardDebugLogging

local config = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
	maxRetryCount = maxRetryCount,
})

local function get(text: string)
	local success, result, v = pcall(function()
		return config(text, "GET"):await()
	end)
	if not success or not result then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher request failed")
		end
		return false, nil
	end
	if typeof(v) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed response")
		end
		return false, nil
	end
	local body = v.Body or v.responseBody
	if typeof(body) == "string" then
		local success2, result2 = pcall(HttpService.JSONDecode, HttpService, body)
		if success2 then
			return true, result2
		end
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher: JSON decode failed:", tostring(result2))
		end
		return false, nil
	end

	return true, body
end

local function formatEntry(score)
	if typeof(score) ~= "table" then
		return nil
	end

	local userId = score.userId
	local score2 = score.score
	if userId == nil or score2 == nil then
		return nil
	end

	local userId2 = tonumber(userId)
	local score3 = tonumber(score2)
	if userId2 == nil or score3 == nil then
		return nil
	end

	local rank = score.rank
	local rank2 = if rank ~= nil then tonumber(rank) else nil
	local displayName
	if defineFastFlag then
		displayName = if typeof(score.displayName) == "string" then score.displayName else nil
	end
	local isVerified
	local hasRobloxSubscription
	if defineFastFlag2 then
		isVerified = if typeof(score.isVerified) == "boolean" then score.isVerified else nil
		if typeof(score.hasRobloxSubscription) == "boolean" then
			hasRobloxSubscription = score.hasRobloxSubscription
		else
			hasRobloxSubscription = nil
		end
	end
	return {
		userId = userId2,
		score = score3,
		rank = rank2,
		displayName = displayName,
		isVerified = isVerified,
		hasRobloxSubscription = hasRobloxSubscription,
	}
end

local function formatEntries(scores)
	local formattedEntries = {}
	for _, score in scores do
		local formattedEntry = formatEntry(score)
		if formattedEntry ~= nil then
			table.insert(formattedEntries, formattedEntry)
		end
	end
	return formattedEntries
end

local function formatConfig(config)
	if config == nil or config.leaderboardId == nil then
		return nil
	end
	local leaderboardId = config.leaderboardId
	if typeof(leaderboardId) ~= "string" then
		return nil
	end
	local unit = config.unit
	return {
		leaderboardId = leaderboardId,
		unit = if typeof(unit) == "string" then unit else "",
	}
end

local PlatformLeaderboardFetcher = {}

function PlatformLeaderboardFetcher.fetchConfig()
	local text = `{text2}/config`
	local success, result = get(text)
	if not success then
		return false, nil
	end
	if typeof(result) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed config response body")
		end
		return false, nil
	end

	local config = result.config
	if config ~= nil and typeof(config) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed config payload")
		end
		return false, nil
	end
	return true, formatConfig(config)
end

local function fetchLeaderboard(_: string, p, p2: number?, p3: number?)
	local v = p3 or defineFastInt
	local text

	if p == LeaderboardType.Global then
		text = `{text2}/global?count={v}`
	elseif p == LeaderboardType.Friends and p2 ~= nil then
		text = `{text2}/friends?userid={p2}&count={v}`
	else
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher missing userId for friends leaderboard")
		end
		return false, nil
	end
	local success, result = get(text)
	if not success then
		return false, nil
	end
	if typeof(result) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed leaderboard response body")
		end
		return false, nil
	end

	local config = result.config
	if config ~= nil and typeof(config) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed leaderboard config payload")
		end
		return false, nil
	end
	local scores = result.scores
	if scores ~= nil and typeof(scores) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed leaderboard scores payload")
		end
		return false, nil
	end
	return true, {
		config = formatConfig(config),
		entries = formatEntries(scores or {}),
	}
end

function PlatformLeaderboardFetcher.fetchGlobalLeaderboard(p: string, p2: number?)
	return fetchLeaderboard(p, LeaderboardType.Global, nil, p2)
end

function PlatformLeaderboardFetcher.fetchFriendsLeaderboard(p: string, p2: number, p3: number?)
	return fetchLeaderboard(p, LeaderboardType.Friends, p2, p3)
end

function PlatformLeaderboardFetcher.fetchUserScore(_: string, p: number)
	local text = `{text2}/{p}/score`
	local success, result = get(text)
	if not success then
		return false, nil
	end
	if typeof(result) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed user score response body")
		end
		return false, nil
	end

	local userScore = result.userScore
	if userScore ~= nil and typeof(userScore) ~= "table" then
		if FFlagPlatformLeaderboardDebugLogging then
			warn("[PlatformLeaderboard] Fetcher received malformed user score payload")
		end
		return false, nil
	end
	if not userScore then
		return true, nil
	end
	return true, formatEntry(userScore)
end

return PlatformLeaderboardFetcher