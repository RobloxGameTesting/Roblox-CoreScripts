local HttpService = game:GetService("HttpService")

local function getAccountUpgradeErrorCode(p)
	local success, result = pcall(function()
		return HttpService:JSONDecode(p.Body)
	end)

	if not success or type(result) ~= "table" then
		return nil
	end

	return result.errors and result.errors[1] and result.errors[1].code
end

return getAccountUpgradeErrorCode