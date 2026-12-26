local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)
local decodeFundingError = require(script.Parent.decodeFundingError)

local function getFundingError(p)
	if p.status ~= "failed" or p.response == nil then
		return nil, nil
	end
	local responseBody = p.response.responseBody
	if responseBody == nil or responseBody == "" then
		return nil, nil
	end
	local v = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else responseBody
	local success, result = pcall(HttpService.JSONDecode, HttpService, v)
	if not success or typeof(result) ~= "table" then
		return nil, nil
	end
	return decodeFundingError(result.error)
end

return getFundingError