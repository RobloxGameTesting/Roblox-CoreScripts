local HttpService = game:GetService("HttpService")

local function parseGamePassTrialRedeemErrorCode(p)
	if typeof(p) ~= "table" then
		return nil
	end
	local errorMessage = p.errorMessage
	if type(errorMessage) ~= "string" then
		return nil
	end

	local start = string.find(errorMessage, "{", 1, true)
	if start == nil then
		return nil
	end
	local success, result = pcall(HttpService.JSONDecode, HttpService, string.sub(errorMessage, start))
	if not success or type(result) ~= "table" or type(result.errorCode) ~= "string" then
		return nil
	end

	return result.errorCode
end

return parseGamePassTrialRedeemErrorCode