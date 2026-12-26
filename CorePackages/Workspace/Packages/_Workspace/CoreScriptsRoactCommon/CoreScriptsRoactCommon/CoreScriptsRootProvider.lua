local parent = script.Parent
local parent2 = parent.Parent

local LocalizationService = game:GetService("LocalizationService")

local isTenFootInterface = require(parent2.AppCommonLib).isTenFootInterface

local defineFastFlag = game:DefineFastFlag("SwitchCSRootProviderTranslationsPackage", false)

local localization = if defineFastFlag
	then require(parent2.InExperienceLocales).Localization
	else require(parent2.RobloxAppLocales).Localization

local LocalizationProvider = require(parent2.Localization).LocalizationProvider
local DesignTokenProvider = require(parent2.Style).DesignTokenProvider
local Cryo = require(parent2.Cryo)
local React = require(parent2.React)
local Rodux = require(parent2.Rodux)
local RoactRodux = require(parent2.RoactRodux)
local UIBlox = require(parent2.UIBlox)
local Foundation = require(parent2.Foundation)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local RobloxAppEnums = require(parent2.RobloxAppEnums)
local ReactFocusNavigation = require(parent2.ReactFocusNavigation)
local FocusNavigationUtils = require(parent2.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider
local DeviceType = RobloxAppEnums.DeviceType
local gamepadDisconnectTokenMapper = require(parent2.InputUi).Gamepad.GamepadDisconnectTokenMapper
local InteractionFeedback = require(parent2.InteractionFeedback)
local FeedbackManagerInjectionContextProvider = InteractionFeedback.FeedbackManagerInjectionContextProvider

local AppInteractionFeedbackProvider = require(parent2.RobloxAppInteractionFeedbackConfig).AppInteractionFeedbackProvider

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

local v = {
	themeName = "dark",
	fontName = "gotham",

	deviceType = if isTenFootInterface() then DeviceType.Console else DeviceType.Desktop,
}

local function CoreScriptsRootProvider(props)
	local joined = Cryo.Dictionary.join(v, props.styleOverride or {})

	local tree = React.createElement(RoactRodux.StoreProvider, {
		store = Rodux.Store.new(function(resolve)
			return resolve
		end, {}, {}),
	}, {
		AppStyleProvider = React.createElement(UIBlox.App.Style.AppStyleProvider, { style = joined }, {
			DesignTokenProvider = React.createElement(DesignTokenProvider, {
				tokenMappers = { GamepadDisconnect = gamepadDisconnectTokenMapper },
			}, {
				CursorProvider = React.createElement(SelectionCursorProvider, {}, {
					LocalizationProvider = React.createElement(
						LocalizationProvider,
						{
							localization = localization.new(LocalizationService.RobloxLocaleId),
						},
						{
							FocusNavigationProvider = React.createElement(
								ReactFocusNavigation.FocusNavigationContext.Provider,
								{ value = focusNavigationService },
								{
									FocusNavigationRegistryProvider = React.createElement(
										Provider,
										nil,
										props.children
									),
								}
							),
						}
					),
				}),
			}),
		}),
	})

	local tree2 = React.createElement(Foundation.FoundationProvider, {
		colorMode =
			if joined.themeName == "dark" then Foundation.Enums.ColorMode.Dark else Foundation.Enums.ColorMode.Light,
		device = if joined.deviceType == DeviceType.Console
			then Foundation.Enums.Device.Console
			else Foundation.Enums.Device.Desktop,
	}, { tree = tree })

	local element = React.createElement(AppInteractionFeedbackProvider, {}, {
		tree = React.createElement(FeedbackManagerInjectionContextProvider, nil, { tree = tree2 }),
	})

	return element
end

return CoreScriptsRootProvider