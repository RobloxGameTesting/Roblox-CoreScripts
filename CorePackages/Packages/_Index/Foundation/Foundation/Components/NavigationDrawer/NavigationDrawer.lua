local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)
local InternalDrawer = require(Foundation.Components.InternalDrawer)
local InternalDrawerBackdrop = require(Foundation.Enums.InternalDrawerBackdrop)
local InternalDrawerLayout = require(Foundation.Enums.InternalDrawerLayout)
local InternalDrawerShadow = require(Foundation.Enums.InternalDrawerShadow)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)
local Types = require(Foundation.Components.InternalDrawer.Types)
local OnCloseCallbackReason = require(Foundation.Enums.OnCloseCallbackReason)
local SwipeBehavior = require(Foundation.Enums.SwipeBehavior)
local useElevation = require(Foundation.Providers.Elevation.useElevation)
local useHardwareInsets = require(Foundation.Components.Sheet.useHardwareInsets)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {}
local v2 = {}

local options = {
	testId = "--foundation-navigation-drawer",
	width = 320,
}

local function NavigationDrawer(p, ref)
	local result = withDefaults(p, options)
	local elevation = useElevation(ElevationLayer.Drawer, { stackAboveOwner = false })
	local overlay = useOverlay()
	local hardwareInsets = useHardwareInsets(overlay)
	local width = useScaledValue(result.width)
	local isOpen = result.swipe == SwipeBehavior.Open or result.swipe == SwipeBehavior.OpenAndDismiss
	local isDismiss = result.swipe == SwipeBehavior.Dismiss or result.swipe == SwipeBehavior.OpenAndDismiss

	return React.createElement(InternalDrawer, {
		elevation = elevation,
		isOpen = result.isOpen,
		onRequestClose = result.onClose,
		onOpenComplete = result.onOpenComplete,
		onCloseComplete = result.onCloseComplete,
		side = InternalDrawerSide.Start,
		width = width,
		outerBleed = hardwareInsets.left,
		backdrop = InternalDrawerBackdrop.Dismissible,
		layout = InternalDrawerLayout.FullBleed,
		shadow = InternalDrawerShadow.Overlay300,
		backgroundColor = "bg-surface-100",
		header = result.header,
		footer = result.footer,
		swipeToDismiss = if isDismiss then v else nil,
		swipeToOpen = if isOpen then v2 else nil,
		onRequestOpen = result.onOpen,
		testId = result.testId,
		ref = ref,
	}, result.children)
end

return React.memo(React.forwardRef(NavigationDrawer))