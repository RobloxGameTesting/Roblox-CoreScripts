local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")

local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)

local function parseMomentsLimitError(p)
	local errorMessage = if type(p) == "table" then p.errorMessage else nil
	if type(errorMessage) ~= "string" then
		return nil
	end

	local start = string.find(errorMessage, "{", 1, true)
	if start == nil then
		return nil
	end
	local success, result = pcall(HttpService.JSONDecode, HttpService, string.sub(errorMessage, start))
	if not success or type(result) ~= "table" then
		return nil
	end

	local limitSeconds = result.limitSeconds

	if result.errorCode ~= "MomentsDailyLimitReached" or type(limitSeconds) ~= "number" then
		return nil
	end

	return {
		limitSeconds = limitSeconds,
		resetsAt = if type(result.resetsAt) == "string" then result.resetsAt else nil,
	}
end

return parseMomentsLimitError