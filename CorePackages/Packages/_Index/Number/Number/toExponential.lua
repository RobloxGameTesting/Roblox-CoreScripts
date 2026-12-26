-- 1 of 1 functions is the same as in Number 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there

return function(value, fractionDigits: number?): string
	local num = value
	if typeof(value) == "string" then
		num = tonumber(value) or (0 / 0)
	end

	if typeof(num) ~= "number" then
		return "nan"
	end

	if fractionDigits ~= nil then
		if typeof(fractionDigits) ~= "number" then
			error("TypeError: fractionDigits must be a number between 0 and 100")
		end
		if fractionDigits < 0 or fractionDigits > 100 then
			error("RangeError: fractionDigits must be between 0 and 100")
		end
	end

	local formatString = fractionDigits == nil and "%e" or "%." .. tostring(fractionDigits) .. "e"

	local retval = string.format(formatString, num):gsub("%+0", "+"):gsub("%-0", "-"):gsub("0*e", "e")

	return retval
end