local Package = script.Parent.Parent
local Cryo = require(Package.Parent.Cryo)

local getFFlagUGCValidationEyebrowEyelashSupport = require(Package.flags.getFFlagUGCValidationEyebrowEyelashSupport)

local defineFastFlag = game:DefineFastFlag("UGCValidationValueToStringVector3Precision", false)

local function round(number, value: number?) -- 3 equivalent calls inferred from this helper
	local v = 10 ^ (value or 0)
	return math.floor(number * v + 0.5) / v
end

local function valueToString(value)
	local typeName = typeof(value)
	if value == Cryo.None then
		return "not defined"
	elseif typeName == "Vector3" then
		local formatString = defineFastFlag and "%g, %g, %g" or "%d, %d, %d"
		return string.format(formatString, round(value.X, 2), round(value.Y, 2), round(value.Z, 2)) -- inferred equivalent call
	elseif typeName == "Color3" then
		return string.format(
			"%d, %d, %d",
			math.floor(value.r * 255),
			math.floor(value.g * 255),
			math.floor(value.b * 255)
		)
	end
	if getFFlagUGCValidationEyebrowEyelashSupport() and typeName == "table" and value[1] ~= nil then
		local text = tostring(value[1])
		for i = 2, #value do
			text ..= ", " .. valueToString(value[i])
		end
		return text
	end
	return tostring(value)
end

return valueToString