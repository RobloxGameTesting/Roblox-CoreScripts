local AppSplitView = script:FindFirstAncestor("AppSplitView")
local parent = AppSplitView.Parent

local React = require(parent.React)
local FFlagSplitPaneKeepRootStackMounted = require(parent.SharedFlags).FFlagSplitPaneKeepRootStackMounted

local Enums = require(AppSplitView.Common.Enums)

local function toSupportSize(xOffset: number): UDim2
	return UDim2.new(0, xOffset, 1, 0)
end

local function useSplitViewResize(current)
	local navWidth = current.navWidth
	local supportWidth = current.supportWidth
	local isSplitRight = (current.variant or Enums.SplitVariant.SplitRight) == Enums.SplitVariant.SplitRight

	local state, setState = React.useState(current.hasWidthOverride == true)

	local state2, setState2 = React.useBinding(supportWidth)
	local state3, setState3 = React.useBinding(supportWidth)
	local ref = React.useRef(supportWidth)
	local ref2 = React.useRef(current)
	ref2.current = current

	React.useEffect(function()
		if current.hasWidthOverride then
			setState(true)
		end
	end, { current.hasWidthOverride })

	if FFlagSplitPaneKeepRootStackMounted then
		React.useLayoutEffect(function()
			if supportWidth > 0 and ref.current == 0 then
				ref.current = supportWidth
				setState3(supportWidth)
				setState2(supportWidth)
			end
		end, { supportWidth })
	end

	React.useEffect(function()
		setState2(supportWidth)
		if supportWidth == 0 then
			ref.current = 0
			setState3(0)
		end
	end, { supportWidth })

	local onSupportAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		ref.current = x
		setState3(x)
	end, {})

	local onResizerDrag = React.useCallback(function(vector2: Vector2)
		setState(true)
		local current = ref2.current
		local isSplitRight = (current.variant or Enums.SplitVariant.SplitRight) == Enums.SplitVariant.SplitRight
		local sign = if isSplitRight then -1 else 1
		setState2(ref.current + sign * vector2.X)
	end, {})

	local onResizerDragEnd = React.useCallback(function()
		local current = ref2.current
		if current.onSupportPaneWidthChanged then
			current.onSupportPaneWidthChanged(ref.current)
		end
	end, {})

	local callback = React.useCallback(function(x: number)
		return UDim2.new(0, navWidth + x, 0, 0)
	end, { navWidth })

	local callback2 = React.useCallback(function(x: number)
		return UDim2.new(1, -(navWidth + x), 1, 0)
	end, { navWidth })

	local callback3 = React.useCallback(function(x: number): UDim2
		local xOffset = if isSplitRight then -x - 12 else navWidth + x - 12
		return if isSplitRight then UDim2.new(1, xOffset, 0, 0) else UDim2.new(0, xOffset, 0, 0)
	end, { navWidth, isSplitRight })

	local callback4 = React.useCallback(function(x: number)
		return UDim2.new(1, -x, 0, 0)
	end, {})

	local contentPosition = React.useMemo(function()
		return if isSplitRight then UDim2.new(0, navWidth, 0, 0) else state3:map(callback)
	end, { isSplitRight, navWidth, callback })

	local contentSize = React.useMemo(function()
		return state3:map(callback2)
	end, { callback2 })

	local supportPosition = React.useMemo(function()
		return if isSplitRight then state3:map(callback4) else UDim2.new(0, navWidth, 0, 0)
	end, { isSplitRight, navWidth, callback4 })

	local result = React.useMemo(function()
		return state2:map(toSupportSize)
	end, {})

	local supportSize = if state then result else nil

	local resizerPosition = React.useMemo(function()
		return state3:map(callback3)
	end, { callback3 })

	return {
		contentPosition = contentPosition,
		contentSize = contentSize,
		supportPosition = supportPosition,
		supportSize = supportSize,
		resizerPosition = resizerPosition,
		resizerHitWidth = 24,
		onSupportAbsoluteSizeChanged = onSupportAbsoluteSizeChanged,
		onResizerDrag = onResizerDrag,
		onResizerDragEnd = onResizerDragEnd,
	}
end

return useSplitViewResize