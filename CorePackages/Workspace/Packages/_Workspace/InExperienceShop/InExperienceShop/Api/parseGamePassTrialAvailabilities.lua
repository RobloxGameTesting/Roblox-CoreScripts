local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)

local function parseRedeemedEndTime(endTime) -- 1 equivalent call inferred from this helper
	if typeof(endTime) ~= "string" then
		return nil
	end
	return DateTime.fromIsoDate(endTime)
end

local function clearPass(gamePassTrialAvailabilities, gamePassId: string) -- 1 equivalent call inferred from this helper
	gamePassTrialAvailabilities.available[gamePassId] = nil
	gamePassTrialAvailabilities.active[gamePassId] = nil
	gamePassTrialAvailabilities.redeemed[gamePassId] = nil
end

local function parseGamePassTrialAvailabilities(items)
	local gamePassTrialAvailabilities = { available = {}, active = {}, redeemed = {} }
	for _, item in items do
		if typeof(item) ~= "table" or item.gamePassId == nil then
			continue
		end
		local gamePassId = tostring(item.gamePassId)
		local status = item.status
		if status == "Available" or status == "Active" or status == "Redeemed" then
			clearPass(gamePassTrialAvailabilities, gamePassId) -- inferred equivalent call

			if status == "Available" then
				gamePassTrialAvailabilities.available[gamePassId] = true
			elseif status == "Active" then
				gamePassTrialAvailabilities.active[gamePassId] = true
			else
				gamePassTrialAvailabilities.redeemed[gamePassId] = {
					gamePassId = gamePassId,
					endTime = parseRedeemedEndTime(item.endTime), -- inferred equivalent call
				}
			end
		end
	end
	return gamePassTrialAvailabilities
end

return parseGamePassTrialAvailabilities