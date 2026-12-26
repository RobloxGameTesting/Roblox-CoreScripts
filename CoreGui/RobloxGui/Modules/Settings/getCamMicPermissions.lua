local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local RunService = game:GetService("RunService")
local VideoCaptureService = game:GetService("VideoCaptureService")

local Cryo = require(CorePackages.Packages.Cryo)
local default = require(CorePackages.Workspace.Packages.PermissionsProtocol).PermissionsProtocol.default

local cameraDevicePermissionGrantedSignal = require(CoreGui.RobloxGui.Modules.Settings.cameraDevicePermissionGrantedSignal)

local MicrophoneDevicePermissionsLogging = require(CoreGui.RobloxGui.Modules.Settings.Resources.MicrophoneDevicePermissionsLogging)

local Promise = require(CorePackages.Packages.Promise)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GetFFlagAvatarChatServiceEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagAvatarChatServiceEnabled

local getFFlagEnableAnalyticsForCameraDevicePermissions = require(RobloxGui.Modules.Flags.getFFlagEnableAnalyticsForCameraDevicePermissions)

local GetFFlagJoinWithoutMicPermissions = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagJoinWithoutMicPermissions

local defineFastFlag = game:DefineFastFlag("CheckCameraAvailabilityBeforePermissions", false)
local defineFastFlag2 = game:DefineFastFlag("DebugSkipVoicePermissionCheck", false)

local AvatarChatService = if GetFFlagAvatarChatServiceEnabled() then game:GetService("AvatarChatService") else nil

local hasCameraPermissions
local v
local list = {}
local flag = false

local function removePermissionsBasedOnUserSetting(p, permissionsToRequest, shouldNotRequestPerms: boolean?)
	if not p.isCameraEnabled and Cryo.List.find(permissionsToRequest, default.Permissions.CAMERA_ACCESS) then
		permissionsToRequest = Cryo.List.removeValue(permissionsToRequest, default.Permissions.CAMERA_ACCESS)
	end

	if GetFFlagJoinWithoutMicPermissions() then
		if
			not p.isVoiceEnabled and Cryo.List.find(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS)
			or shouldNotRequestPerms == nil
		then
			permissionsToRequest = Cryo.List.removeValue(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS)
		end
	elseif not p.isVoiceEnabled and Cryo.List.find(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS) then
		permissionsToRequest = Cryo.List.removeValue(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS)
	end

	if defineFastFlag2 and Cryo.List.find(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS) then
		permissionsToRequest = Cryo.List.removeValue(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS)
	end

	if defineFastFlag and Cryo.List.find(permissionsToRequest, default.Permissions.CAMERA_ACCESS) then
		local cameraDevices = VideoCaptureService:GetCameraDevices()
		local empty = Cryo.isEmpty(cameraDevices)
		if empty then
			permissionsToRequest = Cryo.List.removeValue(permissionsToRequest, default.Permissions.CAMERA_ACCESS)
		end
	end

	return permissionsToRequest
end

local function requestPermissions(
	p,
	callback,
	callback2,
	permissionsToRequest,
	shouldNotRequestPerms: boolean?,
	uiContext: string?
)
	local flag2 = Cryo.List.find(permissionsToRequest, default.Permissions.CAMERA_ACCESS) ~= nil
	local flag3 = Cryo.List.find(permissionsToRequest, default.Permissions.MICROPHONE_ACCESS) ~= nil

	local list = removePermissionsBasedOnUserSetting(p, permissionsToRequest, shouldNotRequestPerms)
	local hasCameraPermissions2 = Cryo.List.find(list, default.Permissions.CAMERA_ACCESS) ~= nil
	local hasMicPermissions = Cryo.List.find(list, default.Permissions.MICROPHONE_ACCESS) ~= nil

	if not list or #list <= 0 then
		local options = {
			hasCameraPermissions = false,
			hasMicPermissions = false,
		}

		callback(options)
		flag = false
		callback2()
		return
	end

	if shouldNotRequestPerms == true then
		return Promise.new(function(resolve, _)
			local dict = {}

			for _, item in ipairs(list) do
				local success, result = default:hasPermissions({ item }):await()
				if success then
					dict[item] = result.status == default.Status.AUTHORIZED
				else
					dict[item] = false
				end
			end

			local v = {
				hasCameraPermissions = dict[default.Permissions.CAMERA_ACCESS] or false,

				hasMicPermissions = dict[default.Permissions.MICROPHONE_ACCESS] or false,
			}

			callback(v)
			flag = false
			callback2()

			resolve(dict)
		end)
	end

	return default:hasPermissions(list):andThen(function(p)
		if p.status == default.Status.AUTHORIZED then
			local permissions = {
				hasCameraPermissions = hasCameraPermissions2,
				hasMicPermissions = hasMicPermissions,
			}

			callback(permissions)
			flag = false
			callback2()
			return p
		end
		if hasMicPermissions and uiContext then
			MicrophoneDevicePermissionsLogging:logPromptImpression({
				didAuthorize = false,
				uiContext = uiContext,
			})
		end

		return default:requestPermissions(list):andThen(function(authorized)
			if typeof(authorized) == "table" then
				local v2 = hasCameraPermissions2
					and (authorized.status == default.Status.AUTHORIZED or not Cryo.List.find(
						authorized.missingPermissions,
						default.Permissions.CAMERA_ACCESS
					))

				local v3 = hasMicPermissions and (authorized.status == default.Status.AUTHORIZED or not Cryo.List.find(
					authorized.missingPermissions,
					default.Permissions.MICROPHONE_ACCESS
				))

				hasCameraPermissions = if flag2 then v2 else nil
				v = if flag3 then v3 else nil

				if hasCameraPermissions then
					cameraDevicePermissionGrantedSignal:fire()
				end
			elseif authorized == default.Status.AUTHORIZED then
				cameraDevicePermissionGrantedSignal:fire()
				hasCameraPermissions = hasCameraPermissions2
				v = hasMicPermissions
			else
				hasCameraPermissions = false
				v = false
			end

			local v2 = {
				hasCameraPermissions = hasCameraPermissions or false,
				hasMicPermissions = v or false,
			}

			if getFFlagEnableAnalyticsForCameraDevicePermissions() and hasCameraPermissions2 then
				local didAuthorize = hasCameraPermissions or false
				local text = RunService:IsStudio() and "studio" or "client"
				RbxAnalyticsService:SendEventDeferred(text, "avatarChat", "CameraDevicePermissionPrompted", {
					didAuthorize = didAuthorize,
				})
			end

			if hasMicPermissions and uiContext then
				MicrophoneDevicePermissionsLogging:logPromptInteraction({
					didAuthorize = v,
					uiContext = uiContext,
				})
			end

			callback(v2)
			flag = false
			callback2()

			return authorized
		end)
	end)
