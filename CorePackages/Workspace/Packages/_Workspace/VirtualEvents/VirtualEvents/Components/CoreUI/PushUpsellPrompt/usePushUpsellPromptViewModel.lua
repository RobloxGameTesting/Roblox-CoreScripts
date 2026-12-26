local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent
local React = require(parent.React)
local Localization = require(parent.Localization)
local default = require(parent.LoggingProtocol).default
local NotificationsUpsell = require(parent.NotificationsUpsell)
local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol
local MouseIconOverrideService = require(parent.CoreScriptsCommon).MouseIconOverrideService
local useScreenSize = require(parent.CoreScriptsRoactCommon).useScreenSize

local fetchInGameRsvpPushUpsell = require(VirtualEvents.Common.fetchInGameRsvpPushUpsell)
local InGameRsvpPushUpsellTypes = require(VirtualEvents.Common.InGameRsvpPushUpsellTypes)
local PushUpsellPromptView = require(script.Parent.PushUpsellPromptView)

local ModalEventConstants = NotificationsUpsell.ModalEventConstants
local PushUpsellEventConfig = NotificationsUpsell.PushUpsellEventConfig
local requestPushNotificationPermission = NotificationsUpsell.requestPushNotificationPermission
local useLocalization = Localization.Hooks.useLocalization

local function usePushUpsellPromptViewModel(player)
	local promptData = player.promptData
	local closePrompt = player.closePrompt
	local isSettings = promptData.path == "Settings"

	local screenSize = useScreenSize()
	local localization = useLocalization({ notNowButton = "Feature.VirtualEvents.NotNowButton" })

	local callback = React.useCallback(function(p, p2: string)
		local clone = table.clone(p)
		clone[ModalEventConstants.EntryPoint] = ModalEventConstants.EntryPointInGameRsvp
		clone[ModalEventConstants.UniverseId] = tostring(game.GameId)
		clone[ModalEventConstants.EventId] = promptData.eventId
		default:logRobloxTelemetryEvent(PushUpsellEventConfig, {}, clone, p2)
	end, { promptData.eventId })

	React.useEffect(function()
		MouseIconOverrideService.push("PushUpsellPromptOverride", Enum.OverrideMouseIconBehavior.ForceShow)
		return function()
			MouseIconOverrideService.pop("PushUpsellPromptOverride")
		end
	end, {})

	React.useEffect(function()
		fetchInGameRsvpPushUpsell.reportImpression(promptData.promptType)
		callback(
			{ [ModalEventConstants.ActionType] = ModalEventConstants.Opened },
			ModalEventConstants.ModalContextPushEduUpsell
		)
	end, {})

	local onConfirm = React.useCallback(function()
		closePrompt()
		callback({
			[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
			[ModalEventConstants.Button] = ModalEventConstants.Confirm,
		}, ModalEventConstants.ModalContextPushEduUpsell)
		if isSettings then
			PermissionsProtocol.default:openNotificationSettings():andThen(function(p)
				local status = if typeof(p) == "table" then p.status else nil
				callback({
					[ModalEventConstants.ActionType] = ModalEventConstants.SettingsOpened,
					[ModalEventConstants.SettingsResult] =
						if typeof(status) == "string" then status else PermissionsProtocol.OpenSettingsStatus.FAILED,
				}, ModalEventConstants.ModalContextSettingsUpsell)
			end, function()
				callback({
					[ModalEventConstants.ActionType] = ModalEventConstants.SettingsOpened,
					[ModalEventConstants.SettingsResult] = PermissionsProtocol.OpenSettingsStatus.FAILED,
				}, ModalEventConstants.ModalContextSettingsUpsell)
			end)
		else
			local function logRequestResult(p: string, p2)
				local openSettingsStatus
				if typeof(p2) == "table" then
					openSettingsStatus = p2.openSettingsStatus
				end

				if typeof(openSettingsStatus) == "string" then
					callback({
						[ModalEventConstants.ActionType] = ModalEventConstants.SettingsOpened,
						[ModalEventConstants.SettingsResult] = openSettingsStatus,
					}, ModalEventConstants.ModalContextSettingsUpsell)
				else
					callback({ [ModalEventConstants.ActionType] = p }, ModalEventConstants.ModalContextSysUpsell)
				end
			end
			callback(
				{ [ModalEventConstants.ActionType] = ModalEventConstants.Opened },
				ModalEventConstants.ModalContextSysUpsell
			)
			requestPushNotificationPermission({ allowOpenSettings = true }):andThen(function(p)
				logRequestResult(ModalEventConstants.RequestSuccess, p)
			end, function(err)
				logRequestResult(ModalEventConstants.RequestFailed, err)
			end)
		end
	end, { closePrompt, callback, isSettings })

	local onCancel = React.useCallback(function()
		closePrompt()
		fetchInGameRsvpPushUpsell.reportDismiss(promptData.promptType)
		callback({
			[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
			[ModalEventConstants.Button] = ModalEventConstants.Cancel,
		}, ModalEventConstants.ModalContextPushEduUpsell)
	end, { closePrompt, callback, promptData.promptType })

	local translations = promptData.translations
	return {
		title = translations.title,
		bodyText = translations.body,
		confirmText = translations.confirm,
		cancelText = translations.cancel or localization.notNowButton,
		screenSize = screenSize,
		onConfirm = onConfirm,
		onCancel = onCancel,
	}
end

return usePushUpsellPromptViewModel