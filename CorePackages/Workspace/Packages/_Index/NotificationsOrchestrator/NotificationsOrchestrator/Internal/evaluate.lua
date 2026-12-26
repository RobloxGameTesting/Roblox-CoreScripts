local NotificationsOrchestrator = script:FindFirstAncestor("NotificationsOrchestrator")
local Types = require(NotificationsOrchestrator.Types)

local function countWithin(shownAt, p: number, seconds: number) -- 1 equivalent call inferred from this helper
	local difference = p - seconds
	local count = 0
	for _, item in shownAt do
		if item >= difference then
			count += 1
		end
	end
	return count
end

local function evaluate(p, p2, callback, p3: number): boolean
	if p == nil then
		return true
	end

	local hasCooldownSeconds = p.cooldownSeconds ~= nil
	local hasMaxImpressions = p.maxImpressions ~= nil
	if not hasCooldownSeconds and not hasMaxImpressions then
		return true
	end

	local result = callback()
	local cooldownSeconds = p.cooldownSeconds
	if cooldownSeconds ~= nil and result.lastShownAt > 0 and cooldownSeconds > p3 - result.lastShownAt then
		return false
	end
	if p.maxImpressions == nil then
		return true
	end

	local v
	if typeof(p2) == "table" and p2.kind == "rolling" then
		v = countWithin(result.shownAt, p3, p2.seconds) -- inferred equivalent call
	else
		v = result.count
	end
	return v < p.maxImpressions
end

return evaluate