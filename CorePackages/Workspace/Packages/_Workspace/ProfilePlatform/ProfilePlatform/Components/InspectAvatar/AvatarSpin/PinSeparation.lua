local PinSeparation = {}

function PinSeparation.resolve(p, options)
	local clone = table.clone(p)
	table.sort(clone, function(a, b): boolean
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.id < b.id
	end)

	local previouslyHidden = options.previouslyHidden or {}
	local hysteresis = options.hysteresis or 0
	local list = {}
	local idSet = {}
	for _, v in clone do
		local maxDistance = options.minDistance + (if previouslyHidden[v.id] then hysteresis else 0)
		local found = false
		for _, item in list do
			if (v.position - item.position).Magnitude < maxDistance then
				found = true
				break
			end
		end
		if found then
			idSet[v.id] = true
		else
			table.insert(list, v)
		end
	end
	return idSet
end

function PinSeparation.pinStatesEqual(a, b): boolean
	for k, value in a do
		local entry = b[k]
		if
			not entry
			or entry.position ~= value.position
			or entry.opacity ~= value.opacity
			or entry.isFocused ~= value.isFocused
		then
			return false
		end
	end
	for k in b do
		if not a[k] then
			return false
		end
	end
	return true
end

return PinSeparation