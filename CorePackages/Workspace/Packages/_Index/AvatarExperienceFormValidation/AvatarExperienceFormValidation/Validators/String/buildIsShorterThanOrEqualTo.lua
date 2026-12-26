local FormValidationErrorEnum = require(script.Parent.Parent.Parent.FormValidationErrorEnum)

local function buildIsShorterThanOrEqualTo(x: number)
	return function(value: string)
		local result = utf8.len(value)
		if result ~= nil and result <= x then
			return true
		end
		return false, FormValidationErrorEnum.FailedIsShorterThanOrEqualTo
	end
end

return buildIsShorterThanOrEqualTo