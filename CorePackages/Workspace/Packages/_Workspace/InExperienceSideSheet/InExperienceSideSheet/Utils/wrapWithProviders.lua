local LocalizationService = game:GetService("LocalizationService")

local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local Chrome = require(parent.Chrome)
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local Style = require(parent.Style)
local UIBlox = require(parent.UIBlox)

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies
local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy

local Constants = UIBlox.App.Style.Constants
local UiModeStyleProvider = Style.UiModeStyleProvider
local UnibarStyle = Chrome.UnibarStyle

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Provider = FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

local value = {
	isFocused = function(): boolean
		return true
	end,
	addListener = function(_: string, _)
		return {
			remove = function() end,
		}
	end,
}

local function wrapWithProviders(p, items, p2)
	local store = p2 or Rodux.Store.new(function(resolve)
		return resolve or {}
	end)

	local children = p

	if isPioneerLaunch() then
		children = React.createElement(RoactAppPolicy.Provider, {
			policy = { AppFeaturePolicies },
		}, children)
	end

	for _, item in items do
		children = React.createElement(item, nil, children)
	end

	children = React.createElement(RoactNavigation.Provider, { value = value }, children)

	return React.createElement(RoactRodux.StoreProvider, { store = store }, {
		LocalizationProvider = React.createElement(
			LocalizationProvider,
			{
				localization = Localization.new(LocalizationService.RobloxLocaleId),
			},
			{
				UiModeStyleProvider = React.createElement(UiModeStyleProvider, {
					style = {
						themeName = ColorMode.Dark,
						fontName = Constants.FontName.Gotham,
					},
				}, {
					UnibarStyleProvider = React.createElement(UnibarStyle.Provider, {}, {
						FocusNavigationProvider = React.createElement(
							ReactFocusNavigation.FocusNavigationContext.Provider,
							{ value = focusNavigationService },
							{
								Registry = React.createElement(Provider, nil, children),
							}
						),
					}),
				}),
			}
		),
	})
end

return wrapWithProviders