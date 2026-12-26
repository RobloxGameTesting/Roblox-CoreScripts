local HttpService = game:GetService("HttpService")
local InExperienceContainer = script:FindFirstAncestor("InExperienceContainer")
local LocalizationService = game:GetService("LocalizationService")
local IXPService = game:GetService("IXPService")
local parent = InExperienceContainer.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local openWebview = require(InExperienceContainer.Http.openWebview)
local RoactRodux = require(parent.RoactRodux)
local fetchingStatus = require(parent.Http).Reducers.FetchingStatus
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local AppLinking = require(parent.RoactServiceTags).AppLinking
local LinkingProtocol = require(parent.LinkingProtocol).LinkingProtocol
local Analytics = require(parent.Analytics).Analytics
local requestInternalWrapper = require(parent.Http).NetworkLayers.requestInternalWrapper
local RoactServices = require(parent.RoactServices).RoactServices
local providerContainer = require(parent.RoactUtils).Components.ProviderContainer
local useSelectedTheme = require(parent.RoactUtils).Hooks.useSelectedTheme
local RoactAppExperiment = require(parent.RoactAppExperiment)
local RoactAppPolicy = require(parent.UniversalAppPolicy).RoactAppPolicy
local AppFeaturePolicies = require(parent.UniversalAppPolicy).AppFeaturePolicies
local Localization = require(parent.RobloxAppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local UIBlox = require(parent.UIBlox)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local CursorProvider = UIBlox.App.SelectionCursor.CursorProvider
local Rodux = require(parent.Rodux)
local AuthCommon = require(parent.AuthCommon)
local CountryCodeList = AuthCommon.Reducers.CountryCodeList
local Cryo = require(parent.Cryo)

local GetFFlagInExperienceContainerScreenSizeReducer = require(parent.SharedFlags).GetFFlagInExperienceContainerScreenSizeReducer
local SetScreenSize = if GetFFlagInExperienceContainerScreenSizeReducer()
	then require(InExperienceContainer.Actions.SetScreenSize)
	else nil

local GetFFlagInExperienceContainerAppLinking = require(parent.SharedFlags).GetFFlagInExperienceContainerAppLinking

local GetFFlagInExperienceContainerRespectUserTheme = require(parent.SharedFlags).GetFFlagInExperienceContainerRespectUserTheme
local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList

local v = { reducer = {} }

local function InExperienceProviderContainer(p)
	local selectedTheme = useSelectedTheme()
	local union = Cryo.Dictionary.union(v, p)
	local only = React.Children.only(union.children)

	local list = { Rodux.thunkMiddleware }

	local store = Rodux.Store.new(
		Rodux.combineReducers(Cryo.Dictionary.join({
			CountryCodeList = if FFlagUseSignalsForCountryCodeList then nil else CountryCodeList,
			FetchingStatus = fetchingStatus,
			ScreenSize = if GetFFlagInExperienceContainerScreenSizeReducer()
				then Rodux.createReducer(Vector2.new(400, 400), {
					[SetScreenSize.name] = function(_, p)
						return p.screenSize
					end,
				})
				else function(_, _): Vector2
					return Vector2.new(400, 400)
				end,
		}, union.reducer)),
		nil,
		list
	)

	local providers = {}

	table.insert(providers, {
		class = StyleProviderWithDefaultTheme,
		props = {
			withDarkTheme = not GetFFlagInExperienceContainerRespectUserTheme() or selectedTheme ~= "light",
		},
	})

	table.insert(providers, {
		class = RoactRodux.StoreProvider,
		props = { store = store },
	})

	table.insert(providers, {
		class = LocalizationProvider,
		props = {
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
	})

	table.insert(providers, {
		class = RoactAppExperiment.Provider,
		props = { value = IXPService },
	})

	table.insert(providers, {
		class = RoactAppPolicy.Provider,
		props = {
			policy = { AppFeaturePolicies },
		},
	})

	table.insert(providers, {
		class = RoactServices.ServiceProvider,
		props = {
			services = {
				[RoactAnalytics] = Analytics.new(),
				[RoactNetworking] = requestInternalWrapper(HttpService),
				[AppLinking] = if GetFFlagInExperienceContainerAppLinking() then LinkingProtocol.default else nil,
			},
		},
	})

	table.insert(providers, { class = SelectionCursorProvider })

	table.insert(providers, { class = CursorProvider })

	return React.createElement(providerContainer, { providers = providers }, {
		Child = React.cloneElement(only, { showWebpage = openWebview }),
	})
end

return InExperienceProviderContainer