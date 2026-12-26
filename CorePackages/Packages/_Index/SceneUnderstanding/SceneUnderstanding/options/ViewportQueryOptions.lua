local v = {
	maxDistance = 5000,
	maxScreenDivisions = 16,
	limit = math.huge,
}

local ViewportQueryOptions = {}

function ViewportQueryOptions.new(items)
	local clone = table.clone(v)
	if items then
		for k, item in items do
			clone[k] = item
		end
	end
	return clone
end

return ViewportQueryOptions