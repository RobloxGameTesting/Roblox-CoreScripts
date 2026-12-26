local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)

local function parseCommentsError(text: string?)
	if type(text) ~= "string" or text == "" then
		return nil
	end

	local start = string.find(text, "{", 1, true)
	local text2 = if start ~= nil then string.sub(text, start) else text
	local success, result = pcall(HttpService.JSONDecode, HttpService, text2)
	if not success or type(result) ~= "table" then
		return nil
	end

	if type(result.errorCode) ~= "string" or type(result.message) ~= "string" then
		return nil
	end

	return {
		errorCode = result.errorCode,
		message = result.message,
	}
end

return parseCommentsError