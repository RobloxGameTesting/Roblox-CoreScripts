local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent

local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")
local MessageBusService = game:GetService("MessageBusService")

local Logger = require(parent.Loggers).Logger
local launchExperience = require(script.Parent.launchExperience)

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local defineFastInt = game:DefineFastInt("BuildExperiencePlaytestRejoinDelayMs", 250)

local defineFastInt2 = game:DefineFastInt("BuildExperiencePlaytestRejoinExpiryMs", 60000)

local messageId = MessageBusService:GetMessageId("Game", "onGameLeave")

local function now() -- 2 equivalent calls inferred from this helper
	return DateTime.now().UnixTimestampMillis
end

local function takeIntent()
	local buildExperiencePlaytestRejoin = MemStorageService:GetItem("BuildExperiencePlaytestRejoin")
	if buildExperiencePlaytestRejoin == nil or buildExperiencePlaytestRejoin == "" then
		return nil
	end
	MemStorageService:SetItem("BuildExperiencePlaytestRejoin", "")
	local success, result = pcall(HttpService.JSONDecode, HttpService, buildExperiencePlaytestRejoin)
	if
		not success
		or type(result) ~= "table"
		or type(result.placeId) ~= "number"
		or type(result.source) ~= "string"
		or type(result.createdAt) ~= "number"
	then
		return nil
	end
	local difference = now() - result.createdAt -- inferred equivalent call
	if difference < 0 or difference > defineFastInt2 then
		Logger:warning("PlaytestRejoin: dropped a Playtest request that expired after {} ms", difference)
		return nil
	end
	return result
end

local PlaytestRejoin = {}

function PlaytestRejoin.request(
	placeId: number,
	source: string,
	isTeamTest: boolean?,
	isEarlyTesting: boolean?,
	flag: boolean?
)
	local value = {
		placeId = placeId,
		source = source,
		isTeamTest = isTeamTest,
		isEarlyTesting = isEarlyTesting,
		showedMaturityRating = if FFlagLuaAppPlayButtonShowedMaturityRating then flag else nil,
		createdAt = now(), -- inferred equivalent call
	}
	MemStorageService:SetItem("BuildExperiencePlaytestRejoin", HttpService:JSONEncode(value))
end

function PlaytestRejoin.resume(p: number?): boolean
	local result = takeIntent()
	if result == nil then
		return false
	end

	local v = p or defineFastInt
	if v > 0 then
		task.delay(v / 1000, function()
			launchExperience(
				result.placeId,
				result.source,
				result.isTeamTest,
				nil,
				result.isEarlyTesting,
				if FFlagLuaAppPlayButtonShowedMaturityRating then result.showedMaturityRating else nil
			)
		end)
	else
		launchExperience(
			result.placeId,
			result.source,
			result.isTeamTest,
			nil,
			result.isEarlyTesting,
			if FFlagLuaAppPlayButtonShowedMaturityRating then result.showedMaturityRating else nil
		)
	end
	return true
end

function PlaytestRejoin.listen()
	PlaytestRejoin.resume()
	local connection = MessageBusService:Subscribe(
		messageId,
		function()
			PlaytestRejoin.resume()
		end,
		false,
		false
	)
	return function()
		connection:Disconnect()
	end
end

return PlaytestRejoin