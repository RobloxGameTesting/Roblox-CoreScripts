local FormValidationErrorEnum = require(script.Parent.FormValidationErrorEnum)

local function buildFormValidator(items)
	return function(p)
		for _, item in items do
			local success, result = item(p)
			if not success then
				return false, result
			end
		end
		return true, nil
	end
end

return buildFormValidator