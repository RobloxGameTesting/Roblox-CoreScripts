local AppStorageService = game:GetService("AppStorageService")

local Package = script.Parent.Parent.Parent

local React = require(Package.React)
local ReactRoblox = require(Package.ReactRoblox)
local UIBlox = require(Package.UIBlox)
local default = require(Package.PermissionsProtocol).PermissionsProtocol.default
local default2 = require(Package.LoggingProtocol).default

local useState = React.useState
local useCallback = React.useCallback
local useLocalization = require(Package.Localization).Hooks.useLocalization
local sendEventDeferred = require(Package.NotificationsCommon).sendEventDeferred
local ModalEventConstants = require(script.Parent.Parent.Analytics.ModalEventConstants)
local PushUpsellEventName = require(script.Parent.Parent.Analytics.RobloxTelemetryConfigs.PushUpsellEventName)
local PushNotificationsUpsellUtils = require(script.Parent.Parent.Util.PushNotificationsUpsellUtils)
local mergeEventFields = require(script.Parent.Parent.Util.mergeEventFields)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local GetFFlagLuaAppPushUpsellDeprecateOldEvents = require(Package.SharedFlags).GetFFlagLuaAppPushUpsellDeprecateOldEvents

return function(props)
	local localization = useLocalization(props.TranslationKeys)
	local onActivated = useCallback(function()
		PushNotificationsUpsellUtils.setPushEduUpsellResponse(AppStorageService, "Deny")
		PushNotificationsUpsellUtils.setPushEduUpsellResponseTimestamp(AppStorageService, os.time())
		if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
			sendEventDeferred(ModalEventConstants.ModalContextPushEduUpsell, ModalEventConstants.OptInPushEventName, {
				[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
				[ModalEventConstants.Button] = ModalEventConstants.Cancel,
			})
		end

		default2:logRobloxTelemetryEvent(
			PushUpsellEventName,
			{},
			mergeEventFields({
				[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
				[ModalEventConstants.Button] = ModalEventConstants.Cancel,
			}, props.ExtraEventFields),
			ModalEventConstants.ModalContextPushEduUpsell
		)
		props.CloseModal()
	end, { props.CloseModal, props.ExtraEventFields })

	local onActivated2 = useCallback(
		function()
			if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
				sendEventDeferred(
					ModalEventConstants.ModalContextPushEduUpsell,
					ModalEventConstants.OptInPushEventName,
					{
						[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
						[ModalEventConstants.Button] = ModalEventConstants.Confirm,
					}
				)
			end

			default2:logRobloxTelemetryEvent(
				PushUpsellEventName,
				{},
				mergeEventFields({
					[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
					[ModalEventConstants.Button] = ModalEventConstants.Confirm,
				}, props.ExtraEventFields),
				ModalEventConstants.ModalContextPushEduUpsell
			)

			PushNotificationsUpsellUtils.setPushEduUpsellResponse(AppStorageService, "Allow")
			PushNotificationsUpsellUtils.setPushEduUpsellResponseTimestamp(AppStorageService, os.time())

			default2:logRobloxTelemetryEvent(
				PushUpsellEventName,
				{},
				mergeEventFields({
					[ModalEventConstants.ActionType] = ModalEventConstants.Opened,
					[ModalEventConstants.EntryPoint] = "LuaPushUpsellModal",
				}, props.ExtraEventFields),
				ModalEventConstants.ModalContextSysUpsell
			)

			default:requestPermissions({ default.Permissions.POST_NOTIFICATIONS }):andThen(function(_)
				PushNotificationsUpsellUtils.setPushSysUpsellPromptTimestamp(AppStorageService, os.time())
				if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
					sendEventDeferred(
						ModalEventConstants.ModalContextSysUpsell,
						ModalEventConstants.OptInPushEventName,
						{ [ModalEventConstants.ActionType] = ModalEventConstants.Opened }
					)
					sendEventDeferred(
						ModalEventConstants.ModalContextSysUpsell,
						ModalEventConstants.OptInPushEventName,
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess }
					)
				end

				default2:logRobloxTelemetryEvent(
					PushUpsellEventName,
					{},
					mergeEventFields(
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestSuccess },
						props.ExtraEventFields
					),
					ModalEventConstants.ModalContextSysUpsell
				)
			end, function(_)
				if not GetFFlagLuaAppPushUpsellDeprecateOldEvents() then
					sendEventDeferred(
						ModalEventConstants.ModalContextSysUpsell,
						ModalEventConstants.OptInPushEventName,
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed }
					)
				end
				default2:logRobloxTelemetryEvent(
					PushUpsellEventName,
					{},
					mergeEventFields(
						{ [ModalEventConstants.ActionType] = ModalEventConstants.RequestFailed },
						props.ExtraEventFields
					),
					ModalEventConstants.ModalContextSysUpsell
				)
			end)

			props.CloseModal()
		end,
		{
			props.CloseModal,
			props.ExtraEventFields,
			localization,
		}
	)

	local screenSize, setScreenSize = useState(Vector2.new(800, 600))
	local callback = useCallback(function(guiObject)
		setScreenSize(guiObject.AbsoluteSize)
	end, { setScreenSize })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		[ReactRoblox.Change.AbsoluteSize] = callback,
	}, {
		ConfirmationPrompt = React.createElement(InteractiveAlert, {
			screenSize = screenSize,
			title = localization.Heading,
			bodyText = localization.Body,
			richText = true,
			buttonStackInfo = {
				buttons = {
					{
						props = {
							onActivated = onActivated,
							text = localization.CancelAction,
						},
						isDefaultChild = true,
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = onActivated2,
							text = localization.ConfirmAction,
						},
						isDefaultChild = false,
					},
				},
			},
		}),
	})
end