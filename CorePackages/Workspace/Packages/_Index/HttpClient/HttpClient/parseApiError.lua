local types = require(script.Parent.types)

local function parseApiError(data)
	if typeof(data) ~= "table" then
		return nil
	end
	local code = data.code
	local message = data.message
	if typeof(code) ~= "number" or typeof(message) ~= "string" then
		return nil
	end
	return {
		code = code,
		message = message,
		details = data.details,
	}
end

return parseApiError