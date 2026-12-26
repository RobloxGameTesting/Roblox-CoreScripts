local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent
local parent2 = parent.Parent
local MessageBus = require(parent2.MessageBus)
local messageBus = MessageBus.MessageBus
local Promise = require(parent2.Promise)
local t = require(parent2.t)

local isVersionAtLeast = require(script.Parent.isVersionAtLeast)

local GetFFlagLuaEnableShowUpsellMethod = require(parent2.SharedFlags).GetFFlagLuaEnableShowUpsellMethod

local defineFastFlag = game:DefineFastFlag("ScopedSubscribersForPermissionsProtocol2", false)

local PermissionsProtocolTypes = require(script.Parent.PermissionsProtocolTypes)

game:DefineFastFlag("DebugRomarkAudioPermissionsBypass", false)

game:DefineFastFlag("EnableAndroidOpenNotificationSettings", false)
game:DefineFastString("AndroidOpenNotificationSettingsMinVersion", "")
game:DefineFastFlag("PermissionsProtocolNonStickyResponses", false)

local permissions = {
	CAMERA_ACCESS = "CAMERA_ACCESS",
	MICROPHONE_ACCESS = "MICROPHONE_ACCESS",
	LOCAL_NETWORK = "LOCAL_NETWORK",
	CONTACTS_ACCESS = "CONTACTS_ACCESS",
	WRITE_MEDIA_STORAGE = "WRITE_MEDIA_STORAGE",
	POST_NOTIFICATIONS = "POST_NOTIFICATIONS",
}

local status = {
	AUTHORIZED = "AUTHORIZED",
	DENIED = "DENIED",
	RESTRICTED = "RESTRICTED",
	UNSUPPORTED = "UNSUPPORTED",
}

local upsellStatus = {
	SHOW = "SHOW",
	HIDE = "HIDE",
	UNSUPPORTED = "UNSUPPORTED",
}

local openSettingsStatus = {
	OPENED_NOTIFICATION_SETTINGS = "OPENED_NOTIFICATION_SETTINGS",
	OPENED_APP_SETTINGS = "OPENED_APP_SETTINGS",
	FAILED = "FAILED",
}

local array = t.array(t.valueOf(permissions))
local status2 = t.valueOf(status)
local upsellStatus2 = t.valueOf(upsellStatus)

local PermissionsProtocol = {
	Permissions = permissions,
	Status = status,
	UpsellStatus = upsellStatus,
	OpenSettingsStatus = openSettingsStatus,
	PERMISSION_REQUEST_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "PermissionsRequest",
		validateParams = t.strictInterface({ permissions = array }),
	},
	PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "PermissionsRequest",
		validateParams = t.strictInterface({
			status = status2,
			missingPermissions = array,
		}),
	},
	HAS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "HasPermissions",
		validateParams = t.strictInterface({ permissions = array }),
	},
	HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "HasPermissions",
		validateParams = t.strictInterface({
			status = status2,
			missingPermissions = array,
		}),
	},
	SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "SupportsPermissions",
		validateParams = t.strictInterface({ includeStatus = t.literal(false) }),
	},
	SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "SupportsPermissions",
		validateParams = t.strictInterface({ permissions = array }),
	},
	SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "ShouldShowPermissionUpsell",
		validateParams = t.strictInterface({ permissions = array }),
	},
	SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "ShouldShowPermissionUpsell",
		validateParams = t.strictInterface({
			hiddenUpsellPermissions = array,
			upsellStatus = upsellStatus2,
		}),
	},
	SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "ShouldShowRequestPermissionRationale",
		validateParams = t.strictInterface({ permissions = array }),
	},
	SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "ShouldShowRequestPermissionRationale",
		validateParams = t.strictInterface({
			hiddenUpsellPermissions = array,
			upsellStatus = upsellStatus2,
		}),
	},

	OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "OpenNotificationSettings",
		validateParams = t.strictInterface({ permissions = array }),
	},
	OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "OpenNotificationSettings",
		validateParams = t.strictInterface({ status = t.valueOf(openSettingsStatus) }),
	},
	GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "GetPushNotificationsEnabled",
		validateParams = t.strictInterface({ permissions = array }),
	},
	GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "PermissionsProtocol",
		methodName = "GetPushNotificationsEnabled",
		validateParams = t.strictInterface({ enabled = t.boolean }),
	},

	_getPlatform = function()
		return UserInputService:GetPlatform()
	end,
	_getVersion = function()
		return RunService:GetRobloxVersion()
	end,
	_openNotificationSettingsTimeoutSeconds = 5,
	_getPushNotificationsEnabledTimeoutSeconds = 1,
}
PermissionsProtocol.__index = PermissionsProtocol

