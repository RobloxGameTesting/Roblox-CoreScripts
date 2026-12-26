local function create() -- 1 equivalent call inferred from this helper
	return { dictatedText = nil, dictatedCharCount = 0, dictationCount = 0, dictatedMs = 0 }
end

local object = setmetatable({}, { __mode = "k" })

local function get(key)
	local v = object[key]
	if v == nil then
		v = create() -- inferred equivalent call
		object[key] = v
	end
	return v
end

return {
	create = create,
	get = get,
}