local TweenService = game:GetService("TweenService")

local function linearInterpolate(a: number, b: number, t: number): number -- 1 equivalent call inferred from this helper
	return a + (b - a) * t
end

local function getEasingNumberSequence(p: number, p2: number, limit: number, p3, p4)
	local numberSequenceKeypoints = {}
	for i = 0, limit do
		local time = i / limit
		local value = TweenService:GetValue(time, p3, p4)
		local value2 = linearInterpolate(p, p2, value) -- inferred equivalent call

		local numberSequenceKeypoint = NumberSequenceKeypoint.new(time, value2)
		table.insert(numberSequenceKeypoints, numberSequenceKeypoint)
	end

	return numberSequenceKeypoints
end

return getEasingNumberSequence