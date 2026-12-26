local ShallowTable = {}

function ShallowTable.cloneFrozen(p)
	return table.freeze(table.clone(p))
end

function ShallowTable.containsEqual(actual, expected, items): boolean
	for _, item in items do
		if actual[item] ~= expected[item] then
			return false
		end
	end
	return true
end

function ShallowTable.optionalContainsEqual(actual, expected, items)
	return actual == expected
		or actual ~= nil and expected ~= nil and ShallowTable.containsEqual(actual, expected, items)
end

function ShallowTable.equal(a, b): boolean
	if a == b then
		return true
	end

	for k, value in a do
		if b[k] ~= value then
			return false
		end
	end
	for k, v in b do
		if a[k] ~= v then
			return false
		end
	end
	return true
end

return table.freeze(ShallowTable)