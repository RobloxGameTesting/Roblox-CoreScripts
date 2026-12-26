local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local LeaderboardStore = require(parent.LeaderboardStore)

local LocalizationService = game:GetService("LocalizationService")
local InExperienceLocales = require(parent.InExperienceLocales)
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local LeaderboardStoreContext = require(Package.Common.LeaderboardStoreContext)
local LayoutValuesContext = require(Package.Common.LayoutValuesContext)
local GameTextTranslatorContext = require(Package.Common.GameTextTranslatorContext)
local PlayerListVisibilityStore = require(Package.Common.PlayerListVisibilityStore)

local CreateLayoutValues = require(Package.Common.CreateLayoutValues)
local PlatformLeaderboardContainer = require(Package.Components.Containers.PlatformLeaderboardContainer)

local FocusNavigationContext = ReactFocusNavigation.FocusNavigationContext
local FocusNavigationService = ReactFocusNavigation.FocusNavigationService
local FFlagEnablePlayerListExposureEvents = require(Package.Flags.FFlagEnablePlayerListExposureEvents)
local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local FFlagPlayerListReskin = require(Package.Flags.FFlagPlayerListReskin)
local FStringPlayerListIXPLayer = require(Package.Flags.FStringPlayerListIXPLayer)

local IXPService = game:GetService("IXPService")

local LeaderboardViewChangeTelemetry
local function getLeaderboardViewChangeTelemetry() -- 1 equivalent call inferred from this helper
	if LeaderboardViewChangeTelemetry == nil then
		LeaderboardViewChangeTelemetry = require(Package.Common.LeaderboardViewChangeTelemetry)
	end
	return LeaderboardViewChangeTelemetry
end

local function fn(props)
	local value, value2

	if FFlagPlayerListReskin then
		value = React.useMemo(function()
			return CreateLayoutValues(props.isTenFoot or false, props.TopBarConstants)
		end, { props.isTenFoot, props.TopBarConstants })
		value2 = React.useMemo(function()
			return FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
		end, {})
	else
		value = CreateLayoutValues(props.isTenFoot or false, props.TopBarConstants)
		value2 = FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end
	local signalState = SignalsReact.useSignalState(props.leaderboardStore)

	if FFlagEnablePlayerListExposureEvents then
		React.useEffect(function()
			IXPService:LogFlagLinkedUserLayerExposure(FStringPlayerListIXPLayer)
		end, {})
	end

	local localization
	if FFlagPlayerListLocalizeGameText then
		localization = React.useMemo(function()
			return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
		end, {})
	end

	if FFlagPlayerListReskin then
		React.useEffect(function()
			local flag = false
			return Signals.createEffect(function(p)
				local effectiveVisible = PlayerListVisibilityStore.getEffectiveVisible(p)
				if flag then
					getLeaderboardViewChangeTelemetry().logVisibility(effectiveVisible, true) -- inferred equivalent call
				else
					flag = true
				end
			end)
		end, {})
	end

	local children
	if FFlagPlayerListReskin then
		children = React.createElement(PlatformLeaderboardContainer, {}, props.children)
	else
		children = props.children
	end

	local leaderboardStoreProvider = React.createElement(LeaderboardStoreContext.Provider, {
		value = signalState,
	}, {
		LayoutValuesProvider = React.createElement(LayoutValuesContext.Provider, { value = value }, {
			FocusNavigationProvider = React.createElement(FocusNavigationContext.Provider, {
				value = value2,
			}, children),
		}),
	})

	local leaderboardTree
	if FFlagPlayerListLocalizeGameText and props.translateGameText then
		leaderboardTree = React.createElement(GameTextTranslatorContext.Provider, {
			value = props.translateGameText,
		}, {
			LeaderboardStoreProvider = leaderboardStoreProvider,
		})
	else
		leaderboardTree = leaderboardStoreProvider
	end

	if FFlagPlayerListLocalizeGameText then
		return React.createElement(LocalizationProvider, { localization = localization }, {
			LeaderboardTree = leaderboardTree,
		})
	end
	return leaderboardTree
end

return React.memo(fn)