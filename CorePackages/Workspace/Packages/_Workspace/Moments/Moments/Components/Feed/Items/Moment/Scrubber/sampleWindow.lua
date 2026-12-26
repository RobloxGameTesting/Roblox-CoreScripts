local SampleWindow = {}

local function isNaN(p: number): boolean -- 4 equivalent calls inferred from this helper
	return p ~= p
end

function SampleWindow.estimateVelocity(list)
	local len = #list
	if len < 2 then
		return 0
	end
	local item = list[1]
	local item2 = list[len]
	local timeDifference = item2.time - item.time
	if timeDifference <= 0 or isNaN(timeDifference) then -- inferred equivalent call
		return 0
	end
	local ratio = (item2.position - item.position) / timeDifference
	if isNaN(ratio) then -- inferred equivalent call
		return 0
	end
	return ratio
end

function SampleWindow.planTargets(p: number, p2: number, p3, data)
	local granularity = data.granularity
	if isNaN(p) or granularity <= 0 or #data.bands == 0 or data.maxSamples <= 0 then -- inferred equivalent call
		return {}
	end

	local v = if isNaN(p2) then 0 else p2 -- inferred equivalent call
	local max = data.maxLeadFraction * (p3.max - p3.min)
	local clamped = math.clamp(v * data.predictionLead, -max, max)
	local rounded = math.round((p + clamped) / granularity)

	local function strideForDistance(x: number) -- 1 equivalent call inferred from this helper
		for _, band in data.bands do
			if x <= band.radius + 1e-9 then
				return band.stride
			end
		end
		return nil
	end

	local radius = data.bands[#data.bands].radius
	local count = math.floor(radius / granularity + 1e-9)

	local list = {}
	local set = {}
	local function consider(value: number) -- 1 equivalent call inferred from this helper
		if #list >= data.maxSamples then
			return
		end
		local stride = strideForDistance(math.abs(value) * granularity) -- inferred equivalent call
		if stride == nil or value % stride ~= 0 then
			return
		end
		local product = (rounded + value) * granularity
		if product < p3.min or product > p3.max or set[product] then
			return
		end
		set[product] = true
		table.insert(list, product)
	end
	consider(0) -- inferred equivalent call

	for i = 1, count do
		if #list >= data.maxSamples then
			break
		end
		consider(i)
		consider(-i)
	end

	table.sort(list)
	return list
end

function SampleWindow.diff(items, items2)
	local set = {}
	local fetch = {}
	for _, item in items do
		set[item] = true
		if not items2[item] then
			table.insert(fetch, item)
		end
	end

	local evict = {}
	for k in items2 do
		if not set[k] then
			table.insert(evict, k)
		end
	end
	table.sort(evict)

	return { fetch = fetch, evict = evict }
end

function SampleWindow.selectFrameTime(p: number, items)
	local frameTime
	local minValue = math.huge
	for _, item in items do
		local difference = math.abs(item - p)
		if difference < minValue then
			minValue = difference
			frameTime = item
		end
	end
	return frameTime
end

SampleWindow.defaultConfig = {
	granularity = 0.2,
	bands = {
		{ radius = 1, stride = 1 },
		{ radius = 3, stride = 3 },
		{ radius = 8, stride = 8 },
	},
	predictionLead = 0.4,
	maxLeadFraction = 0.2,
	maxSamples = 40,
}

return SampleWindow