local function parseTimestamp(kind: string)
	if kind == "" then
		return nil
	end

	local success, result = pcall(DateTime.fromIsoDate, kind)
	if not success or result == nil then
		return nil
	end

	return result.UnixTimestampMillis
end

local function getAgeMilliseconds(a: number, b: number): number -- 2 equivalent calls inferred from this helper
	return math.max(b - a, 0)
end

local function getRelativeAge(seconds: number?, p: number)
	if seconds == nil then
		return nil
	end
	local ageMilliseconds = getAgeMilliseconds(seconds, p) -- inferred equivalent call
	if ageMilliseconds < 60000 then
		return { unit = "now", count = 0 }
	elseif ageMilliseconds < 3_600_000 then
		return { unit = "minutes", count = math.floor(ageMilliseconds / 60000) }
	elseif ageMilliseconds < 86_400_000 then
		return { unit = "hours", count = math.floor(ageMilliseconds / 3_600_000) }
	elseif ageMilliseconds < 604_800_000 then
		return { unit = "days", count = math.floor(ageMilliseconds / 86_400_000) }
	elseif ageMilliseconds < 2_592_000_000 then
		return { unit = "weeks", count = math.floor(ageMilliseconds / 604_800_000) }
	elseif ageMilliseconds < 31_536_000_000 then
		return { unit = "months", count = math.floor(ageMilliseconds / 2_592_000_000) }
	end
	return { unit = "years", count = math.floor(ageMilliseconds / 31_536_000_000) }
end

local function getNextBucketBoundary(p: number, ageMilliseconds: number, p2: number, p3: number): number -- 6 equivalent calls inferred from this helper
	local product = (math.floor(ageMilliseconds / p2) + 1) * p2
	return p + math.min(product, p3)
end

local function getNextChangeTimestamp(p: number?, p2: number)
	if p == nil then
		return nil
	end
	local ageMilliseconds = getAgeMilliseconds(p, p2) -- inferred equivalent call
	if ageMilliseconds < 60000 then
		return p + 60000
	elseif ageMilliseconds < 3_600_000 then
		return getNextBucketBoundary(p, ageMilliseconds, 60000, 3_600_000) -- inferred equivalent call
	elseif ageMilliseconds < 86_400_000 then
		return getNextBucketBoundary(p, ageMilliseconds, 3_600_000, 86_400_000) -- inferred equivalent call
	elseif ageMilliseconds < 604_800_000 then
		return getNextBucketBoundary(p, ageMilliseconds, 86_400_000, 604_800_000) -- inferred equivalent call
	elseif ageMilliseconds < 2_592_000_000 then
		return getNextBucketBoundary(p, ageMilliseconds, 604_800_000, 2_592_000_000) -- inferred equivalent call
	elseif ageMilliseconds < 31_536_000_000 then
		return getNextBucketBoundary(p, ageMilliseconds, 2_592_000_000, 31_536_000_000) -- inferred equivalent call
	end
	return getNextBucketBoundary(p, ageMilliseconds, 31_536_000_000, math.huge) -- inferred equivalent call
end

return {
	parseTimestamp = parseTimestamp,
	getRelativeAge = getRelativeAge,
	getNextChangeTimestamp = getNextChangeTimestamp,
}