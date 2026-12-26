local SortedPrefixIndex = {}
SortedPrefixIndex.__index = SortedPrefixIndex

function SortedPrefixIndex.new()
	return setmetatable({
		keys = {},
		isSorted = false,
	}, SortedPrefixIndex)
end

function SortedPrefixIndex:insert(key: string)
	table.insert(self.keys, key)
	self.isSorted = false
end

function SortedPrefixIndex:setKeys(keys)
	self.keys = keys
	self.isSorted = false
end

function SortedPrefixIndex:finalize()
	if self.isSorted then
		return
	end

	table.sort(self.keys)
	local index = 0
	local lastKey
	for _, key in self.keys do
		if key ~= lastKey then
			index += 1
			self.keys[index] = key
			lastKey = key
		end
	end
	for i = index + 1, #self.keys do
		self.keys[i] = nil
	end
	self.isSorted = true
end

local function findFirstAtOrAfter(keys, p: string)
	local firstAtOrAfter = 1
	local v = #keys + 1
	while firstAtOrAfter < v do
		local midpoint = math.floor((firstAtOrAfter + v) / 2)
		if keys[midpoint] < p then
			firstAtOrAfter = midpoint + 1
		else
			v = midpoint
		end
	end
	return firstAtOrAfter
end

function SortedPrefixIndex:autocomplete(p: string)
	self:finalize()
	local keys = {}
	local firstAtOrAfter = findFirstAtOrAfter(self.keys, p)
	for i = firstAtOrAfter, #self.keys do
		local key = self.keys[i]
		if string.sub(key, 1, #p) ~= p then
			break
		end
		table.insert(keys, key)
	end
	return keys
end

return SortedPrefixIndex