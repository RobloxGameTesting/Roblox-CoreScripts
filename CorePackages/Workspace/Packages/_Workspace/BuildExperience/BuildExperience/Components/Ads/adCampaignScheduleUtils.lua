local function toStartMs(startTime: string?) -- 1 equivalent call inferred from this helper
	if type(startTime) ~= "string" then
		return 0
	end
	local success, result = pcall(DateTime.fromIsoDate, startTime)
	if not success or result == nil then
		return 0
	end
	return result.UnixTimestampMillis
end

local function campaignEndMs(p: number, p2: number): number
	return p + math.max(0, p2 - 1) * 86_400_000
end

local function campaignEndExclusiveMs(startMs: number, durationInDays: number): number -- 1 equivalent call inferred from this helper
	return startMs + math.max(0, durationInDays) * 86_400_000
end

local function hasActiveCampaign(items, p: number?, p2: number): boolean
	if items == nil or p == nil or p == 0 then
		return false
	end
	local targetUniverseId = tostring(p)
	for _, item in items do
		if item.targetUniverseId ~= targetUniverseId then
			continue
		end
		if item.status ~= "CANCELLED" and item.deliveryStatus ~= "REJECTED" then
			if item.deliveryStatus == "IN_REVIEW" then
				return true
			elseif item.status ~= "PAUSED" then
				local startMs = toStartMs(item.schedule.startTime) -- inferred equivalent call
				local flag = startMs > 0 and item.schedule.durationInDays > 0
				if item.deliveryStatus == "SERVING" and not flag then
					return true
				elseif campaignEndExclusiveMs(startMs, item.schedule.durationInDays) > p2 then -- inferred equivalent call
					return true
				end
			end
		end
	end
	return false
end

return {
	MS_PER_DAY = 86_400_000,
	toStartMs = toStartMs,
	campaignEndMs = campaignEndMs,
	campaignEndExclusiveMs = campaignEndExclusiveMs,
	hasActiveCampaign = hasActiveCampaign,
}