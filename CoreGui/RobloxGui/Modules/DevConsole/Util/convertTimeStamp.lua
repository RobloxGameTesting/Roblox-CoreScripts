local defineFastFlag = game:DefineFastFlag("DevConsoleFixTimestampDST", false)

local function numberWithZero(value: number) -- 3 equivalent calls inferred from this helper
	return (value < 10 and "0" or "") .. value
end

local function convertTimeStamp(time): string
	local v, v2, v3

	if defineFastFlag then
		local result = os.date("*t", time)
		v = result.hour
		v2 = result.min
		v3 = result.sec
	else
		local rounded = math.floor(time - os.time() + tick())
		local seconds = rounded % 86400

		v = math.floor(seconds / 3600)
		seconds -= v * 3600
		v2 = math.floor(seconds / 60)
		seconds -= v2 * 60
		v3 = seconds
	end
	local result = numberWithZero(v) -- inferred equivalent call
	local result2 = numberWithZero(v2) -- inferred equivalent call
	local result3 = numberWithZero(v3) -- inferred equivalent call

	return string.format("%s:%s:%s", result, result2, result3)
end

return convertTimeStamp