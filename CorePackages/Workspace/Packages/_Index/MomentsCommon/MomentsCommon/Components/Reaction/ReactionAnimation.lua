local function getDurationSeconds(p)
	return p.frameCount / p.fps
end

local function getFrameIndex(p, p2: number, flag: boolean)
	local rounded = math.floor(p2 * p.fps)

	if flag then
		return rounded % p.frameCount + 1
	end

	return math.min(rounded + 1, p.frameCount)
end

local function getFrameStride(data) -- 1 equivalent call inferred from this helper
	return data.stride or data.cellSize or data.frameSize + (data.padding or 0)
end

local function getFrameRect(data, value: number)
	local frameIndex = math.clamp(value, 1, data.frameCount)
	local v = frameIndex - 1
	local remainder = v % data.columns
	local rounded = math.floor(v / data.columns)
	local frameStride = getFrameStride(data) -- inferred equivalent call

	return {
		frameIndex = frameIndex,
		offset = Vector2.new(remainder * frameStride, rounded * frameStride),
		size = Vector2.new(data.frameSize, data.frameSize),
	}
end

return {
	getDurationSeconds = getDurationSeconds,
	getFrameIndex = getFrameIndex,
	getFrameRect = getFrameRect,
	getFrameStride = getFrameStride,
}