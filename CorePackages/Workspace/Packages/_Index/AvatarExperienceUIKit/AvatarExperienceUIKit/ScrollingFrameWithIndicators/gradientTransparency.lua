local function fitKeypoints(numberSequenceKeypoints)
	local numberSequenceKeypoints2 = {}
	for _, numberSequenceKeypoint in numberSequenceKeypoints do
		local time = math.clamp(numberSequenceKeypoint.Time, 0, 1)
		local value = numberSequenceKeypoint.Value
		local numberSequenceKeypoint2 = numberSequenceKeypoints2[#numberSequenceKeypoints2]
		if numberSequenceKeypoint2 == nil then
			table.insert(numberSequenceKeypoints2, NumberSequenceKeypoint.new(0, value))
		elseif time > numberSequenceKeypoint2.Time then
			table.insert(numberSequenceKeypoints2, NumberSequenceKeypoint.new(time, value))
		end
	end

	local numberSequenceKeypoint = numberSequenceKeypoints2[#numberSequenceKeypoints2]
	if numberSequenceKeypoint == nil then
		return {
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 1),
		}
	end

	if numberSequenceKeypoint.Time < 1 then
		table.insert(numberSequenceKeypoints2, NumberSequenceKeypoint.new(1, numberSequenceKeypoint.Value))
	end

	return numberSequenceKeypoints2
end

local function fittedGradientTransparency(list, value: number, p: number): NumberSequence?
	local remaining = 1 - p
	local clamped = math.clamp(remaining * list[1], 0, 1)
	local clamped2 = math.clamp(remaining * list[2], 0, 1)
	local item = list[3]
	if item < 1 then
		return nil
	end

	local time = if item < value then 1 else value / item

	local v = if clamped > 0 then time * (clamped + 1) else 0
	local v2 = if clamped2 > 0 then time * (clamped2 + 1) else 0
	local sum = v + v2
	if sum > 1 then
		time /= sum
	end

	local numberSequenceKeypoints = {}
	if clamped > 0 then
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(0, 1 - clamped))
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1 - clamped))
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(time + time * clamped, 1)
		)
	else
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(0, 1))
	end
	if clamped2 > 0 then
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(1 - time * clamped2 - time, 1)
		)

		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1 - time, 1 - clamped2))
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1 - clamped2))
	else
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1))
	end

	return NumberSequence.new(fitKeypoints(numberSequenceKeypoints))
end

return { fittedGradientTransparency = fittedGradientTransparency }