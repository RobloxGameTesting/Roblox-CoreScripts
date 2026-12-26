local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactOtter = require(parent2.ReactOtter)

local v = {
	hiddenOffset = 1.1,
	openStartOffset = 0.2,
	dampingRatio = 1,
	frequency = 7,
	animateInitialOpen = false,
}

local v2 = {
	hiddenOffset = 1,
	openStartOffset = 1,
	dampingRatio = 1,
	frequency = 4,
	animateInitialOpen = true,
}

local v3 = {
	hiddenOffset = 1,
	openStartOffset = 1,
	dampingRatio = 1,
	frequency = 4,
	animateInitialOpen = false,
}

local v4 = {
	dampingRatio = 1,
	frequency = 4,
}

local function springOptions(data, startingValue: number?) -- 2 equivalent calls inferred from this helper
	return {
		dampingRatio = data.dampingRatio,
		frequency = data.frequency,
		startingValue = startingValue,
	}
end

local function useSlideOpenCloseAnimation(current: boolean, data, p)
	local shouldMount, setShouldMount = React.useState(current)
	local ref = React.useRef(current)
	ref.current = current
	local ref2 = React.useRef(true)

	if current and not shouldMount then
		setShouldMount(true)
	end

	local callback = React.useCallback(function()
		if not ref.current then
			setShouldMount(false)
		end
	end, {})

	local offset, fn = ReactOtter.useAnimatedBinding(if current then 0 else data.hiddenOffset, callback)

	local position = React.useMemo(function()
		return offset:map(function(xScale: number)
			return UDim2.new(xScale, 0, 0, 0)
		end)
	end, { offset })

	React.useEffect(function()
		local refCurrent = ref2.current
		ref2.current = false

		if current then
			setShouldMount(true)
			if refCurrent and not data.animateInitialOpen then
				return
			end
			fn(ReactOtter.spring(0, springOptions(data, data.openStartOffset))) -- inferred equivalent call
		else
			if refCurrent then
				return
			end
			fn(ReactOtter.spring(data.hiddenOffset, springOptions(data))) -- inferred equivalent call
		end
	end, { current, p, data })

	return {
		offset = offset,
		position = position,
		shouldMount = shouldMount,
	}
end

return {
	useSlideOpenCloseAnimation = useSlideOpenCloseAnimation,
	PANEL_SLIDE_CONFIG = v,
	PANEL_ZOOM_CONFIG = v3,
	MENU_SLIDE_CONFIG = v2,
	MOBILE_ZOOM_SPRING = v4,
	MENU_ZOOM_CLOSED_SCALE = 1.25,
	PANEL_RECESS_SCALE = 0.95,
	PANEL_RECESS_TRANSPARENCY = 0.6,
}