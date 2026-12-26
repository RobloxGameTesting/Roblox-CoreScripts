local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local options = {
	dampingRatio = 0.9,
	frequency = 6,
}

local function useAiOverviewExpansion(data)
	local sectionGap = if data.hasHeader and data.hasExpandableBody then data.sectionGap else 0
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local ref = React.useRef(false)

	local state3, setState3 = React.useState(nil)
	local state4, setState4 = React.useState(nil)
	local onHeaderAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState4(guiObject.AbsoluteSize.Y)
	end, {})
	local onContentAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize.Y)
	end, {})

	local compactHeight = data.compactHeight
	local buttonHeight = data.buttonHeight
	local flag = compactHeight ~= nil and compactHeight > 0
	local compactHeight2 = if flag then compactHeight else 0
	local state5 = state3 or 0
	local v = if data.hasHeader then (state4 or 0) + sectionGap else 0
	local sum = buttonHeight + data.sectionGap
	local flag2 = not flag or not data.hasHeader or state4 ~= nil
	local flag3 = not flag or not data.hasExpandableBody or state3 ~= nil

	local v2 = if flag then math.max(0, compactHeight2 - v - sum) else 0

	local v3 = flag and flag2 and flag3 and v2 > 0 and state5 > v2 + 1

	local shouldReserveCompactHeight = flag and data.hasExpandableBody and not state and not (flag2 and flag3)
	local isCompact = v3 and not state
	local v4 = v3 and state and not state2
	local useCompactViewport = shouldReserveCompactHeight or isCompact or v4
	local reducedMotion = data.reducedMotion
	local v5 = if state then state5 elseif useCompactViewport then v2 else 0

	local callback = React.useCallback(function()
		if ref.current then
			ref.current = false
			setState2(true)
		end
	end, {})

	local animatedViewportHeight, fn = ReactOtter.useAnimatedBinding(v5, callback)

	local onExpand = React.useCallback(function()
		setState(true)

		if not v3 then
			return
		end

		if reducedMotion then
			ref.current = false
			setState2(true)
			fn((ReactOtter.instant(state5)))
			return
		end

		ref.current = true
		setState2(false)
		fn((ReactOtter.spring(state5, options)))
	end, { state5, v3, reducedMotion, fn })

	React.useLayoutEffect(
		function()
			if v4 then
				return
			end

			ref.current = false
			fn((ReactOtter.instant(v5)))
		end,
		{
			v5,
			v4,
			fn,
		}
	)

	return {
		isCompact = isCompact,
		shouldReserveCompactHeight = shouldReserveCompactHeight or isCompact,

		useCompactViewport = useCompactViewport,
		animatedViewportHeight = animatedViewportHeight,
		onExpand = onExpand,
		onHeaderAbsoluteSizeChanged = onHeaderAbsoluteSizeChanged,
		onContentAbsoluteSizeChanged = onContentAbsoluteSizeChanged,
	}
end

return useAiOverviewExpansion