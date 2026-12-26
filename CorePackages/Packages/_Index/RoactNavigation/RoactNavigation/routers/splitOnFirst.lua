-- 1 of 1 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there

local function TypeError(message) -- 1 equivalent call inferred from this helper
	return message
end

local function splitOnFirst(string, separator)
	if type(string) ~= "string" or type(separator) ~= "string" then
		error(TypeError("Expected the arguments to be of type `string`")) -- inferred equivalent call
	end

	if separator == "" then
		return { string }
	end

	local separatorIndex = string:find(separator, 1, true)

	if separatorIndex == nil then
		return { string }
	end

	return {
		string:sub(1, separatorIndex - 1),
		string:sub(separatorIndex + separator:len()),
	}
end

return splitOnFirst