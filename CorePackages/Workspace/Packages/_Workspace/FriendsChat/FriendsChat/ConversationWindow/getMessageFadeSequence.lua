return function(p: number, p2: number, value: number): NumberSequence
	if p2 <= 0 then
		return NumberSequence.new(0)
	end
	local value2 = math.clamp(value, 0, 1)
	local time = math.clamp(p / p2, 0, 1)
	if value2 == 0 or time == 0 then
		return NumberSequence.new(0)
	elseif time == 1 then
		return NumberSequence.new(value2)
	elseif time <= 0.001 then
		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, value2),
			NumberSequenceKeypoint.new(time, 0),
			NumberSequenceKeypoint.new(1, 0),
		})
	end
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, value2),
		NumberSequenceKeypoint.new(time - 0.001, value2),
		NumberSequenceKeypoint.new(time, 0),
		NumberSequenceKeypoint.new(1, 0),
	})
end