local CorePackages = game:GetService("CorePackages")

local LocalizationService = game:GetService("LocalizationService")

local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local isTenFootInterface = require(CorePackages.Workspace.Packages.AppCommonLib).isTenFootInterface
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local SduiFeatureEntryPoint = require(CorePackages.Workspace.Packages.SduiSharedUtilities).SduiFeatureEntryPoint
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local SduiInExperienceHost = require(script.Parent.SduiInExperienceHost)

local localization

local function getLocalization() -- 1 equivalent call inferred from this helper
	if localization == nil then
		localization = Localization.new(LocalizationService.RobloxLocaleId)
	end
	return localization
end

local function getDefaultDevice() -- 1 equivalent call inferred from this helper
	return if isTenFootInterface() then Foundation.Enums.Device.Console else Foundation.Enums.Device.Desktop
end

local function wrapProvider(p, props, child) -- 4 equivalent calls inferred from this helper
	return React.createElement(p, props, { Child = child })
end

local function SduiInExperienceEntryPoint(props, ref)
	local element = React.createElement(SduiFeatureEntryPoint, {
		configKey = props.configKey,
		identifier = props.identifier,
		appPage = props.surfaceKey,
		routeName = props.routeName,
		additionalAnalyticsData = props.additionalAnalyticsData,
		loadTimer = props.loadTimer,
		onRetry = props.onRetry,
		errorSlot = props.errorSlot,
		loadingSlot = props.loadingSlot,
		shouldDisplayLoading = props.shouldDisplayLoading,
		shouldDisplayError = props.shouldDisplayError,
		onAbsoluteSizeChange = props.onAbsoluteSizeChange,
		extraLocalProps = props.extraLocalProps,
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		AutomaticSize = props.AutomaticSize,
		Position = props.Position,
		ref = ref,
	})

	if not props.disableAppPolicyProvider then
		element = wrapProvider(UniversalAppPolicy.RoactAppPolicy.Provider, { -- inferred equivalent call
			policy = { UniversalAppPolicy.AppFeaturePolicies },
		}, element)
	end

	local provider = wrapProvider(SduiInExperienceHost, { surfaceKey = props.surfaceKey }, element) -- inferred equivalent call

	if not props.disableLocalizationProvider then
		provider = wrapProvider(LocalizationProvider, { localization = getLocalization() }, provider) -- inferred equivalent call
	end

	if not props.disableFoundationProvider then
		provider = wrapProvider(Foundation.FoundationProvider, { -- inferred equivalent call
			colorMode = props.colorMode or Foundation.Enums.ColorMode.Dark,
			device = props.device or getDefaultDevice(), -- inferred equivalent call
		}, provider)
	end

	return provider
end

return React.memo(React.forwardRef(SduiInExperienceEntryPoint))