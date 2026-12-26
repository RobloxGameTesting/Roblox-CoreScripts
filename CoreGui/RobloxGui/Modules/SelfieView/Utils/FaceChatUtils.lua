local AvatarChatService = game:GetService("AvatarChatService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local getCamMicPermissions = require(RobloxGui.Modules.Settings.getCamMicPermissions)

local CorePackages = game:GetService("CorePackages")
local default = require(CorePackages.Workspace.Packages.PermissionsProtocol).PermissionsProtocol.default

local GetFFlagAvatarChatServiceEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagAvatarChatServiceEnabled

local defineFastFlag = game:DefineFastFlag("DisableCameraOnSelfieViewForLowspecDevices", false)

local function fn(): boolean
	return true
end

if defineFastFlag then
	fn = require(RobloxGui.Modules.Settings.isCamEnabledForUserAndPlace)
end

local FaceAnimatorService = game:GetService("FaceAnimatorService")

local currentState
local function getPermissions()
	if currentState ~= nil then
		return currentState
	end

	if not GetFFlagAvatarChatServiceEnabled() or _G.__TESTEZ_RUNNING_TEST__ then
		return {
			placeCamEnabled = false,
			placeMicEnabled = false,
			userCamEnabled = false,
			userCamEligible = false,
			userMicEnabled = false,
			userMicEligible = false,
		}
	end

	local success, clientFeaturesAsync = pcall(AvatarChatService.GetClientFeaturesAsync, AvatarChatService)

	if not success then
		warn("Unable to get Client Features from AvatarChatService")
		return {
			placeCamEnabled = false,
			placeMicEnabled = false,
			userCamEnabled = false,
			userCamEligible = false,
			userMicEnabled = false,
			userMicEligible = false,
		}
	end

	local state = {
		placeMicEnabled = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.PlaceAudio),
		userMicEnabled = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserAudio),
		userMicEligible = AvatarChatService:IsEnabled(
			clientFeaturesAsync,
			Enum.AvatarChatServiceFeature.UserAudioEligible
		),
		placeCamEnabled = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.PlaceVideo),
		userCamEnabled = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserVideo),
		userCamEligible = AvatarChatService:IsEnabled(
			clientFeaturesAsync,
			Enum.AvatarChatServiceFeature.UserVideoEligible
		),
	}

	if defineFastFlag and state.placeCamEnabled and state.userCamEligible and state.userCamEnabled and not fn() then
		state.userCamEnabled = false
	end

	currentState = state
	return state
end

local function toggleVideoAnimation()
	local function fn2()
		if not FaceAnimatorService or not FaceAnimatorService:IsStarted() then
			return
		end

		if not defineFastFlag or getPermissions().userCamEnabled then
			FaceAnimatorService.VideoAnimationEnabled = not FaceAnimatorService.VideoAnimationEnabled
		end
	end

	getCamMicPermissions(fn2, { default.Permissions.CAMERA_ACCESS })
end

local function getTrackerMode()
	if FaceAnimatorService.AudioAnimationEnabled and not FaceAnimatorService.VideoAnimationEnabled then
		return Enum.TrackerMode.Audio
	end
	if
		not FaceAnimatorService.AudioAnimationEnabled
		and FaceAnimatorService.VideoAnimationEnabled
		and FaceAnimatorService:IsStarted()
	then
		return Enum.TrackerMode.Video
	end
	if
		FaceAnimatorService.AudioAnimationEnabled
		and FaceAnimatorService.VideoAnimationEnabled
		and FaceAnimatorService:IsStarted()
	then
		return Enum.TrackerMode.AudioVideo
	end
	return Enum.TrackerMode.None
end

local function isCameraOn(): boolean
	local trackerMode = getTrackerMode()
	return trackerMode == Enum.TrackerMode.AudioVideo or trackerMode == Enum.TrackerMode.Video
end

return {
	getPermissions = getPermissions,
	toggleVideoAnimation = toggleVideoAnimation,
	getTrackerMode = getTrackerMode,
	isCameraOn = isCameraOn,
}