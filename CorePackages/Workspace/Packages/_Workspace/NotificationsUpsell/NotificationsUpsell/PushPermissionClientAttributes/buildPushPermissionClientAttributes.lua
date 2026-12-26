local UserInputService = game:GetService("UserInputService")

local NotificationsUpsell = script:FindFirstAncestor("NotificationsUpsell")
local parent = NotificationsUpsell.Parent

local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol
local Promise = require(parent.Promise)
local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol

local FIntStreamPushPermissionClientAttributesTimeoutMs = require(NotificationsUpsell.Flags.FIntStreamPushPermissionClientAttributesTimeoutMs)

local keys = {
	PERMISSION_STATUS = "pushNotificationPermissionStatus",
	UPSELL_STATUS = "pushNotificationUpsellStatus",
	RATIONALE_STATUS = "pushNotificationRationaleStatus",
	PUSH_NOTIFICATIONS_ENABLED = "pushNotificationsEnabled",
	CAN_OPEN_NOTIFICATION_SETTINGS = "canOpenNotificationSettings",
	ANDROID_SDK_LEVEL = "androidSdkLevel",
}

local BuildPushPermissionClientAttributes = {}

BuildPushPermissionClientAttributes.Keys = keys
BuildPushPermissionClientAttributes.UNKNOWN = "UNKNOWN"

function BuildPushPermissionClientAttributes._getPlatform()
	return UserInputService:GetPlatform()
end
BuildPushPermissionClientAttributes._permissionsProtocol = PermissionsProtocol
BuildPushPermissionClientAttributes._systemInfoProtocol = SystemInfoProtocol

local function toAttributeValue(value) -- 2 equivalent calls inferred from this helper
	return if typeof(value) == "string" and value ~= "" then value else "UNKNOWN"
end

local function getField(dict, key: string) -- 5 equivalent calls inferred from this helper
	return if typeof(dict) == "table" then dict[key] else nil
end

local function getPlatform() -- 1 equivalent call inferred from this helper
	local success, result = pcall(BuildPushPermissionClientAttributes._getPlatform)
	return if success then result else nil
end

local function readCanOpenNotificationSettings(): string -- 1 equivalent call inferred from this helper
	local success, result = pcall(BuildPushPermissionClientAttributes._permissionsProtocol.isOpenNotificationSettingsSupported)
	if not success then
		return "UNKNOWN"
	end
	return result == true and "true" or "false"
end

local function readAndroidSdkLevel() -- 1 equivalent call inferred from this helper
	local systemInfoProtocol = BuildPushPermissionClientAttributes._systemInfoProtocol
	local success, result = pcall(function()
		return systemInfoProtocol.default:getSystemInfo({ systemInfoProtocol.InfoNames.SYSTEM_VERSION })
	end)

	return toAttributeValue(if success then getField(result, "systemVersion") else nil) -- inferred equivalent call
end

local function settleWithin(read)
	return Promise.new(function(resolve)
		Promise.try(read):andThen(function(value)
			resolve(toAttributeValue(value)) -- inferred equivalent call
		end, function()
			resolve("UNKNOWN")
		end)
		task.delay(FIntStreamPushPermissionClientAttributesTimeoutMs / 1000, resolve, "UNKNOWN")
	end)
end

function BuildPushPermissionClientAttributes.build()
	local platform = getPlatform() -- inferred equivalent call
	local isAndroid = platform == Enum.Platform.Android
	if platform ~= Enum.Platform.IOS and not isAndroid then
		return Promise.resolve({})
	end

	local permissionsProtocol = BuildPushPermissionClientAttributes._permissionsProtocol
	local list = { permissionsProtocol.Permissions.POST_NOTIFICATIONS }
	local canOpenNotificationSettings = readCanOpenNotificationSettings() -- inferred equivalent call
	local result = { [keys.CAN_OPEN_NOTIFICATION_SETTINGS] = canOpenNotificationSettings }
	if isAndroid then
		result[keys.ANDROID_SDK_LEVEL] = readAndroidSdkLevel() -- inferred equivalent call
	end

	local list2 = {
		{
			key = keys.PERMISSION_STATUS,
			read = function()
				return permissionsProtocol.default:hasPermissions(list):andThen(function(p)
					return getField(p, "status") -- inferred equivalent call
				end)
			end,
		},

		{
			key = keys.UPSELL_STATUS,
			read = function()
				return permissionsProtocol.default:shouldShowUpsell(list):andThen(function(p)
					return getField(p, "upsellStatus") -- inferred equivalent call
				end)
			end,
		},

		{
			key = keys.RATIONALE_STATUS,
			read = function()
				return permissionsProtocol.default:shouldShowRationale(list):andThen(function(p)
					return getField(p, "upsellStatus") -- inferred equivalent call
				end)
			end,
		},
	}

	if isAndroid and canOpenNotificationSettings == "true" then
		table.insert(list2, {
			key = keys.PUSH_NOTIFICATIONS_ENABLED,
			read = function()
				return permissionsProtocol.default:getPushNotificationsEnabled():andThen(function(p): string?
					local field = getField(p, "enabled") -- inferred equivalent call
					return field == true and "true" or field == false and "false" or nil
				end)
			end,
		})
	end

	local list3 = {}
	for _, item in list2 do
		table.insert(list3, settleWithin(item.read))
	end

	return Promise.all(list3):andThen(function(dict)
		for k, item in list2 do
			result[item.key] = dict[k]
		end
		return result
	end)
end

return BuildPushPermissionClientAttributes