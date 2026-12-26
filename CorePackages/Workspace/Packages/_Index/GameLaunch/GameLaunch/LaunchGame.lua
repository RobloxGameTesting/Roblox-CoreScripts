local GameLaunch = script:FindFirstAncestor("GameLaunch")
local parent = GameLaunch.Parent

local default = require(parent.LoggingProtocol).default
local Cryo = require(parent.Cryo)
local ExperienceService = require(parent.ExperienceService)
local ExperienceService2 = require(parent.ExperienceService).ExperienceService

local getFFlagMoveLuaExpLaunchBegin = require(parent.ExperienceService).Flags.GetFFlagMoveLuaExpLaunchBegin

local FFlagDeferInExperienceRbxmDownload = require(parent.SharedFlags).FFlagDeferInExperienceRbxmDownload
local FFlagEnableDeferredAssetManagerService = require(parent.SharedFlags).FFlagEnableDeferredAssetManagerService

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local DeferredAssetManagerService = if FFlagDeferInExperienceRbxmDownload and FFlagEnableDeferredAssetManagerService
	then game:GetService("DeferredAssetManagerService")
	else nil

local function LaunchGame(placeId: string?, referralPage: string?, p, _, p2: string?, callback, flag: boolean?)
	if not getFFlagMoveLuaExpLaunchBegin() then
		default:logEvent("experience_launch_begin")
	end

	local v = {
		placeId = tonumber(placeId),
		referralPage = referralPage,
	}

	if p then
		v = Cryo.Dictionary.join(v, p)
	end

	if FFlagLuaAppPlayButtonShowedMaturityRating then
		v = Cryo.Dictionary.join(v, {
			showedMaturityRating = flag == true,
		})
	end

	if FFlagDeferInExperienceRbxmDownload and FFlagEnableDeferredAssetManagerService then
		DeferredAssetManagerService.JoiningPlaceId = v.placeId or 0
		DeferredAssetManagerService.JoiningUniverseId = tonumber(v.universeId) or 0
	end

	ExperienceService2:LaunchExperience(v, p2, callback)
end

return LaunchGame