local v = {
	maxDistance = 100,
	limit = math.huge,
}

local RangeQueryOptions = {}

function RangeQueryOptions.new(items)
	local clone = table.clone(v)
	if items then
		for k, item in items do
			clone[k] = item
		end
	end
	return clone
end

return RangeQueryOptions