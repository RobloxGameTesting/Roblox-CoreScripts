local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent
local CoreGui = game:GetService("CoreGui")

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider
local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Roact = require(parent.Roact)
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider

local ChatLineReportStepHandler = require(ChatLineReporting.Components.ChatLineReportStepHandler)

local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local focusNavigationService
local tree

local function unmount()
	if tree then
		Roact.unmount(tree)
		focusNavigationService:teardown()
	end
end

local function initialize(messages)
	local chatLineReportRoot = React.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		OnTopOfCoreBlur = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		LayerCollector = React.createElement(layerCollectorProvider, {}, {
			LocalizationProvider = Roact.createElement(
				LocalizationProvider,
				{
					localization = Localization.new(LocalizationService.RobloxLocaleId),
				},
				{
					FoundationProvider = React.createElement(
						FoundationProvider,
						{ colorMode = "Dark" },
						{
							StyleProvider = React.createElement(
								StyleProviderWithDefaultTheme,
								{ withDarkTheme = true },
								{
									ChatLineReportStepHandler = React.createElement(ChatLineReportStepHandler, {
										unmount = unmount,
										messages = messages,
									}),
								}
							),
						}
					),
				}
			),
		}),
	})
	focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

	tree = Roact.mount(
		React.createElement(ReactFocusNavigation.FocusNavigationContext.Provider, {
			value = focusNavigationService,
		}, {
			FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
				ChatLineReportRoot = chatLineReportRoot,
			}),
		}),
		CoreGui,
		"ChatLineReportRoot"
	)
end

return { initialize = initialize }