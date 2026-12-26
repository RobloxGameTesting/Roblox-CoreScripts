local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local FFlagConnectionRelaunchBuildPlaytest = SharedFlags.FFlagConnectionRelaunchBuildPlaytest
local FFlagDeferInExperienceRbxmDownload = SharedFlags.FFlagDeferInExperienceRbxmDownload
local FFlagEnableDeferredAssetManagerService = SharedFlags.FFlagEnableDeferredAssetManagerService
local FFlagLuaAppPrivatePlaytestEarlyTesting = SharedFlags.FFlagLuaAppPrivatePlaytestEarlyTesting
local FFlagLuaAppPrivatePlaytestWithoutBuildMode = SharedFlags.FFlagLuaAppPrivatePlaytestWithoutBuildMode
local FFlagLuaAppPlayButtonShowedMaturityRating = SharedFlags.FFlagLuaAppPlayButtonShowedMaturityRating

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local ExperienceService = require(parent.ExperienceService)
local experienceService = ExperienceService.ExperienceService
local GameParams = ExperienceService.GameParams

local BuildModeLaunch = require(script.Parent.BuildModeLaunch)

local Debug = CreatorAgentChat.debug

local function launchExperience(p: number, source: string, flag: boolean?, p2, flag2: boolean?, flag3: boolean?)
	local v = flag2 and FFlagLuaAppPrivatePlaytestEarlyTesting
	local flag4 = if flag2 and not FFlagLuaAppPrivatePlaytestEarlyTesting then true else flag

	if FFlagLuaAppPrivatePlaytestWithoutBuildMode then
		BuildModeLaunch:clear()
	end
	if not flag2 or not FFlagLuaAppPrivatePlaytestWithoutBuildMode then
		BuildModeLaunch:set(
			if p2 ~= nil then p2.sessionId else nil,
			p,
			if FFlagConnectionRelaunchBuildPlaytest then flag4 else nil
		)
	end

	local gameParams
	if v then
		gameParams = GameParams.fromParams({ placeId = p, isEarlyTesting = true })
	else
		gameParams = GameParams.fromPlaceId(p, flag4)
	end
	if FFlagLuaAppPlayButtonShowedMaturityRating then
		gameParams.showedMaturityRating = flag3 == true
	end
	if FFlagBuildExperienceLibrary then
		gameParams.isTeamCreateViewer = if p2 ~= nil then true else nil
		if p2 == nil then
			require(parent.ProgressLoading).PregameOverride.setPregameOverride(nil)
		end

		if FFlagDeferInExperienceRbxmDownload and FFlagEnableDeferredAssetManagerService then
			local DeferredAssetManagerService = game:GetService("DeferredAssetManagerService")
			DeferredAssetManagerService.JoiningPlaceId = p
			DeferredAssetManagerService.JoiningUniverseId = 0
		end
	end
	Debug.log("info", "LaunchExperience gameParams", {
		gameParams = gameParams,
		source = source,
	})
	experienceService:LaunchExperience(gameParams, source)
end

return launchExperience