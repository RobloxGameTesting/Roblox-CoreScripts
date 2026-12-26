local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent
local SharedFlags = require(parent.SharedFlags)
local teamCreateUtils = require(script.Parent.teamCreateUtils)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local BuildModeLaunch = require(script.Parent.BuildModeLaunch)
local PlaytestRejoin = require(script.Parent.PlaytestRejoin)
local launchExperience = require(script.Parent.launchExperience)
local leaveExperience = require(script.Parent.leaveExperience)
local teleportToPlace = require(script.Parent.teleportToPlace)

local Debug = CreatorAgentChat.debug
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local FFlagLuaAppPrivatePlaytestEarlyTesting = SharedFlags.FFlagLuaAppPrivatePlaytestEarlyTesting
local FFlagLuaAppPlayButtonShowedMaturityRating = SharedFlags.FFlagLuaAppPlayButtonShowedMaturityRating
local FFlagBuildModeLaunchKeepsWrittenPayload = require(BuildExperiencePlaytestLaunch.Flags.FFlagBuildModeLaunchKeepsWrittenPayload)

local function isAlreadyInPlace(placeId: number, placeId2: number): boolean -- 1 equivalent call inferred from this helper
	return placeId2 ~= 0 and placeId2 == placeId
end

local function listenForTeleportFailure(callback) -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer

	local teleportInitFailedConnection = TeleportService.TeleportInitFailed:Connect(function(player)
		if player == localPlayer then
			callback()
		end
	end)

	return function()
		teleportInitFailedConnection:Disconnect()
	end
end

local function playtestExperience(placeId: number, source: string, data): string
	local placeId2 = if data and data.currentPlaceId ~= nil then data.currentPlaceId else game.PlaceId
	local isTeamTest = if data then data.isTeamTest else nil
	local isEarlyTesting = if data then data.isEarlyTesting else nil

	local showedMaturityRating =
		if FFlagLuaAppPlayButtonShowedMaturityRating and data then data.showedMaturityRating else nil

	Debug.log("info", "playtestExperience", {
		isTeamTest = isTeamTest,
		isEarlyTesting = isEarlyTesting,
		showedMaturityRating = if FFlagLuaAppPlayButtonShowedMaturityRating then showedMaturityRating else nil,
		placeId = placeId,
		currentPlaceId = placeId2,
		source = source,
	})

	local viewer = teamCreateUtils.isViewer()
	local v = isEarlyTesting and FFlagLuaAppPrivatePlaytestEarlyTesting
	if isAlreadyInPlace(placeId, placeId2) and not viewer and not v then -- inferred equivalent call
		local fn
		if data and data.onTeleportFailed then
			local onTeleportFailed = data.onTeleportFailed
			fn = listenForTeleportFailure(function() -- inferred equivalent call
				if fn then
					fn()
					fn = nil
				end
				onTeleportFailed()
			end)
		end

		BuildModeLaunch:set(nil, if FFlagBuildModeLaunchKeepsWrittenPayload then placeId else nil)
		teleportToPlace(placeId)
		return "teleport_pending"
	end

	if viewer and FFlagBuildExperienceLibrary then
		PlaytestRejoin.request(
			placeId,
			source,
			isTeamTest,
			isEarlyTesting,
			if FFlagLuaAppPlayButtonShowedMaturityRating then showedMaturityRating else nil
		)
		leaveExperience()
	elseif viewer then
		leaveExperience(function()
			launchExperience(
				placeId,
				source,
				isTeamTest,
				nil,
				isEarlyTesting,
				if FFlagLuaAppPlayButtonShowedMaturityRating then showedMaturityRating else nil
			)
		end)
	else
		launchExperience(
			placeId,
			source,
			isTeamTest,
			nil,
			isEarlyTesting,
			if FFlagLuaAppPlayButtonShowedMaturityRating then showedMaturityRating else nil
		)
	end
	return "experience_launch"
end

return playtestExperience