local function getPermissionRequestTelemetryData(permissions)
	local permissionRequestTelemetryData = ({})
	for _, permission in pairs(permissions) do
		if permission == PermissionsProtocol.Permissions.CAMERA_ACCESS then
			permissionRequestTelemetryData.camera_access_requested = ""
		end
		if permission == PermissionsProtocol.Permissions.MICROPHONE_ACCESS then
			permissionRequestTelemetryData.microphone_access_requested = ""
		end
		if permission == PermissionsProtocol.Permissions.LOCAL_NETWORK then
			permissionRequestTelemetryData.local_network_requested = ""
		end
		if permission == PermissionsProtocol.Permissions.CONTACTS_ACCESS then
			permissionRequestTelemetryData.contacts_access_requested = ""
		end
	end
	return permissionRequestTelemetryData
end

local function createSequencedProtocolMethodCall(
	activeCalls,
	protocolMethodResponseDescriptor,
	protocolMethodRequestDescriptor,
	p,
	p2,
	flag: boolean?
)
	assert(protocolMethodRequestDescriptor.validateParams(p))

	local sequencedProtocolMethodCall = (activeCalls[protocolMethodResponseDescriptor] or Promise.resolve()):finally(function()
		return Promise.new(function(resolve)
			local subscriber = messageBus.Subscriber.new()
			subscriber:subscribeProtocolMethodResponse(protocolMethodResponseDescriptor, function(p)
				subscriber:unsubscribeToProtocolMethodResponse(protocolMethodResponseDescriptor)
				resolve(p)
			end, flag)
			messageBus.publishProtocolMethodRequest(protocolMethodRequestDescriptor, p, p2)
		end)
	end)

	activeCalls[protocolMethodResponseDescriptor] = sequencedProtocolMethodCall
	return sequencedProtocolMethodCall
end

local function getResponseSticky(): boolean? -- 10 equivalent calls inferred from this helper
	return if game:GetFastFlag("PermissionsProtocolNonStickyResponses") then false else nil
end

local function getPlatform() -- 3 equivalent calls inferred from this helper
	local success, result = pcall(PermissionsProtocol._getPlatform)
	return if success then result else nil
end

local function isAndroidNotificationSettingsGateOpen() -- 2 equivalent calls inferred from this helper
	return game:GetFastFlag("EnableAndroidOpenNotificationSettings") and isVersionAtLeast(
		PermissionsProtocol._getVersion(),
		game:GetFastString("AndroidOpenNotificationSettingsMinVersion")
	)
end

local function callPushNotificationSettingsMethod(p, protocolMethodRequestDescriptor, protocolMethodResponseDescriptor)
	local permissions = { PermissionsProtocol.Permissions.POST_NOTIFICATIONS }
	local v = { permissions = permissions }
	local permissionRequestTelemetryData = getPermissionRequestTelemetryData(permissions)

	if defineFastFlag then
		return createSequencedProtocolMethodCall(
			p.activeCalls,
			protocolMethodResponseDescriptor,
			protocolMethodRequestDescriptor,
			v,
			permissionRequestTelemetryData,
			false
		)
	end

	local promise = Promise.new(function(resolve, _)
		p.subscriber:subscribeProtocolMethodResponse(protocolMethodResponseDescriptor, function(p2)
			p.subscriber:unsubscribeToProtocolMethodResponse(protocolMethodResponseDescriptor)
			resolve(p2)
		end, false)
	end)
	messageBus.publishProtocolMethodRequest(protocolMethodRequestDescriptor, v, permissionRequestTelemetryData)
	return promise
