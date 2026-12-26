local SnapMath = {}

function SnapMath.advanceCriticalDampedSpring(
	seconds: number,
	p: number,
	p2: number,
	p3: number,
	p4: number
): (number, number)
	local v = 2 * math.pi * p4
	local difference = seconds - p2
	local product = v * p3
	local v2 = math.exp(-product)
	local sum = p + v * difference

	local product2 = (difference + sum * p3) * v2
	local product3 = (p - sum * product) * v2

	return p2 + product2, product3
end

function SnapMath.offsetForIndex(value: number, p: number): number
	return (value - 1) * p
end

function SnapMath.clampIndex(value: number, max: number): number
	if max <= 0 then
		return 1
	end
	return math.clamp(value, 1, max)
end

function SnapMath.projectSnapOffset(p: number, p2: number, p3: number): number
	return p - p2 * p3
end

function SnapMath.resolveSnapIndex(p: number, p2: number, p3: number, max: number, p4: number)
	if max <= 0 or p3 <= 0 then
		return 1
	end

	local ratio = p / p3
	local difference = SnapMath.projectSnapOffset(p, p2, p4) - p
	local v = p3 * 0.5

	local value
	if difference > v then
		value = math.floor(ratio) + 2
	elseif difference < -v then
		value = math.ceil(ratio)
	else
		value = math.round(ratio) + 1
	end

	return SnapMath.clampIndex(value, max)
end

function SnapMath.getVisibleWindow(value: number, p: number, endIndex: number)
	if endIndex <= 0 then
		return { startIndex = 1, endIndex = 0 }
	end

	local clampedIndex = SnapMath.clampIndex(value, endIndex)
	return {
		startIndex = math.max(1, clampedIndex - p),
		endIndex = math.min(endIndex, clampedIndex + p),
	}
end

function SnapMath.reindexAfterRemoval(value: number, p: number, max: number)
	if max <= 0 then
		return 1
	end
	if value > p then
		return SnapMath.clampIndex(value - 1, max)
	end
	return SnapMath.clampIndex(value, max)
end

function SnapMath.neighborForRemoval(p: number, p2: number): number
	if p < p2 then
		return p + 1
	end
	return p - 1
end

function SnapMath.nearestIndexForOffset(p: number, p2: number, max: number)
	if max <= 0 then
		return 1
	end
	if p2 <= 0 then
		return 1
	end
	return SnapMath.clampIndex(math.round(p / p2) + 1, max)
end

function SnapMath.resolveSettleIndex(value: number, p: number, p2: number, max: number, p3: number, p4: number?)
	if max <= 0 or p2 <= 0 then
		return SnapMath.clampIndex(value, max)
	end

	local ratio = (p - SnapMath.offsetForIndex(value, p2)) / p2
	local v = value
	if ratio > p3 then
		local v2 = math.max(1, math.round(ratio))
		if p4 ~= nil then
			v2 = math.min(v2, p4)
		end
		v = value + v2
	elseif ratio < -p3 then
		local v2 = math.min(-1, math.round(ratio))
		if p4 ~= nil then
			v2 = math.max(v2, -p4)
		end
		v = value + v2
	end

	return SnapMath.clampIndex(v, max)
end

return SnapMath