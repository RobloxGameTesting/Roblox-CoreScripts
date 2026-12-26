local function getOverflowWindowStart(page: number): number -- 1 equivalent call inferred from this helper
	return math.max(page - 2, 1)
end

local function getDefaultDots(page: number, count: number, size: number)
	local defaultDots = {}

	for i = 1, count do
		table.insert(defaultDots, {
			isActive = i == page,
			page = i,
			size = size,
		})
	end

	return defaultDots
end

local function getOverflowDots(page: number, count: number, overflowWindowStart: number, size: number, p: number)
	local overflowDots = {}
	local limit = math.min(page + 2, count)

	for i = overflowWindowStart, limit do
		table.insert(overflowDots, {
			isActive = i == page,
			page = i,
			size = if math.abs(i - page) == 2 then p else size,
		})
	end

	return overflowDots
end

local function getCarouselIndicatorDotsConfig(size: number, p: number, p2: number, p3: number)
	local count = math.max(math.floor(p3), 1)
	local page = math.clamp(math.floor(p2), 1, count)
	local count2 = math.min(count, 5)
	local flag = count > 5
	local overflowWindowStart = if flag then getOverflowWindowStart(page) else 1 -- inferred equivalent call
	local activeVisibleIndex = page - overflowWindowStart + 1

	local dots
	if flag then
		dots = getOverflowDots(page, count, overflowWindowStart, size, p)
	else
		dots = getDefaultDots(page, count2, size)
	end

	return {
		activeVisibleIndex = activeVisibleIndex,
		page = page,
		dots = dots,
		count = count,
	}
end

return getCarouselIndicatorDotsConfig