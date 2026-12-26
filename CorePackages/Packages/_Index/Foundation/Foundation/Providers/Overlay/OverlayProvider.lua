local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)

local getMainGui = require(Foundation.Utility.getMainGui)
local withDefaults = require(Foundation.Utility.withDefaults)
local useStyleSheet = require(Foundation.Providers.Style.StyleSheetContext).useStyleSheet
local Types = require(Foundation.Components.Types)

local OverlayContext = require(script.Parent.OverlayContext)
local ViewportBreakpointContext = require(script.Parent.ViewportBreakpointContext)
local useKeyboardAwareSize = require(script.Parent.useKeyboardAwareSize)
local useSharedViewportBreakpoint = require(script.Parent.useSharedViewportBreakpoint)

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local v = {
	DisplayOrder = Constants.MAX_LAYOUT_ORDER - 1,
}

local function OverlayProvider(p)
	local result = withDefaults(p, v)
	local state, ref = React.useState(result.gui)
	local state2, setState = React.useState(false)
	local parent = if not result.gui then state and state.Parent else nil
	local size = useKeyboardAwareSize(parent)
	local styleSheet = useStyleSheet()

	local requestOverlay = React.useCallback(function()
		if result.gui == nil then
			setState(true)
		end
	end, { result.gui })

	local mainGui = if result.gui == nil and state2 then getMainGui() else nil

	local v2 = result.gui == nil and mainGui ~= nil and state2
	local instance = if result.gui ~= nil then result.gui else state
	local screen = if result.gui ~= nil then result.gui else parent
	local sharedViewportBreakpoint
	if Flags.FoundationSharedViewportBreakpoint then
		sharedViewportBreakpoint = useSharedViewportBreakpoint(screen)
	end

	local value = React.useMemo(function()
		return {
			requestOverlay = requestOverlay,
			instance = instance,
			screen = screen,
		}
	end, { requestOverlay, instance, screen })

	return React.createElement(OverlayContext.Provider, { value = value }, {
		FoundationOverlay = if v2
			then ReactRoblox.createPortal(
				React.createElement("ScreenGui", {
					Enabled = true,

					DisplayOrder = result.DisplayOrder,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
					SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
					ClipToDeviceSafeArea = false,
				}, {
					SafeAreaFrame = React.createElement("Frame", {
						Size = size,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ref = ref,
					}),
					FoundationStyleLink = React.createElement("StyleLink", {
						StyleSheet = styleSheet,
					}),
				}),
				mainGui
			)
			else nil,

		Children = if Flags.FoundationSharedViewportBreakpoint
			then React.createElement(
				ViewportBreakpointContext.Provider,
				{ value = sharedViewportBreakpoint },
				result.children
			)
			else React.createElement(React.Fragment, nil, result.children),
	})
end

return OverlayProvider