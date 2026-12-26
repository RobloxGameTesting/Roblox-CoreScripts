local initialState = { phase = "Home", progress = 0 }
local v = { phase = "World", progress = 1 }

local function reduce(state, p)
	if p.type == "Expand" then
		if state.phase == "Home" or state.phase == "Collapsing" then
			return { phase = "Expanding", progress = state.progress }
		end
		return state
	elseif p.type == "Collapse" then
		if state.phase == "World" or state.phase == "Expanding" then
			return { phase = "Collapsing", progress = state.progress }
		end
		return state
	elseif p.type == "Progress" then
		local progress = math.clamp(p.progress, 0, 1)
		if state.phase == "Expanding" then
			return if progress >= 1 then v else { phase = "Expanding", progress = progress }
		elseif state.phase == "Collapsing" then
			return if progress <= 0 then initialState else { phase = "Collapsing", progress = progress }
		end
		return state
	elseif p.type == "Settle" then
		return if state.phase == "Expanding" then v elseif state.phase == "Collapsing" then initialState else state
	end
	return if state.phase == "Home" then state else initialState
end

local function isTransitioning(kind: string): boolean
	return kind == "Expanding" or kind == "Collapsing"
end

local function getTarget(kind: string): number
	return if kind == "Expanding" or kind == "World" then 1 else 0
end

local function interpolateRect(rect: Rect, rect2: Rect, value: number): Rect
	local alpha = math.clamp(value, 0, 1)
	return Rect.new(rect.Min:Lerp(rect2.Min, alpha), rect.Max:Lerp(rect2.Max, alpha))
end

return {
	initialState = initialState,
	reduce = reduce,
	isTransitioning = isTransitioning,
	getTarget = getTarget,
	interpolateRect = interpolateRect,
}