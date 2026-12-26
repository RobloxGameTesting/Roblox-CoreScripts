local PromptsServerDrivenUi = script:FindFirstAncestor("PromptsServerDrivenUi")
local parent = PromptsServerDrivenUi.Parent

local requestPushNotificationPermission = require(parent.NotificationsUpsell).requestPushNotificationPermission
local default = require(parent.LoggingProtocol).default
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local ModalEventConstants = require(parent.NotificationsUpsell).ModalEventConstants
local PushUpsellEventConfig = require(parent.NotificationsUpsell).PushUpsellEventConfig

local FFlagPushPermissionRequestOpensAndroidSettings = require(parent.SharedFlags).FFlagPushPermissionRequestOpensAndroidSettings

local function getOpenSettingsStatus(p) -- 1 equivalent call inferred from this helper
	if typeof(p) == "table" and typeof(p.openSettingsStatus) == "string" then
		return p.openSettingsStatus
	end
	return nil
end

local function logRequestResult(source: string, p: string, p2)
	local openSettingsStatus = getOpenSettingsStatus(p2) -- inferred equivalent call
	if openSettingsStatus ~= nil then
		default:logRobloxTelemetryEvent(PushUpsellEventConfig, {}, {
			[ModalEventConstants.ActionType] = ModalEventConstants.SettingsOpened,
			[ModalEventConstants.EntryPoint] = source,
			[ModalEventConstants.SettingsResult] = openSettingsStatus,
		}, ModalEventConstants.ModalContextSettingsUpsell)
		return
	end
	default:logRobloxTelemetryEvent(PushUpsellEventConfig, {}, {
		[ModalEventConstants.ActionType] = p,
		[ModalEventConstants.EntryPoint] = source,
	}, ModalEventConstants.ModalContextSysUpsell)
end

return function(p, _, p2, _)
	local actionParams = p and p.actionParams or {}
	local source = actionParams.source
	if source ~= nil and type(source) ~= "string" then
		p2.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ name = "RequestPushNotificationPermission", message = "Invalid source", propName = "source" },
			p2.appPage
		)
		return
	end

	local source2 = source or "SDUI"
	default:logRobloxTelemetryEvent(PushUpsellEventConfig, {}, {
		[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
		[ModalEventConstants.EntryPoint] = source2,
	}, ModalEventConstants.ModalContextSysUpsell)

	if FFlagPushPermissionRequestOpensAndroidSettings then
		requestPushNotificationPermission({ allowOpenSettings = true }):andThen(function(p)
			logRequestResult(source2, ModalEventConstants.RequestSuccess, p)
		end, function(err)
			logRequestResult(source2, ModalEventConstants.RequestFailed, err)
		end)
	else
		requestPushNotificationPermission():andThen(function()
			default:logRobloxTelemetryEvent(
				PushUpsellEventConfig,
				{},
				{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess },
				ModalEventConstants.ModalContextSysUpsell
			)
		end, function()
			default:logRobloxTelemetryEvent(
				PushUpsellEventConfig,
				{},
				{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed },
				ModalEventConstants.ModalContextSysUpsell
			)
		end)
	end
end