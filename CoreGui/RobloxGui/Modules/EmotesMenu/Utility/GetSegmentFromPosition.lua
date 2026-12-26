local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)

local function GetSegmentIndexFromPosition(vector)
	local v = math.deg(math.atan2(vector.X, vector.Y))
	if v < 0 then
		v += 360
	end

	local v2 = 360 / Constants.EmotesPerPage
	v += math.ceil(v2 / 2)
	v = math.fmod(v, 360)

	local segmentIndex = math.ceil(v / v2)

	local v3 = Constants.SegmentsStartRotation + 90
	segmentIndex += v3 / v2
	segmentIndex = math.ceil(segmentIndex)

	if segmentIndex > Constants.EmotesPerPage then
		segmentIndex -= Constants.EmotesPerPage
	elseif segmentIndex < 1 then
		segmentIndex += Constants.EmotesPerPage
	end

	return segmentIndex
end

return GetSegmentIndexFromPosition