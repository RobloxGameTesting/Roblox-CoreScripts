local HttpService = game:GetService("HttpService")

local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local FunnelEventNames = require(MomentsCommon.Analytics.FunnelEventNames)

local guids = {}

local function startSession(key): string
	local guid = HttpService:GenerateGUID()
	guids[key] = guid
	return guid
end

local function getSessionId(key)
	return guids[key]
end

local function endSession(key): boolean
	if guids[key] then
		guids[key] = nil
		return true
	end
	return false
end

return {
	startSession = startSession,
	getSessionId = getSessionId,
	endSession = endSession,
}