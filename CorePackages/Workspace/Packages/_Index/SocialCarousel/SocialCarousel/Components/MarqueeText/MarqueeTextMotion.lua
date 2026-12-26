local set = {
	ar = true,
	fa = true,
	he = true,
	ur = true,
}

local function textDirectionFromLocale(text: string)
	local text2 = string.lower(string.match(text, "^([^%-]+)") or text)
	if set[text2] then
		return Enum.TextDirection.RightToLeft
	end
	return Enum.TextDirection.LeftToRight
end

local function travelDistance(p: number, p2: number): number
	if p <= 0 or p2 <= 0 then
		return 0
	end

	return math.max(p + 24, p2)
end

local function overflows(p: number, p2: number): boolean
	return p2 > 0 and p2 < p
end

local function advanceMarquee(data, p: number, p2: number, p3: number, p4: number)
	if data.finished or p <= 0 or p4 <= 0 then
		return {
			offset = 0,
			loopsCompleted = data.loopsCompleted,
			finished = true,
		}
	end

	if p2 <= 0 or p3 <= 0 then
		return data
	end

	if p <= data.offset then
		return data
	end

	local offset = data.offset + p2 * p3
	local loopsCompleted = data.loopsCompleted
	while offset >= p and loopsCompleted < p4 do
		offset -= p
		loopsCompleted += 1
	end

	if loopsCompleted >= p4 then
		return {
			offset = 0,
			loopsCompleted = loopsCompleted,
			finished = true,
		}
	end

	return {
		offset = offset,
		loopsCompleted = loopsCompleted,
		finished = false,
	}
end

local function signedOffset(p: number, textDirection): number
	if textDirection == Enum.TextDirection.RightToLeft then
		return p
	end
	return -p
end

return {
	DEFAULT_SPEED = 25,
	DEFAULT_MAX_LOOPS = 2,
	GAP = 24,
	textDirectionFromLocale = textDirectionFromLocale,
	travelDistance = travelDistance,
	overflows = overflows,
	advance = advanceMarquee,
	signedOffset = signedOffset,
}