local AvatarChatService = game:GetService("AvatarChatService")
local CoreGui = game:GetService("CoreGui")
local VideoCaptureService = game:GetService("VideoCaptureService")
local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GetFFlagAvatarChatServiceEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagAvatarChatServiceEnabled
local getFFlagUseCameraDevicesListener = require(RobloxGui.Modules.Flags.getFFlagUseCameraDevicesListener)
local cameraDevicesHelper = require(RobloxGui.Modules.Settings.cameraDevicesHelper)

local function isCameraOnlyUser(): boolean
	if not GetFFlagAvatarChatServiceEnabled() then
		return false
	end
	local success, clientFeaturesAsync = pcall(AvatarChatService.GetClientFeaturesAsync, AvatarChatService)

	if not success then
		warn("Unable to get Client Features from AvatarChatService")
		return false
	end

	local isEnabled = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.PlaceVideo)
	local isEnabled2 = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserVideo)
	local isEnabled3 = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserVideoEligible)
	local isEnabled4 = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.PlaceAudio)
	local isEnabled5 = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserAudio)
	local isEnabled6 = AvatarChatService:IsEnabled(clientFeaturesAsync, Enum.AvatarChatServiceFeature.UserAudioEligible)

	local devices
	if getFFlagUseCameraDevicesListener() then
		devices = cameraDevicesHelper.GetDevices()
	else
		devices = VideoCaptureService:GetCameraDevices()
	end

	if Cryo.isEmpty(devices) then
		return false
	end

	local v = isEnabled5 and isEnabled6
	local v2 = isEnabled2 and isEnabled3

	if not isEnabled then
		return false
	end

	if isEnabled4 and v then
		return false
	end

	if v2 then
		return true
	end

	return false
end

return isCameraOnlyUser