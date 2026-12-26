local BuildChatCarouselSnap = {}

BuildChatCarouselSnap.FLICK_VELOCITY = 500
BuildChatCarouselSnap.MIN_FLICK_DISTANCE = 10
BuildChatCarouselSnap.EDGE_RESISTANCE = 0.3

function BuildChatCarouselSnap.offsetForIndex(p: number, p2: number, p3: number): number
	return (1 - p) * (p2 + p3)
end

function BuildChatCarouselSnap.clampIndex(value: number, max: number): number
	if max <= 0 then
		return 1
	end
	return math.clamp(value, 1, max)
end

function BuildChatCarouselSnap.nearestIndexForOffset(p: number, p2: number, max: number)
	if p2 <= 0 then
		return 1
	end
	return BuildChatCarouselSnap.clampIndex(math.round(-p / p2) + 1, max)
end

function BuildChatCarouselSnap.resolveSnapIndex(
	p: number,
	value: number,
	value2: number,
	p2: number,
	max: number,
	p3: number?
)
	local v = if p3 ~= nil then p3 else value
	local sign = 0
	if math.abs(value2) >= 500 and math.abs(v) >= 10 then
		if value2 * v > 0 then
			sign = if value2 < 0 then 1 else -1
		end
	elseif p2 > 0 and math.abs(value) >= p2 / 2 then
		sign = if value < 0 then 1 else -1
	end
	return BuildChatCarouselSnap.clampIndex(p + sign, max)
end

function BuildChatCarouselSnap.applyEdgeResistance(p: number, p2: number, p3: number): number
	local flag = p2 <= 1 and p > 0
	local flag2 = p2 >= p3 and p < 0
	if flag or flag2 then
		return p * 0.3
	end
	return p
end

return BuildChatCarouselSnap