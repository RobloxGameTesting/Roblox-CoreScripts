local FormValidationErrorEnum = require(script.Parent.Parent.FormValidationErrorEnum)

local function isNotNull(p)
	if p ~= nil then
		return true
	end
	return false, FormValidationErrorEnum.FailedIsNotNull
end

return isNotNull