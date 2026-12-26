local function isEmptyResponseBody(value): boolean
	if value == nil then
		return true
	end

	if typeof(value) == "string" then
		return value == ""
	end

	if typeof(value) == "buffer" then
		return buffer.len(value) == 0
	end

	return false
end

local function readFrameLength(text: string, start: number)
	local sum = 0
	local v = 1

	for i = start, math.min(start + 5 - 1, #text) do
		local byte = string.byte(text, i)

		sum += byte % 128 * v

		if byte < 128 then
			return sum, i - start + 1
		end

		v *= 128
	end

	if #text - start + 1 >= 5 then
		error("Frame length varint exceeds maximum size")
	end

	return nil, 0
end

local function extractFrames(text: string)
	local texts = {}
	local v = 1

	while v <= #text do
		local frameLength, v2 = readFrameLength(text, v)
		if frameLength == nil then
			break
		end

		if frameLength == 0 then
			error("Frame length of zero is not a valid frame")
		end

		if frameLength > 52428800 then
			error(`Frame length {frameLength} exceeds maximum supported size`)
		end

		local sum = v + v2
		local v3 = sum + frameLength - 1
		if v3 > #text then
			break
		end

		table.insert(texts, string.sub(text, sum, v3))
		v = v3 + 1
	end

	return texts, string.sub(text, v)
end

return {
	isEmptyResponseBody = isEmptyResponseBody,
	extractFrames = extractFrames,
}