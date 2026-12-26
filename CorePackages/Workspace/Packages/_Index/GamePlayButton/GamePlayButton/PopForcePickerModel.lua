local dict = {
	AMS = "Amsterdam",
	ATL = "Atlanta",
	BOM = "Mumbai",
	CDG = "Paris",
	DFW = "Dallas",
	FRA = "Frankfurt",
	GRU = "São Paulo",
	HKG = "Hong Kong",
	IAD = "Washington, DC",
	ICN = "Seoul",
	LAX = "Los Angeles",
	LHR = "London",
	NRT = "Tokyo",
	ORD = "Chicago",
	SEA = "Seattle",
	SFO = "San Francisco",
	SIN = "Singapore",
	SJC = "San Jose",
	SYD = "Sydney",
}

local function isReachablePing(value): boolean -- 2 equivalent calls inferred from this helper
	return type(value) == "number" and value >= 0 and value < math.huge
end

local function buildRoster(list, popCode: string)
	local byPopCode = {}
	local roster = {}
	for _, item in ipairs(list) do
		local popCode2 = item.popCode
		if type(popCode2) ~= "string" or popCode2 == "" then
			continue
		end
		local entry = byPopCode[popCode2]
		local v = entry or { popCode = popCode2 }
		if not entry then
			byPopCode[popCode2] = v
			table.insert(roster, v)
		end
		local rttMs = item.rttMs
		if isReachablePing(rttMs) and (v.rttMs == nil or rttMs < v.rttMs) then -- inferred equivalent call
			v.rttMs = rttMs
		end
	end

	if popCode ~= "" and byPopCode[popCode] == nil then
		table.insert(roster, { popCode = popCode })
	end

	table.sort(roster, function(a, b): boolean
		if a.rttMs ~= nil and b.rttMs ~= nil then
			return if a.rttMs == b.rttMs then a.popCode < b.popCode else a.rttMs < b.rttMs
		elseif a.rttMs ~= nil then
			return true
		elseif b.rttMs ~= nil then
			return false
		end
		return a.popCode < b.popCode
	end)

	return roster
end

local function getDisplayCode(text: string): string -- 1 equivalent call inferred from this helper
	return string.upper(text)
end

local function getLocationName(text: string)
	local displayCode = getDisplayCode(text) -- inferred equivalent call
	local key = string.match(displayCode, "^([A-Z][A-Z][A-Z])%d*$")
	return key and dict[key] or displayCode
end

local function formatPing(value: number?): string
	if value ~= nil and isReachablePing(value) then -- inferred equivalent call
		return string.format("%.0f ms", math.floor(value + 0.5))
	end
	return "Ping unavailable"
end

local function getVisibleRoster(list, popCode: string, flag: boolean)
	if flag then
		return table.clone(list)
	end

	local result = {}
	for i, item in ipairs(list) do
		if i <= 5 or item.popCode == popCode then
			table.insert(result, item)
		end
	end
	return result
end

return {
	buildRoster = buildRoster,
	getDisplayCode = getDisplayCode,
	getLocationName = getLocationName,
	formatPing = formatPing,
	getVisibleRoster = getVisibleRoster,
}