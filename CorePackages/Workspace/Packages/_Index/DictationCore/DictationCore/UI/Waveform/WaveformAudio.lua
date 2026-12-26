local useAudioAnalyzer = require(script.Parent.useAudioAnalyzer)

local random = Random.new()

local function amplitudeToDecibels(rmsLevel: number): number -- 1 equivalent call inferred from this helper
	if rmsLevel <= 0 then
		return -math.huge
	end
	return math.log10(rmsLevel) * 20
end

local function amplitudeToNormalized(rmsLevel: number): number -- 1 equivalent call inferred from this helper
	local result = amplitudeToDecibels(rmsLevel) -- inferred equivalent call
	if result == -math.huge then
		return 0
	end
	return math.clamp((result - -60) / 60, 0, 1)
end

local function sampleVolume(p, p2, flag: boolean)
	if not p then
		return random:NextNumber(0, 1)
	end

	local result = amplitudeToNormalized(p.RmsLevel) -- inferred equivalent call
	local current = math.max(p2.current * 0.95, result)
	p2.current = current

	if flag then
		return if current > 0.01 then result / current else result
	end
	return result
end

return {
	BAR_WIDTH = 2,
	BAR_GAP = 2,
	ITEM_WIDTH = 4,
	RENDER_INTERVAL = 0.1,

	amplitudeToDecibels = amplitudeToDecibels,
	amplitudeToNormalized = amplitudeToNormalized,
	sampleVolume = sampleVolume,
	useAudioAnalyzer = useAudioAnalyzer,
}