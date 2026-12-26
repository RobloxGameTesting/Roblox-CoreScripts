local function isTime(time): boolean -- 3 equivalent calls inferred from this helper
	return type(time) == "number" and time >= 0 and time < math.huge
end

local function isUnset(kind): boolean -- 4 equivalent calls inferred from this helper
	return kind == nil or kind == "" or kind == 0
end

local function getVideoEdits(data)
	local trim
	if not isUnset(data.trimStartTime) or not isUnset(data.trimEndTime) then -- inferred equivalent call
		if not isTime(data.trimStartTime) or not isTime(data.trimEndTime) then -- inferred equivalent call
			return nil, false
		end
		local trimStartTime = data.trimStartTime
		local trimEndTime = data.trimEndTime
		if trimStartTime >= trimEndTime then
			return nil, false
		end
		trim = { startTime = trimStartTime, endTime = trimEndTime }
	end

	local music
	if not isUnset(data.musicAssetId) or not isUnset(data.musicStartTime) then -- inferred equivalent call
		local musicAssetId = data.musicAssetId
		local musicStartTime = if data.musicStartTime == nil then 0 else data.musicStartTime

		if
			type(musicAssetId) ~= "string"
			or string.match(musicAssetId, "^%d+$") == nil
			or (tonumber(musicAssetId) or 0) <= 0
			or (tonumber(musicAssetId) or 0) == math.huge
			or not isTime(musicStartTime) -- inferred equivalent call
		then
			return nil, false
		end

		music = { assetId = musicAssetId, startTime = musicStartTime }
	end

	return if trim ~= nil or music ~= nil then { trim = trim, music = music } else nil, true
end

local function getPlaybackRange(p: number, p2): (number, number)
	local v = if p2 then math.min(p2.startTime, p) else 0
	local v2 = if p2 then math.min(p2.endTime, p) else p
	return v, v2
end

return {
	getVideoEdits = getVideoEdits,
	getPlaybackRange = getPlaybackRange,
}