-- 1 of 1 functions is the same as in Dash 3.3.1 (Roblox/dash, MIT) and takes its names from there

local Dash = script.Parent

local function formatValue(value, displayString: string?)
	local _displayString = displayString or ""

	local displayTypeStart, displayTypeEnd = _displayString:find("[A-Za-z#?]+")
	if displayTypeStart then
		local displayType = _displayString:sub(displayTypeStart, displayTypeEnd)

		local formatAsString = "%" .. _displayString:sub(1, displayTypeStart - 1)
			.. _displayString:sub(displayTypeEnd + 1) .. "s"

		local pretty = require(Dash.pretty)
		if displayType == "#?" then
			return formatAsString:format(pretty(value, { multiline = true }))
		elseif displayType == "?" then
			return formatAsString:format(pretty(value))
		end
		return ("%" .. _displayString):format(value)
	end
	local displayType = "s"
	if type(value) == "number" then
		local _, fraction = math.modf(value)
		displayType = fraction == 0 and "d" or "f"
	end
	return ("%" .. _displayString .. displayType):format(tostring(value))
end

return formatValue