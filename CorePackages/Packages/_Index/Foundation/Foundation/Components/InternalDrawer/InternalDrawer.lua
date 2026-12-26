local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local InternalDrawerOpenPhase = require(Foundation.Enums.InternalDrawerOpenPhase)
local ScrollBarVisibility = require(Foundation.Enums.ScrollBarVisibility)
local withDefaults = require(Foundation.Utility.withDefaults)

local InternalDrawerEdgeSwipe = require(script.Parent.InternalDrawerEdgeSwipe)
local InternalDrawerOverlay = require(script.Parent.InternalDrawerOverlay)
local Types = require(script.Parent.Types)
local drawerMotion = require(script.Parent.drawerMotion)
local useInternalDrawerVariants = require(script.Parent.useInternalDrawerVariants)
local useSurfaceWidth = require(script.Parent.useSurfaceWidth)

local v = {
	outerBleed = 0,
	scrolls = true,
	scrollBarVisibility = ScrollBarVisibility.None,
	testId = "--foundation-internal-drawer",
}

local function InternalDrawer(p, ref)
	local result = withDefaults(p, v)
	local internalDrawerVariants = useInternalDrawerVariants(result.layout, result.side)
	local _, travel = useSurfaceWidth(result.width, internalDrawerVariants.surface.margin, result.outerBleed)
	local state, setState = React.useState(result.isOpen)
	local state2, setState2 = React.useState(InternalDrawerOpenPhase.Idle)
	local ref2 = React.useRef(state2)
	ref2.current = state2
	local ref3 = React.useRef(result.isOpen)
	local drag, setDrag = drawerMotion.useDrag()
	if result.isOpen and not state then
		setState(true)
	end
	if result.isOpen then
		ref3.current = true
		if state2 ~= InternalDrawerOpenPhase.Idle then
			setState2(InternalDrawerOpenPhase.Idle)
		end
	end

	React.useEffect(function()
		if state2 == InternalDrawerOpenPhase.Requested and not result.isOpen then
			setState2(InternalDrawerOpenPhase.Settling)
		end
	end, { state2, result.isOpen })

	local onCloseComplete = result.onCloseComplete
	local onExited = React.useCallback(function()
		local current = ref3.current
		ref3.current = false
		setState(false)
		setState2(InternalDrawerOpenPhase.Idle)
		if current and onCloseComplete then
			onCloseComplete()
		end
	end, { onCloseComplete })

	local onRequestOpen = result.onRequestOpen
	local setPhase = React.useCallback(function(p)
		if p == InternalDrawerOpenPhase.Idle and ref2.current ~= InternalDrawerOpenPhase.Pressed then
			return
		end
		setState2(p)
		if p == InternalDrawerOpenPhase.Requested and onRequestOpen ~= nil then
			onRequestOpen()
		end
	end, { onRequestOpen })

	local v2 = state or state2 ~= InternalDrawerOpenPhase.Idle
	if not v2 and result.swipeToOpen == nil then
		return nil
	end

	local joined = Dash.join(result, {
		ref = ref,
		onExited = onExited,
		drag = drag,
		setDrag = setDrag,
		openPhase = state2,
	})

	return React.createElement(React.Fragment, nil, {
		Edge = if result.swipeToOpen ~= nil
			then React.createElement(InternalDrawerEdgeSwipe, {
				config = result.swipeToOpen,
				side = result.side,
				outerBleed = result.outerBleed,
				travel = travel,
				isOpen = result.isOpen,
				zIndex = result.elevation.zIndex,
				setPhase = setPhase,
				setDrag = setDrag,
				testId = result.testId,
			})
			else nil,

		Overlay = if v2 then React.createElement(InternalDrawerOverlay, joined) else nil,
	})
end

return React.memo(React.forwardRef(InternalDrawer))