local DataHydration = script:FindFirstAncestor("DataHydration")

local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)

local function toNumber(seconds, p: number) -- 3 equivalent calls inferred from this helper
	return if type(seconds) == "number" then seconds else p
end

local function decodeMomentsUsage(p)
	local v = if type(p) == "table" then p else {}
	local limitSeconds = toNumber(v.limitSeconds, -1) -- inferred equivalent call
	local usedSeconds = toNumber(v.usedSeconds, 0) -- inferred equivalent call
	local remainingSeconds
	if limitSeconds < 0 then
		remainingSeconds = -1
	else
		remainingSeconds = toNumber(v.remainingSeconds, math.max(0, limitSeconds - usedSeconds)) -- inferred equivalent call
	end
	return {
		limitSeconds = limitSeconds,
		usedSeconds = usedSeconds,
		remainingSeconds = remainingSeconds,
		resetsAt = if type(v.resetsAt) == "string" then v.resetsAt else nil,
	}
end

return decodeMomentsUsage