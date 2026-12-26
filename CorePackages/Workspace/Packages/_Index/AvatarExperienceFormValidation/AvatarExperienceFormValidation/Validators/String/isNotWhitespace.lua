local FormValidationErrorEnum = require(script.Parent.Parent.Parent.FormValidationErrorEnum)

local function isNotWhitespace(text: string)
	if string.match(text, "%S") ~= nil then
		return true
	end
	return false, FormValidationErrorEnum.FailedIsNotWhitespace
end

return isNotWhitespace