local FollowingStoreTypes = require(script.Parent.FollowingStoreTypes)
local FollowingUpdateErrorTypeEnum = require(script.Parent.FollowingUpdateErrorTypeEnum)

local byResponseCode = {
	[2] = FollowingUpdateErrorTypeEnum.Blocked,
	[3] = FollowingUpdateErrorTypeEnum.Blocked,
	[8] = FollowingUpdateErrorTypeEnum.SelfFollow,
	[9] = FollowingUpdateErrorTypeEnum.FloodLimit,
	[14] = FollowingUpdateErrorTypeEnum.Captcha,
	[429] = FollowingUpdateErrorTypeEnum.FloodLimit,
	[503] = FollowingUpdateErrorTypeEnum.Unavailable,
}

local function classifyFollowingError(p)
	local responseCode = if type(p) == "table" then p.responseCode else nil
	local v = if type(responseCode) == "number" then byResponseCode[responseCode] else nil

	local errorType = if v ~= nil then v else FollowingUpdateErrorTypeEnum.NetworkError

	return {
		type = "error",
		errorType = errorType,
		responseCode = responseCode,
	}
end

return classifyFollowingError