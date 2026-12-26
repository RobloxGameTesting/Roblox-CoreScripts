local function getStringParam(dict, key: string, p: string?)
	local entry = dict[key]
	return if typeof(entry) == "string" then entry else p
end

local function getBooleanParam(value, key: string, flag: boolean)
	local entry = value[key]
	return if typeof(entry) == "boolean" then entry else flag
end

local function getCallbackParam(dict, key: string, callback)
	local fn = dict[key]
	if typeof(fn) ~= "function" then
		return callback
	end

	return function()
		fn()
	end
end

return {
	getStringParam = getStringParam,
	getBooleanParam = getBooleanParam,
	getCallbackParam = getCallbackParam,
}