end

local function tryGetCachedResults(permissionsToRequest)
	if defineFastFlag2 then
		v = true
	end

	if hasCameraPermissions == nil or v == nil then
		return nil
	end

	local flag = false

	for _, item in permissionsToRequest do
		if item ~= default.Permissions.MICROPHONE_ACCESS and item ~= default.Permissions.CAMERA_ACCESS then
			flag = true
		end
	end

	if flag then
		return nil
	end

	return {
		hasCameraPermissions = hasCameraPermissions or false,
		hasMicPermissions = v or false,
	}
end

local function getCamMicPermissions(
	callback,
	permissionsToRequest,
	shouldNotRequestPerms: boolean?,
	context: string?,
	getRawPermission: boolean?
)
	local permissionsToRequest2 = permissionsToRequest or {
		default.Permissions.MICROPHONE_ACCESS,
		default.Permissions.CAMERA_ACCESS,
	}

	local function invokeNextRequest() -- 2 equivalent calls inferred from this helper
		if list[1] then
			local item = list[1]
			table.remove(list, 1)
			getCamMicPermissions(
				item.callback,
				item.permissionsToRequest,
				item.shouldNotRequestPerms,
				item.context,
				item.getRawPermission
			)
		end
	end

	if not getRawPermission then
		local cachedResults = tryGetCachedResults(permissionsToRequest2)
		if cachedResults then
			callback(cachedResults)
			invokeNextRequest() -- inferred equivalent call
			return
		end
	end

	if flag then
		table.insert(list, {
			callback = callback,
			permissionsToRequest = permissionsToRequest,
			shouldNotRequestPerms = shouldNotRequestPerms,
			context = context,
			getRawPermission = getRawPermission,
		})

		return
	end

	flag = true

	if getRawPermission then
		return default:hasPermissions(permissionsToRequest2):andThen(function(p)
			callback(p)
			flag = false
			invokeNextRequest() -- inferred equivalent call
		end)
	end

	if GetFFlagAvatarChatServiceEnabled() then
		return Promise.new(function(resolve, _)
			if AvatarChatService.ClientFeaturesInitialized then
				local v = {
					isVoiceEnabled = AvatarChatService:IsEnabled(
						AvatarChatService.ClientFeatures,
						Enum.AvatarChatServiceFeature.UserAudio
					),
					isCameraEnabled = AvatarChatService:IsEnabled(
						AvatarChatService.ClientFeatures,
						Enum.AvatarChatServiceFeature.UserVideo
					),
				}
				resolve(v)
			else
				local clientFeaturesChangedConnection
				clientFeaturesChangedConnection = AvatarChatService:GetPropertyChangedSignal("ClientFeatures")
					:Connect(function()
						clientFeaturesChangedConnection:Disconnect()
						local v = {
							isVoiceEnabled = AvatarChatService:IsEnabled(
								AvatarChatService.ClientFeatures,
								Enum.AvatarChatServiceFeature.UserAudio
							),
							isCameraEnabled = AvatarChatService:IsEnabled(
								AvatarChatService.ClientFeatures,
								Enum.AvatarChatServiceFeature.UserVideo
							),
						}
						resolve(v)
					end)
			end
		end):andThen(function(p)
			requestPermissions(
				p,
				callback,
				invokeNextRequest,
				permissionsToRequest2,
				shouldNotRequestPerms,
				context
			)
		end)
	end

	return Promise.new(function(resolve, _)
		local options = {
			isVoiceEnabled = false,
			isCameraEnabled = false,
		}
		resolve(options)
	end)
end

return getCamMicPermissions