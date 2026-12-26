local AppStorageService = game:GetService("AppStorageService")

local Package = script.Parent.Parent
local default = require(Package.PermissionsProtocol).PermissionsProtocol.default
local Promise = require(Package.Promise)

local FFlagPushPermissionRequestOpensAndroidSettings = require(Package.SharedFlags).FFlagPushPermissionRequestOpensAndroidSettings

local NotificationsUpsellConstants = require(script.Parent.NotificationsUpsellConstants)
local PushNotificationsUpsellUtils = require(script.Parent.Util.PushNotificationsUpsellUtils)
local pushPermissionRequestEnvironment = require(script.Parent.Util.pushPermissionRequestEnvironment)

local function requestOsPrompt()
	return default:requestPermissions({ default.Permissions.POST_NOTIFICATIONS }):andThen(function(p)
		PushNotificationsUpsellUtils.setPushSysUpsellPromptTimestamp(AppStorageService, os.time())
		PushNotificationsUpsellUtils.incrementPushUpsellPromptedCount(
			AppStorageService,
			NotificationsUpsellConstants.LocalStorageKeys.PromptShownCount
		)
		return p
	end)
end

local function settleWithin(fn) -- 2 equivalent calls inferred from this helper
	return Promise.new(function(resolve)
		Promise.try(fn):andThen(resolve, function()
			resolve(nil)
		end)
		task.delay(pushPermissionRequestEnvironment.statusReadTimeoutSeconds, resolve, nil)
	end)
end

local function isHidden(item): boolean -- 2 equivalent calls inferred from this helper
	return typeof(item) == "table" and item.upsellStatus == default.UpsellStatus.HIDE
end

local function shouldOpenSettings()
	local success, result = pcall(pushPermissionRequestEnvironment.getPlatform)
	if not success or result ~= Enum.Platform.Android then
		return Promise.resolve(false)
	end
	local success2, result2 = pcall(default.isOpenNotificationSettingsSupported)
	if not success2 or result2 ~= true then
		return Promise.resolve(false)
	end

	local list = { default.Permissions.POST_NOTIFICATIONS }
	return Promise.all({
		settleWithin(function() -- inferred equivalent call
			return default:getPushNotificationsEnabled()
		end),
		settleWithin(function() -- inferred equivalent call
			return default:shouldShowUpsell(list)
		end),
		settleWithin(function()
			return default:shouldShowRationale(list)
		end),
	}):andThen(function(list)
		local item = list[1]
		return typeof(item) == "table" and item.enabled == false and isHidden(list[2]) and isHidden(list[3]) -- inferred equivalent call
	end)
end

local function openNotificationSettings()
	local openSettingsStatus = default.OpenSettingsStatus
	return default:openNotificationSettings():andThen(function(p)
		local openSettingsStatus2
		if typeof(p) == "table" and p.status ~= nil then
			openSettingsStatus2 = p.status
		else
			openSettingsStatus2 = openSettingsStatus.FAILED
		end
		if openSettingsStatus2 == openSettingsStatus.FAILED then
			return Promise.reject({ openSettingsStatus = openSettingsStatus2 })
		end
		return { openSettingsStatus = openSettingsStatus2 }
	end)
end

return function(p)
	if FFlagPushPermissionRequestOpensAndroidSettings and p ~= nil and p.allowOpenSettings == true then
		return shouldOpenSettings():andThen(function(flag)
			if flag then
				return openNotificationSettings()
			end
			return requestOsPrompt()
		end)
	end
	return requestOsPrompt()
end