end

function PermissionsProtocol.new()
	return setmetatable({
		activeCalls = if defineFastFlag then {} else nil,
		subscriber = if defineFastFlag then nil else messageBus.Subscriber.new(),
	}, PermissionsProtocol)
end

function PermissionsProtocol:hasPermissions(permissions)
	if defineFastFlag then
		local HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		local HAS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = self.HAS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
		return createSequencedProtocolMethodCall(
			self.activeCalls, HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			HAS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR, { permissions = permissions },
			getPermissionRequestTelemetryData(permissions), getResponseSticky() -- inferred equivalent call
		)
	end

	local promise = Promise.new(function(resolve, _)
		local HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(HAS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p)
		end, getResponseSticky()) -- inferred equivalent call
	end)
	messageBus.publishProtocolMethodRequest(
		self.HAS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ permissions = permissions },
		getPermissionRequestTelemetryData(permissions)
	)
	return promise
end

function PermissionsProtocol:requestPermissions(permissions)
	if game:GetFastFlag("DebugRomarkAudioPermissionsBypass") then
		local v = ({})
		v.missingPermissions = {}
		v.status = PermissionsProtocol.Status.AUTHORIZED
		return Promise.resolve(v)
	end

	if defineFastFlag then
		local PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		local PERMISSION_REQUEST_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = self.PERMISSION_REQUEST_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
		return createSequencedProtocolMethodCall(
			self.activeCalls, PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			PERMISSION_REQUEST_PROTOCOL_METHOD_REQUEST_DESCRIPTOR, { permissions = permissions },
			getPermissionRequestTelemetryData(permissions), getResponseSticky() -- inferred equivalent call
		)
	end

	local promise = Promise.new(function(resolve, _)
		local PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(PERMISSION_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p)
			end,
			getResponseSticky() -- inferred equivalent call
		)
	end)
	messageBus.publishProtocolMethodRequest(
		self.PERMISSION_REQUEST_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ permissions = permissions },
		getPermissionRequestTelemetryData(permissions)
	)
	return promise
end

function PermissionsProtocol:getSupportedPermissionsList()
	if defineFastFlag then
		local SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		local SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = self.SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
		return createSequencedProtocolMethodCall(
			self.activeCalls,
			SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
			{ includeStatus = false },
			{},
			getResponseSticky() -- inferred equivalent call
		)
	end

	local promise = Promise.new(function(resolve, _)
		local SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p)
			end,
			getResponseSticky() -- inferred equivalent call
		)
	end)
	messageBus.publishProtocolMethodRequest(
		self.SUPPORTS_PERMISSIONS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

function PermissionsProtocol:supportsPermissions(items)
	assert(array(items))

	return (self:getSupportedPermissionsList():andThen(function(p)
		local permissions = p and p.permissions
		if permissions then
			for _, item in pairs(items) do
				local found = false
				for _, permission in pairs(permissions) do
					if item == permission then
						found = true
						break
					end
				end
				if not found then
					return Promise.resolve(false)
				end
			end
			return Promise.resolve(true)
		end
		return Promise.reject()
	end))
end

function PermissionsProtocol:checkOrRequestPermissions(p)
	assert(array(p))

	return self:supportsPermissions(p):andThen(function(flag)
		if not flag then
			return Promise.resolve(PermissionsProtocol.Status.UNSUPPORTED)
		end

		return (self:hasPermissions(p):andThen(function(p2)
			if p2.status == PermissionsProtocol.Status.AUTHORIZED then
				return Promise.resolve(p2.status)
			end

			return self:requestPermissions(p):andThen(function(p)
				return Promise.resolve(p.status)
			end)
		end))
	end, function(_)
		return Promise.resolve(PermissionsProtocol.Status.UNSUPPORTED)
	end)
end

function PermissionsProtocol:shouldShowUpsell(permissions)
	if not GetFFlagLuaEnableShowUpsellMethod() then
		return Promise.resolve({})
	end

	if defineFastFlag then
		local SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		local SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = self.SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
		return createSequencedProtocolMethodCall(
			self.activeCalls, SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_REQUEST_DESCRIPTOR, {
				permissions = permissions,
			}, getPermissionRequestTelemetryData(permissions), getResponseSticky() -- inferred equivalent call
		)
	end

	local promise = Promise.new(function(resolve, _)
		local SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p)
			end,
			getResponseSticky() -- inferred equivalent call
		)
	end)
	messageBus.publishProtocolMethodRequest(
		self.SHOULD_SHOW_PERMISSION_UPSELL_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ permissions = permissions },
		getPermissionRequestTelemetryData(permissions)
	)
	return promise
