local colorScopeKeepPrefix = require(script.Parent.colorScopeKeepPrefix)

local function kebabToPascal(text: string)
	local text2 = text:gsub("^%-?(.)", function(text)
		return text:upper()
	end)
	text2 = text2:gsub("%-(.)", function(text)
		return text:upper()
	end)
	return text2
end

local function tokenAttributePascalName(key: string, text: string)
	local text2 = kebabToPascal(text)
	if colorScopeKeepPrefix[key] and string.sub(text2, 1, #key) == key then
		return string.sub(text2, #key + 1)
	end
	return text2
end

return tokenAttributePascalName