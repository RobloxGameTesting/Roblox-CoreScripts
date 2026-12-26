local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local ReactUtils = require(parent.ReactUtils)
local usePrevious = ReactUtils.usePrevious

local Constants = require(Foundation.Constants)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope
local useElevation = require(Foundation.Providers.Elevation.useElevation)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useOverlayTransition = require(Foundation.Utility.useOverlayTransition)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useStableContainer = require(Foundation.Utility.useStableContainer)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ScreenRegion = require(Foundation.Providers.ScreenRegion.ScreenRegion)
local ScreenRegionKind = require(Foundation.Providers.ScreenRegion.ScreenRegionKind)
local useRegionEntry = require(Foundation.Providers.ScreenRegion.useRegionEntry)

local v = { testId = "--foundation-floating-element" }

local function FloatingContent(p)
	local result = Dash.assign({ LayoutOrder = 1 }, p)
	local tokens = useTokens()
	local overlay = useOverlay()
	local owner = useElevation(result.layer, { stackAboveOwner = false })
	local scaledValue = useScaledValue(Constants.FLOATING_MAX_WIDTH)

	local stableContainer, ref = useStableContainer()
	local state, setState = React.useBinding(0)
	local large = tokens.Padding.Large

	local size_800 = tokens.Size.Size_800
	local difference = size_800 - large

	local element = React.createElement(View, {
		ZIndex = owner.zIndex,
		tag = "size-full",
		testId = `{result.testId}--container`,
	}, {
		Transition = React.createElement(View, {
			ZIndex = owner.zIndex,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = result.progress:map(function(value: number)
				return UDim2.new(0.5, 0, 1, difference + (1 - value) * tokens.Size.Size_800)
			end),
			Size = state:map(function(value: number)
				return UDim2.new(1, difference * 2, 0, value + size_800 * 2)
			end),
			sizeConstraint = {
				MaxSize = Vector2.new(scaledValue + size_800 * 2, math.huge),
			},

			GroupTransparency = if result.isAnimating
				then result.progress:map(function(value: number)
					return 1 - value
				end)
				else nil,

			ref = ref,
			testId = `{result.testId}--transition`,
		}),
	})

	local element2 = React.createElement(View, {
		padding = UDim.new(0, size_800),
		tag = "col align-x-center size-full",
	}, {
		Content = React.createElement(
			View,
			Dash.assign(
				withCommonProps(result, {
					tag = "col align-x-center size-full-0 auto-y",
					ref = result.forwardRef,
				}),
				{
					onAbsoluteSizeChanged = function(guiObject)
						setState(guiObject.AbsoluteSize.Y)
						if result.onAbsoluteSizeChanged then
							result.onAbsoluteSizeChanged(guiObject)
						end
					end,
				}
			),
			React.createElement(ElevationOwnerScope, { owner = owner }, result.children)
		),
	})

	return React.createElement(React.Fragment, nil, {
		Overlay = if overlay == nil then element else ReactRoblox.createPortal(element, overlay),
		StableContent = ReactRoblox.createPortal(element2, stableContainer),
	})
end

local function InternalFloatingElement(element, forwardRef)
	local result = withDefaults(element, v)
	local isMounted, setIsMounted = React.useState(false)
	local queue = result.queue
	local regionEntry = useRegionEntry(if queue then queue.region else nil, {
		kind = if queue then queue.kind else ScreenRegionKind.FloatingBanner,
		isOpen = result.isOpen,
		isMounted = isMounted,
	})
	local onCloseComplete = result.onCloseComplete

	local overlayTransition = useOverlayTransition({
		isOpen = result.isOpen and regionEntry.isVisible,
		onExited = function()
			if not result.isOpen and onCloseComplete then
				onCloseComplete()
			end
		end,
	})

	local previous = usePrevious(result.isOpen)
	React.useEffect(function()
		if previous and not result.isOpen and not overlayTransition.isMounted and onCloseComplete then
			onCloseComplete()
		end
	end, { previous, result.isOpen, overlayTransition.isMounted, onCloseComplete })

	React.useLayoutEffect(function()
		setIsMounted(overlayTransition.isMounted)
	end, { overlayTransition.isMounted })

	if not overlayTransition.isMounted then
		return nil
	end

	return React.createElement(
		FloatingContent,
		Dash.assign({}, result, {
			progress = overlayTransition.progress,
			isAnimating = overlayTransition.isAnimating,
			forwardRef = forwardRef,
		})
	)
end

return React.memo(React.forwardRef(InternalFloatingElement))