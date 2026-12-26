local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local FFlagSduiSupportRatingNoPercent = require(parent.SharedFlags).FFlagSduiSupportRatingNoPercent

local VotesStoreTypes = require(script.Parent.VotesStoreTypes)

local function calculateRating(p: number, p2: number): number
	local sum = p + p2
	if sum == 0 then
		return 0
	end

	return math.floor(p / sum * 100)
end

local function getRatingDisplayText(data, flag: boolean?): string
	if not data then
		return "--"
	end

	local upVotes = data.upVotes or 0
	local downVotes = data.downVotes or 0
	if upVotes + downVotes <= 0 or not data.rating then
		return "--"
	end

	if FFlagSduiSupportRatingNoPercent and flag then
		return tostring(data.rating)
	end

	return tostring(data.rating) .. "%"
end

return {
	calculateRating = calculateRating,
	getRatingDisplayText = getRatingDisplayText,
}