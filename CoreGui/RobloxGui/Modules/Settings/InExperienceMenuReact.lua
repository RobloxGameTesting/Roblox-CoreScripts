local CorePackages = game:GetService("CorePackages")
local EventIngestService = game:GetService("EventIngestService")

local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local Analytics = require(CorePackages.Workspace.Packages.Analytics).Analytics
local eventIngest = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventIngest
local InExperienceLocales = require(CorePackages.Workspace.Packages.InExperienceLocales)
local Localization = require(CorePackages.Workspace.Packages.Localization)
local serviceProvider = require(CorePackages.Workspace.Packages.RoactServices).RoactServices.ServiceProvider
local RoactServiceTags = require(CorePackages.Workspace.Packages.RoactServiceTags)

local parent = script.Parent
local Utils = require(parent.Integrations.Utils)

local AppEventIngestService = RoactServiceTags.AppEventIngestService
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local LocalizationProvider = Localization.LocalizationProvider
local GetLocalizationServiceStore = Localization.GetLocalizationServiceStore
local localization = InExperienceLocales.Localization

local FoundationProvider = Foundation.FoundationProvider

local v = { colorMode = Foundation.Enums.ColorMode.Dark }

local function InExperienceMenuReact(props)
	local localizationServiceStore = GetLocalizationServiceStore(false)
	local signalState = SignalsReact.useSignalState(localizationServiceStore.getRobloxLocaleId)
	local localization2 = localization.new(signalState)

	return React.createElement(serviceProvider, {
		services = {
			[AppEventIngestService] = eventIngest.new(EventIngestService),
			[RoactAnalytics] = Analytics.new(),
		},
	}, {
		LocalizationProvider = React.createElement(LocalizationProvider, {
			localization = localization2,
		}, {
			FoundationProvider = React.createElement(FoundationProvider, {
				colorMode = props.theme or v.colorMode,
				device = Utils.getDeviceType(),
			}, props.children),
		}),
	})
end

return React.memo(InExperienceMenuReact)