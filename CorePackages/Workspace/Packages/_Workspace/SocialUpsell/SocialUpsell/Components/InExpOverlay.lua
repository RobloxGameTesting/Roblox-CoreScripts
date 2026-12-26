local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local Rodux = require(parent.Rodux)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local SignalsReact = require(parent.SignalsReact)
local ReactRoblox = require(parent.ReactRoblox)
local RoactRodux = require(parent.RoactRodux)
local createLazyComponent = require(parent.RoactUtils).Components.createLazyComponent
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local localization = Localization.new(LocalizationService.RobloxLocaleId)
local getOverlayStore = require(SocialUpsell.Store.getOverlayStore)

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local Provider = FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local FoundationProvider = Foundation.FoundationProvider
local useOverlay = Foundation.Hooks.useOverlay

local Constants = require(SocialUpsell.Constants)
local OVERLAY_TYPES = Constants.OVERLAY_TYPES

local Types = require(SocialUpsell.Types)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

function OverlayContent(_)
	local overlay = useOverlay()

	local signalState = SignalsReact.useSignalState(getOverlayStore(false).getCurrentOverlay)

	local result = React.useMemo(function()
		return {
			[OVERLAY_TYPES.SocialUpsell] = {
				Component = createLazyComponent(function()
					return require(SocialUpsell.Components.InAppSocialUpsellOverlayWrapper)
				end),
			},
		}
	end, {})

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					getOverlayStore(false).dismissCurrentOverlay()
					object:cancel()
				end),
			},
		}
	end, {})

	if overlay and signalState and signalState.overlayType and result[signalState.overlayType] then
		return ReactRoblox.createPortal(
			React.createElement(FocusRoot, {
				eventHandlers = eventHandlers,
				eventMap = eventMap,
				isAutoFocusRoot = true,
				isIsolated = true,
				shouldRestoreFocus = true,
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			}, {
				Content = React.createElement(
					result[signalState.overlayType].Component,
					signalState.overlayProps or {}
				),
			}),
			overlay
		)
	end
	return nil
end

return function(_)
	local focusNavigationService = React.useMemo(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end, {})

	React.useEffect(function()
		return function()
			if focusNavigationService then
				focusNavigationService:teardown()
			end
		end
	end, { focusNavigationService })

	return React.createElement(RoactRodux.StoreProvider, {
		store = Rodux.Store.new(Rodux.createReducer({}, {}), nil, { Rodux.thunkMiddleware }),
	}, {
		LocalizationProvider = React.createElement(LocalizationProvider, {
			localization = localization,
		}, {
			FoundationProvider = React.createElement(FoundationProvider, nil, {
				FocusProvider = React.createElement(
					ReactFocusNavigation.FocusNavigationContext.Provider,
					{ value = focusNavigationService },
					{
						FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
							Content = React.createElement(OverlayContent),
						}),
					}
				),
			}),
		}),
	})
end