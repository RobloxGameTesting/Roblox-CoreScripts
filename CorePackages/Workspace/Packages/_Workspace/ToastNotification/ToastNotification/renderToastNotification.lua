local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent
local parent2 = parent.Parent
local dependencies = require(parent.dependencies)
local ToastNotificationWrapper = require(parent.ToastNotificationWrapper)
local React = dependencies.React
local ReactRoblox = dependencies.ReactRoblox
local kind = require(parent.type)
local StyleProviderWithDefaultTheme = require(parent2.Style).StyleProviderWithDefaultTheme
local Foundation = require(parent2.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local Localization = require(parent2.RobloxAppLocales).Localization
local LocalizationProvider = require(parent2.Localization).LocalizationProvider

local ReactFocusNavigation = require(parent2.ReactFocusNavigation)

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
local FocusNavigationUtils = require(parent2.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider

local InGameToastNotificationActionEventReceiver = require(script.Parent.InGameToastNotificationActionEventReceiver)
local SecurityAlertEventReceiver = require(script.Parent.receivers.SecurityAlertEventReceiver)
local clientToastNotificationsEnabled = game:GetEngineFeature("ClientToastNotificationsEnabled")
local GetFFlagEnableSecurityAlertToastCallback = require(parent2.SharedFlags).GetFFlagEnableSecurityAlertToastCallback

local function renderToastNotification(p)
	local toastNotification = Instance.new("Folder")
	toastNotification.Name = "ToastNotification"
	toastNotification.Parent = CoreGui

	local element
	if clientToastNotificationsEnabled then
		element = React.createElement(FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
		}, {
			StyleProvider = React.createElement(
				StyleProviderWithDefaultTheme,
				{ withUiModeSupport = false, withDarkTheme = true },
				{
					LocalizationProvider = React.createElement(
						LocalizationProvider,
						{
							localization = Localization.new(LocalizationService.RobloxLocaleId),
						},
						{
							FocusNavigationProvider = React.createElement(
								ReactFocusNavigation.FocusNavigationContext.Provider,
								{ value = focusNavigationService },
								{
									FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
										React.createElement(InGameToastNotificationActionEventReceiver),
										SecurityAlertEventReceiver = if GetFFlagEnableSecurityAlertToastCallback()
											then React.createElement(SecurityAlertEventReceiver)
											else nil,

										ToastNotificationWrapper = React.createElement(ToastNotificationWrapper, {
											displayOrder = 13,
											renderLocation = p.renderLocation,
										}),
									}),
								}
							),
						}
					),
				}
			),
		})
	else
		element = React.createElement(
			StyleProviderWithDefaultTheme,
			{ withUiModeSupport = false, withDarkTheme = true },
			{
				LocalizationProvider = React.createElement(
					LocalizationProvider,
					{
						localization = Localization.new(LocalizationService.RobloxLocaleId),
					},
					{
						ToastNotificationWrapper = React.createElement(ToastNotificationWrapper, {
							displayOrder = 13,
							renderLocation = p.renderLocation,
						}),
						InGameToastNotificationActionEventReceiver = React.createElement(
							InGameToastNotificationActionEventReceiver
						),
					}
				),
			}
		)
	end

	local root = ReactRoblox.createRoot(toastNotification)
	root:render(element)
end

return renderToastNotification