end

function PermissionsProtocol:shouldShowRationale(permissions)
	if defineFastFlag then
		local SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		local SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = self.SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
		return createSequencedProtocolMethodCall(
			self.activeCalls, SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_REQUEST_DESCRIPTOR, {
				permissions = permissions,
			}, getPermissionRequestTelemetryData(permissions), getResponseSticky() -- inferred equivalent call
		)
	end

	local promise = Promise.new(function(resolve, _)
		local SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p)
			end,
			getResponseSticky() -- inferred equivalent call
		)
	end)
	messageBus.publishProtocolMethodRequest(
		self.SHOULD_SHOW_PERMISSION_RATIONALE_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ permissions = permissions },
		getPermissionRequestTelemetryData(permissions)
	)
	return promise
end

function PermissionsProtocol.isOpenNotificationSettingsSupported()
	local platform = getPlatform() -- inferred equivalent call
	if platform == Enum.Platform.IOS then
		return true
	elseif platform == Enum.Platform.Android then
		return isAndroidNotificationSettingsGateOpen() -- inferred equivalent call
	end
	return false
end

function PermissionsProtocol:openNotificationSettings()
	if not PermissionsProtocol.isOpenNotificationSettingsSupported() then
		return Promise.resolve({ status = openSettingsStatus.FAILED })
	end

	if getPlatform() == Enum.Platform.IOS then -- inferred equivalent call
		return self:requestPermissions({ PermissionsProtocol.Permissions.POST_NOTIFICATIONS }):andThen(function()
			return { status = openSettingsStatus.OPENED_APP_SETTINGS }
		end, function()
			return { status = openSettingsStatus.FAILED }
		end)
	end

	local OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = self.OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
	local OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
	local result = callPushNotificationSettingsMethod(
		self,
		OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		OPEN_NOTIFICATION_SETTINGS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
	)
	return result:timeout(PermissionsProtocol._openNotificationSettingsTimeoutSeconds):andThen(function(p)
		return { status = p.status }
	end, function()
		return { status = openSettingsStatus.FAILED }
	end)
end

function PermissionsProtocol.getPushNotificationsEnabled(p)
	if getPlatform() ~= Enum.Platform.Android or not isAndroidNotificationSettingsGateOpen() then -- inferred equivalent call
		return Promise.reject("UNSUPPORTED")
	end

	local GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = p.GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_REQUEST_DESCRIPTOR
	local GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = p.GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
	local result = callPushNotificationSettingsMethod(
		p,
		GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		GET_PUSH_NOTIFICATIONS_ENABLED_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
	)
	return result:timeout(PermissionsProtocol._getPushNotificationsEnabledTimeoutSeconds, "TIMEOUT")
		:andThen(function(p)
			return { enabled = p.enabled }
		end)
end

PermissionsProtocol.default = PermissionsProtocol.new()

return PermissionsProtocol