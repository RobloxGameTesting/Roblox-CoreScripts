local AveragePropagation = {}

function AveragePropagation.new(options)
	local options2 = options or {}
	local sampleInterval = options2.sampleInterval or 8
	local driftThreshold = options2.driftThreshold or 8

	local count = 0
	local lastValue = options2.initialAverage or 0

	local function recordMeasurementAndShouldUpdateEstimates(p: number): boolean
		count += 1
		if count < sampleInterval then
			return false
		end
		if math.abs(p - lastValue) < driftThreshold then
			return false
		end
		lastValue = p
		count = 0
		return true
	end

	return { recordMeasurementAndShouldUpdateEstimates = recordMeasurementAndShouldUpdateEstimates }
end

return AveragePropagation