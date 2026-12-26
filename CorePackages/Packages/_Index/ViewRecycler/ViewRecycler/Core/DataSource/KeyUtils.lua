local ItemKeyRegistry = require(script.Parent.ItemKeyRegistry)

local function validateUnique(items, p: string)
	local result = {}
	local text = `{p}: keys must be strings`
	for _, item in items do
		assert(type(item) == "string", text)
		if result[item] ~= nil then
			assert(false, `{p}: duplicate key "{item}"`)
		end
		result[item] = true
	end
	return result
end

local function keysFor(list, callback)
	local result = table.create(#list)
	for k, item in list do
		result[k] = if callback ~= nil then callback(item, k) else ItemKeyRegistry.generatedKey()
	end
	return result, validateUnique(result, "DataSource")
end

return {
	validateUnique = validateUnique,
	keysFor = keysFor,
}