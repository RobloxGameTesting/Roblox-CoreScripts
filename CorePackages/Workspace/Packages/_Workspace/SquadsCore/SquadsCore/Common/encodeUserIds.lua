local HttpService = game:GetService("HttpService")

local function encodeUserIds(value)
	if value == nil then
		return "[]"
	end

	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)

	if success then
		return result
	end

	return "[]"
end

return encodeUserIds