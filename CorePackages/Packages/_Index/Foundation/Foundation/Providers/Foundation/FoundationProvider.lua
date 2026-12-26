local Package = script.Parent.Parent
local parent = Package.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ContextStack = require(parent2.ReactUtils).ContextStack
local Flags = require(parent.Utility.Flags)

local Cursor = require(Package.Cursor)
local Overlay = require(Package.Overlay)
local PanelsProvider = require(Package.StudioPanels.PanelsProvider)
local PluginProvider = require(Package.Plugin.PluginProvider)
local PreferencesProvider = require(Package.Preferences.PreferencesProvider)
local ResponsiveContext = require(Package.Responsive.ResponsiveContext)
local ResponsiveProvider = require(Package.Responsive.ResponsiveProvider)
local StyleProvider = require(Package.Style.StyleProvider)
local Types = require(parent.Components.Types)
local WidgetsProvider = require(Package.StudioWidgets.WidgetsProvider)
local ElevationProvider = require(Package.Elevation.ElevationProvider).ElevationProvider
local ScreenRegionProvider = require(Package.ScreenRegion.ScreenRegionProvider).ScreenRegionProvider
local isPluginElevated = require(Package.Plugin.isPluginElevated)

local v = table.freeze({})

local function FoundationProvider(props)
	local props2
	if props.preferences then
		props2 = props.preferences
	elseif Flags.FoundationProviderStableEmptyTable then
		props2 = v
	else
		props2 = {}
	end
	local config
	if props.responsiveConfig then
		config = props.responsiveConfig
	elseif Flags.FoundationProviderStableEmptyTable then
		config = v
	else
		config = {}
	end

	local children = {
		React.createElement(PluginProvider, { plugin = props.plugin }),
		React.createElement(ElevationProvider, nil),
		React.createElement(PreferencesProvider, props2),
		React.createElement(StyleProvider, {
			themeName = props.themeName,
			colorMode = props.colorMode,

			theme = props.theme,
			device = props.device,
			derives = props.derives,
			scale = props2.scale,
			tokenOverrides = props.tokenOverrides,
		}),
		React.createElement(ResponsiveProvider, { config = config }),
		React.createElement(
			Overlay,
			if typeof(props.overlayGui) == "table" then { DisplayOrder = props.overlayGui.DisplayOrder } else {
				gui = props.overlayGui,
			}
		),
		React.createElement(Cursor),
	}
	if Flags.FoundationScreenRegionProvider then
		table.insert(children, React.createElement(ScreenRegionProvider, nil))
	end
	if props.plugin and isPluginElevated(props.plugin) then
		table.insert(children, React.createElement(WidgetsProvider, {}))
		table.insert(children, React.createElement(PanelsProvider, {}))
	end

	return React.createElement(ContextStack, { providers = children }, props.children)
end

return FoundationProvider