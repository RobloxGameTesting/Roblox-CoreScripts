local KllSketch = {}
KllSketch.__index = KllSketch

function KllSketch.new(count: number)
	local self = {
		levels = { table.create(count) },
		weightedSketch = {
			weightTuples = {},
			totalWeight = 0,
			cached = false,
		},

		maxSize = if count % 2 == 0 then count else count - 1,
	}

	return setmetatable(self, KllSketch)
end

function KllSketch:insert(p: number)
	self.weightedSketch.cached = false

	local levels = self.levels
	table.insert(levels[1], p)

	for k, level in levels do
		if #level >= self.maxSize then
			compressWeightedKll(levels, k)
		end
	end
end

function compressWeightedKll(levels, key: number)
	local level = levels[key]
	table.sort(level)

	local level2 = table.create(#level // 2)

	for i = 1, #level, 2 do
		local index = math.random(2) - 1 + i
		local item = level[index]
		table.insert(level2, item)
	end

	if key == #levels then
		table.insert(levels, level2)
	else
		table.move(level2, 1, #level2, #levels[key + 1] + 1, levels[key + 1])
	end

	table.clear(levels[key])
end

function KllSketch:generateWeightedSketch()
	local weightTuples = {}
	local weight = 1
	local totalWeight = 0

	for _, level in self.levels do
		for _, value in level do
			table.insert(weightTuples, {
				value = value,
				weight = weight,
			})
			totalWeight += weight
		end
		weight *= 2
	end

	table.sort(weightTuples, function(a, b)
		return a.value < b.value
	end)

	self.weightedSketch = {
		weightTuples = weightTuples,
		totalWeight = totalWeight,
		cached = true,
	}
end

function KllSketch:getPercentile(p: number)
	if not self.weightedSketch.cached then
		self:generateWeightedSketch()
	end

	if #self.weightedSketch.weightTuples > 0 then
		local rounded = math.floor(p / 100 * self.weightedSketch.totalWeight)
		local sum = 0
		for _, weightTuple in self.weightedSketch.weightTuples do
			sum += weightTuple.weight
			if sum >= rounded then
				return weightTuple.value
			end
		end
	end

	return 0
end

return KllSketch