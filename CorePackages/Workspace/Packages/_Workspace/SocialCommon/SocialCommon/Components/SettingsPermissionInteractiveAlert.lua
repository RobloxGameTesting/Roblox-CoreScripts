local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local MessageBusService = game:GetService("MessageBusService")
local AppStorageService = game:GetService("AppStorageService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local LinkingProtocol = require(parent.LinkingProtocol)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Dash = require(parent.Dash)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol

local default = LinkingProtocol.LinkingProtocol.default
local SettingsRoute = LinkingProtocol.Enums.SettingsRoute

local Dialog = Foundation.Dialog
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local AnalyticsFactory = SocialLuaAnalytics.Analytics.AnalyticsFactory
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService
local EventTypes = SocialLuaAnalytics.Analytics.Enums.EventTypes

local FFlagEnableRetryForLinkingProtocolFetch = require(parent.SharedFlags).FFlagEnableRetryForLinkingProtocolFetch
local FIntLinkingProtocolFetchRetries = require(parent.SharedFlags).FIntLinkingProtocolFetchRetries
local FIntLinkingProtocolFetchTimeoutMS = require(parent.SharedFlags).FIntLinkingProtocolFetchTimeoutMS
local FFlagQRInSearchScanner = require(parent.SharedFlags).FFlagQRInSearchScanner

local FFlagRegisterQRCodeKeyInEngine = require(parent.SharedFlags).FFlagRegisterQRCodeKeyInEngine
local text = FFlagRegisterQRCodeKeyInEngine and "ProfileQrCodeCameraSettingsModalSeen" or "ScreenshotEventTracking"
local messageId = MessageBusService:GetMessageId("Realtime", "appResume")

local eventStream = {
	SettingsPermissionInteractiveAlertButtonClick = {
		context = "settingsPermissionInteractiveAlert",
		eventType = EventTypes.ButtonClick,
		formatRulesForAdditionalInfo = {
			settingsRoute = Dash.identity,
			btn = Dash.identity,
		},
	},
	SettingsPermissionInteractiveAlertImpression = {
		context = "settingsPermissionInteractiveAlert",
		eventType = EventTypes.SettingsPermissionInteractiveAlertImpression,
		formatRulesForAdditionalInfo = {
			settingsRoute = Dash.identity,
			settingsAppAvailable = Dash.identity,
		},
	},
}

local accesses = {
	[SettingsRoute.Camera] = PermissionsProtocol.Permissions.CAMERA_ACCESS,
	[SettingsRoute.Contacts] = PermissionsProtocol.Permissions.CONTACTS_ACCESS,
}

local function SettingsPermissionInteractiveAlert(props)
	local dispatch = useDispatch()

	local settingsRoute = props.settingsRoute or props.navigation and props.navigation.getParam("settingsRoute")
	local source = props.source or props.navigation and props.navigation.getParam("source")

	local callback = React.useCallback(function()
		if props.closeCentralOverlayThunk then
			return (dispatch(props.closeCentralOverlayThunk()))
		end
		return props.navigation and props.navigation.pop()
	end, { dispatch, props.closeCentralOverlayThunk, props.navigation })

	local result = React.useMemo(function()
		return AnalyticsFactory.setUpAnalyticsFactory({
			eventLists = { EventStream = eventStream },
			analyticsImpl = { EventStream = DefaultAnalyticsService.EventStream },
			staticInfoForAllEvents = if FFlagQRInSearchScanner then { source = source } else nil,
		})()
	end)

	local v = false
	local v2

	if FFlagEnableRetryForLinkingProtocolFetch then
		for _ = 0, FIntLinkingProtocolFetchRetries do
			local thread = task.spawn(function()
				v, v2 = default:supportsSwitchToSettingsApp(settingsRoute):await()
			end)
			task.wait(FIntLinkingProtocolFetchTimeoutMS / 1000)
			task.cancel(thread)

			if v2 ~= nil then
				break
			end
		end
	else
		v, v2 = default:supportsSwitchToSettingsApp(settingsRoute):await()
	end

	local settingsAppAvailable = v and v2

	React.useEffect(function()
		result.fireAnalyticsEvent("SettingsPermissionInteractiveAlertImpression", {
			settingsRoute = settingsRoute,
			settingsAppAvailable = settingsAppAvailable,
		})
		AppStorageService:SetItem(text, "true")
		AppStorageService:Flush()

		local connection = MessageBusService:Subscribe(
			messageId,
			function()
				PermissionsProtocol.default:hasPermissions({ accesses[settingsRoute] }):andThen(function(p)
					local v = p and p.status == PermissionsProtocol.Status.AUTHORIZED
					if v then
						callback()
					end
				end)
			end,
			false,
			true
		)
		return function()
			connection:Disconnect()
		end
	end, {})

	local appPolicy = useAppPolicy(function(p)
		return p.getShouldShowSettingsPermissionsAdditionalInstructions()
	end)

	local localization = useLocalization({
		notNow = settingsAppAvailable and "CommonUI.Controls.Action.Cancel" or "Feature.SettingsHub.Action.NotNow",
		ok = "Feature.SettingsHub.Action.Ok",

		openSettings = settingsAppAvailable and "Feature.SettingsHub.Action.AllowInSettings"
			or "Feature.SettingsHub.Action.OpenSettings",

		titleCamera = settingsAppAvailable and "Feature.SettingsHub.Prompt.AllowAccessToCamera"
			or "Feature.SettingsHub.Prompt.NeedCameraAccess",

		titleContacts = settingsAppAvailable and "Feature.SettingsHub.Prompt.AllowAccessToContacts"
			or "Feature.SettingsHub.Prompt.NeedContactsAccess",

		bodyTextCamera = settingsAppAvailable and "Feature.SettingsHub.Description.CameraPermissionRequestQRCode"
			or "Feature.SettingsHub.Description.QRCodeCameraPermissionIOS",

		bodyTextContacts = settingsAppAvailable and "Feature.SettingsHub.Description.ContactsPermissionRequest"
			or "Feature.SettingsHub.Description.ContactsPermissionIOS",
		additionalInstructionsContactsDeeplinkSupported = "Feature.SettingsHub.Description.ContactsPermissionAndroid",
		additionalInstructionsContactsDeeplinkNotSupported = "Feature.SettingsHub.Description.ContactsPermissionAndroidDeeplinkNotSupported",
		additionalInstructionsCameraDeeplinkSupported = "Feature.SettingsHub.Description.QRCodeCameraPermissionAndroid",
		additionalInstructionsCameraDeeplinkNotSupported = "Feature.SettingsHub.Description.QRCodeCameraPermissionAndroidDeeplinkNotSupported",
	})

	local texts = {
		[SettingsRoute.Camera] = localization.titleCamera,
		[SettingsRoute.Contacts] = localization.titleContacts,
	}

	local texts2 = {
		[SettingsRoute.Camera] = localization.bodyTextCamera,
		[SettingsRoute.Contacts] = localization.bodyTextContacts,
	}

	local dict = {
		[SettingsRoute.Contacts] = {
			deepLinkSupported = localization.additionalInstructionsContactsDeeplinkSupported,
			deepLinkNotSupported = localization.additionalInstructionsContactsDeeplinkNotSupported,
		},
		[SettingsRoute.Camera] = {
			deepLinkSupported = localization.additionalInstructionsCameraDeeplinkSupported,
			deepLinkNotSupported = localization.additionalInstructionsCameraDeeplinkNotSupported,
		},
	}

	local onActivated = React.useCallback(function()
		result.fireAnalyticsEvent("SettingsPermissionInteractiveAlertButtonClick", {
			settingsRoute = settingsRoute,
			btn = "notNow",
		})
		return callback()
	end, { props.navigation })

	local onActivated2 = React.useCallback(function()
		result.fireAnalyticsEvent("SettingsPermissionInteractiveAlertButtonClick", {
			settingsRoute = settingsRoute,
			btn = "ok",
		})
		return callback()
	end, { props.navigation })

	local onActivated3 = React.useCallback(function()
		result.fireAnalyticsEvent("SettingsPermissionInteractiveAlertButtonClick", {
			settingsRoute = settingsRoute,
			btn = "openSettings",
		})
		return default:switchToSettingsApp(settingsRoute)
	end, { props.navigation })

	local actions
	if settingsAppAvailable then
		actions = {
			{
				text = localization.openSettings,
				variant = ButtonVariant.Emphasis,
				onActivated = onActivated3,
			},
			{
				text = localization.notNow,
				variant = ButtonVariant.Standard,
				onActivated = onActivated,
			},
		}
	else
		actions = {
			{
				text = localization.ok,
				variant = ButtonVariant.Emphasis,
				onActivated = onActivated2,
			},
		}
	end

	return React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		hasBackdrop = false,
		disablePortal = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = texts[settingsRoute],
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Body = React.createElement(
					View,
					{ tag = "col gap-small size-full-0 auto-y" },
					{
						BodyText = React.createElement(Dialog.Text, {
							LayoutOrder = 1,
							Text = texts2[settingsRoute],
						}),
						AdditionalInstructions = if appPolicy
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = dict[settingsRoute][settingsAppAvailable and "deepLinkSupported" or "deepLinkNotSupported"],
								tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
							})
							else nil,
					}
				),
			}
		),

		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			orientation = Orientation.Vertical,
			actions = actions,
		}),
	})
end

return SettingsPermissionInteractiveAlert