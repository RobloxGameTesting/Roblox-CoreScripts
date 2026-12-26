local count = 0

local function generatedKey(): string -- 1 equivalent call inferred from this helper
	count += 1
	return `view-recycler:{count}`
end

local function createItemKeyRegistry(callback, p: string)
	local v = {}
	local text = `{p}: keys must be strings`
	local text2 = `{p}: setItem must preserve the existing key`

	local function resolve(p, p2: number) -- 4 equivalent calls inferred from this helper
		local v = if callback ~= nil then callback(p, p2) else generatedKey() -- inferred equivalent call
		assert(type(v) == "string", text)
		return v
	end

	local function claim(p2, p3: number)
		local resolved = resolve(p2, p3) -- inferred equivalent call
		if v[resolved] ~= nil then
			assert(false, `{p}: duplicate key "{resolved}"`)
		end
		v[resolved] = true
		return resolved
	end

	local function replace(key: string, text, p2: number)
		local resolved = resolve(text, p2) -- inferred equivalent call
		if v[key] == nil then
			assert(false, `{p}: cannot replace missing key "{key}"`)
		end
		if resolved ~= key and v[resolved] ~= nil then
			assert(false, `{p}: duplicate key "{resolved}"`)
		end
		if resolved ~= key then
			v[key] = nil
			v[resolved] = true
		end
		return resolved
	end

	local function rebuild(list)
		local result = table.create(#list)
		local set = {}
		for k, item in list do
			local resolved = resolve(item, k) -- inferred equivalent call
			if set[resolved] ~= nil then
				assert(false, `{p}: duplicate key "{resolved}"`)
			end
			result[k] = resolved
			set[resolved] = true
		end
		v = set
		return result
	end

	return {
		claim = claim,
		assertPreserved = function(p, p2, label)
			if callback ~= nil then
				assert(resolve(p2, label) == p, text2) -- inferred equivalent call
			end
		end,
		release = function(key)
			if v[key] == nil then
				assert(false, `{p}: cannot release missing key "{key}"`)
			end
			v[key] = nil
		end,
		adopt = function(key)
			v[key] = true
		end,
		replace = replace,
		rebuild = rebuild,
		clear = function()
			v = {}
		end,
		snapshot = function()
			return table.clone(v)
		end,
		restore = function(p)
			v = table.clone(p)
		end,
	}
end

return {
	create = createItemKeyRegistry,
	generatedKey = generatedKey,
}