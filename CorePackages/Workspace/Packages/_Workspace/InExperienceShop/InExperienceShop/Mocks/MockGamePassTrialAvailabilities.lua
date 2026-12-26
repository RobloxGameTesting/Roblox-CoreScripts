local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Types = require(InExperienceShop.Types)

local keys = {}
local keys2 = {}
local v = {}

local function fetchGamePassTrialAvailabilities(_: number)
	local v2 = { available = {}, active = {}, redeemed = {} }
	for _, key in keys do
		v2.available[key] = true
	end
	for _, key in keys2 do
		v2.active[key] = true
	end
	for _, v3 in v do
		v2.redeemed[v3.gamePassId] = {
			gamePassId = v3.gamePassId,
			endTime = v3.endTime,
		}
	end
	return Promise.resolve(v2)
end

return { fetchGamePassTrialAvailabilities = fetchGamePassTrialAvailabilities }