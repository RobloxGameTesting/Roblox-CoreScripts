local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local useSelector = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useSelector

local UIBlox = require(CorePackages.Packages.UIBlox)

local useStyle = UIBlox.Core.Style.useStyle

local ReactFocusNavigation = require(CorePackages.Packages.ReactFocusNavigation)

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local Package = script.Parent.Parent
local Colors = require(Package.Colors)
local OverlayComponents = require(Package.Components.OverlayComponents)

local function selectOverlayComponent(p)
	return OverlayComponents[p.overlay.overlay]
end

local function selectOverlayProps(p)
	return p.overlay.overlayProps
end

local function Overlay(_)
	local result = useSelector(selectOverlayComponent)
	local props = useSelector(selectOverlayProps)
	local style = useStyle()

	return React.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = focusNavigationService },
		{
			FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
				FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
					surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
					isIsolated = true,
					isAutoFocusRoot = true,
				}, {
					OverlayContainer = React.createElement("Frame", {
						BackgroundTransparency = style.Tokens.Color.Common.Scrim.Transparency,
						BackgroundColor3 = Colors.Black,
						BorderSizePixel = 0,
						Size = UDim2.fromScale(1, 1),
						Visible = result ~= nil,
					}, {
						Overlay = result and React.createElement(result, props) or nil,
					}),
				}),
			}),
		}
	)
end

return Overlay