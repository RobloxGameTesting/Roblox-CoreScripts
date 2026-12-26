local types = require(script.Parent.types)

local valuesByKey = {}

local function add(key: number, callback)
	local list = valuesByKey[key]
	if list == nil then
		list = {}
		valuesByKey[key] = list
	end
	table.insert(list, callback)
end

local function remove(key: number, callback)
	local list = valuesByKey[key]
	if list == nil then
		return
	end
	for index, item in list do
		if item == callback then
			table.remove(list, index)
			break
		end
	end
	if #list == 0 then
		valuesByKey[key] = nil
	end
end

local function clear()
	valuesByKey = {}
end

local function snapshot()
	if next(valuesByKey) == nil then
		return nil
	end
	local result = {}
	for k, value in valuesByKey do
		local list = {}
		for i = #value, 1, -1 do
			table.insert(list, value[i])
		end
		result[k] = list
	end
	return result
end

return {
	add = add,
	remove = remove,
	clear = clear,
	snapshot = snapshot,
}