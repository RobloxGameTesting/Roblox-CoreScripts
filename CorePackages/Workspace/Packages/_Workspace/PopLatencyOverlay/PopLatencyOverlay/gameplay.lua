local format = require(script.Parent.format)

local function regionOf(popCode: string): string -- 3 equivalent calls inferred from this helper
	return string.upper(string.sub(popCode, 1, 3))
end

local function median(values) -- 2 equivalent calls inferred from this helper
	return format.historyMedian(values)
end

local function pooledHistory(items)
	local maxLen = 0
	for _, item in items do
		maxLen = math.max(maxLen, #item)
	end
	local result = table.create(maxLen, -1)
	for i = 0, maxLen - 1 do
		local list = {}
		for _, item in items do
			local entry = item[#item - i]
			if entry ~= nil and entry >= 0 then
				table.insert(list, entry)
			end
		end
		result[maxLen - i] = median(list) or -1 -- inferred equivalent call
	end
	return result
end

local function statsByRegion(items)
	local valuesByKey = {}
	local dict = {}
	for _, item in items do
		if typeof(item.popCode) == "string" then
			local key = regionOf(item.popCode) -- inferred equivalent call
			valuesByKey[key] = valuesByKey[key] or {}
			dict[key] = dict[key] or {}
			local committedHistory = format.committedHistory(item.history or {})
			local flag = false
			for _, v in committedHistory do
				if v >= 0 then
					table.insert(valuesByKey[key], v)
					flag = true
				end
			end
			if not flag and typeof(item.rttMs) == "number" and item.rttMs >= 0 then
				table.insert(valuesByKey[key], item.rttMs)
			end
			if #committedHistory > 0 then
				table.insert(dict[key], committedHistory)
			end
		end
	end

	local result = {}
	for k, value in valuesByKey do
		local medianMs = median(value) -- inferred equivalent call
		if medianMs then
			local _, _, v = format.historyStats(value)
			result[k] = {
				medianMs = medianMs,
				jitterMs = if #value >= 2 then v else nil,
				history = pooledHistory(dict[k]),
			}
		end
	end
	return result
end

local function recentProbe(items, p: string, p2: number)
	local sum, sum2, count = 0, 0, 0
	local list = {}
	local silentPops = {}
	for _, item in items do
		if typeof(item.popCode) == "string" and regionOf(item.popCode) == p then -- inferred equivalent call
			count += 1
			local committedHistory = format.committedHistory(item.history or {})
			local list2 = {}
			for i = math.max(1, #committedHistory - p2 + 1), #committedHistory do
				table.insert(list2, committedHistory[i])
			end
			local list3 = {}
			for _, item2 in list2 do
				if item2 >= 0 then
					table.insert(list3, item2)
				end
			end
			if p2 <= #list2 and #list3 == 0 then
				table.insert(silentPops, item.popCode)
			else
				sum += #list2
				sum2 += #list2 - #list3
				for _, item2 in list3 do
					table.insert(list, item2)
				end
			end
		end
	end
	return {
		loss = if sum > 0 then sum2 / sum else nil,
		medianMs = format.historyMedian(list),
		silentPops = silentPops,
		allSilent = count > 0 and #silentPops == count,
	}
end

local function currentRegion(p) -- 2 equivalent calls inferred from this helper
	if p == nil or p.localServer then
		return nil
	elseif p.popCode then
		return regionOf(p.popCode)
	end
	return nil
end

local function msText(ms: number?) -- 8 equivalent calls inferred from this helper
	if ms == nil or ms < 0 then
		return format.colorTag(format.COLOR_RED, "—")
	end
	return format.colorTag(format.rttColor(ms), string.format("%.0f ms", ms))
end

local function jitterText(jitterMs: number?) -- 2 equivalent calls inferred from this helper
	return if jitterMs then format.colorTag(format.COLOR_DIM, string.format(" ±%.0f ms jitter", jitterMs)) else ""
end

local function alternatives(items, p: string?)
	local result = {}
	for region, item in items do
		if region ~= p then
			table.insert(result, { region = region, medianMs = item.medianMs, jitterMs = item.jitterMs })
		end
	end
	table.sort(result, function(a, b)
		return a.medianMs < b.medianMs
	end)
	while #result > 3 do
		table.remove(result)
	end
	return result
end

local function dim(p: string) -- 12 equivalent calls inferred from this helper
	return format.colorTag(format.COLOR_DIM, p)
end

local text = string.rep(" ", 24)

local function deltaText(ms: number?, ms2: number?) -- 2 equivalent calls inferred from this helper
	return if ms and ms2 then format.colorTag(format.COLOR_DIM, string.format("%+.0f ms", ms - ms2)) else nil
end

local dict = {
	Server = "Server",
	Automatic = "Client (Automatic)",
}

local function addPingLines(list, data): boolean
	local hasClientMs = data.lastMs ~= nil and data.serverMs ~= nil and data.clientMs ~= nil
	table.insert(list, "  Data Ping (RCC)       " .. msText(data.dataMs)) -- inferred equivalent call
	if hasClientMs then
		table.insert(list, "  Last ping             " .. msText(data.lastMs)) -- inferred equivalent call
		table.insert(list, "    server              " .. msText(data.serverMs)) -- inferred equivalent call
		table.insert(list, "    client              " .. msText(data.clientMs)) -- inferred equivalent call
		table.insert(list, "    network (RakNet)    " .. msText(data.splitRakMs)) -- inferred equivalent call
		local v
		if data.lastMs and data.serverMs and data.clientMs and data.splitRakMs then
			v = data.lastMs - (data.serverMs + data.clientMs + data.splitRakMs)
		end

		if v and v < -10 then
			table.insert(list, "    unaccounted         " .. dim("stages out of sync")) -- inferred equivalent call
		elseif v and v > 10 then
			table.insert(list, "    unaccounted         " .. dim(string.format("+%.0f ms", v))) -- inferred equivalent call
		end
	end
	if data.fps and data.fps > 0 then
		table.insert(
			list,
			"  Client frame rate     " .. string.format("%.0f fps", data.fps)
				.. dim(string.format(" · %.1f ms/frame", 1000 / data.fps)) -- inferred equivalent call
		)

		if data.worstFrameMs then
			local text2 = string.format("worst frame %.0f ms", data.worstFrameMs)
			table.insert(
				list,
				text .. (if data.worstFrameMs >= 100 then format.colorTag(format.COLOR_RED, text2) else dim(text2)) -- inferred equivalent call
			)
		end
	end
	return hasClientMs
end

local function addProbeLines(list, data, data2)
	table.insert(
		list,
		"  PoP probe             " .. msText(if data2 then data2.medianMs else nil) -- inferred equivalent call
			.. jitterText(if data2 then data2.jitterMs else nil) -- inferred equivalent call
	)
	if data2 and #data2.history > 0 then
		table.insert(list, text .. format.sparkline(data2.history))
	end
	if data.probeIntervalMs and data.probeIntervalMs > 0 then
		local probeTargets = data.probeTargets or {}
		table.insert(
			list,
			string.format("  Probe rate            %.0f/s", 1000 / data.probeIntervalMs) .. dim(string.format( -- inferred equivalent call
				" · every %.0f ms · %d PoP%s",
				data.probeIntervalMs,
				#probeTargets,
				#probeTargets == 1 and "" or "s"
			))
		)
	end

	if data.probeDown then
		table.insert(list, "  Probe loss (1 s)      " .. dim("no replies · probe server may be draining")) -- inferred equivalent call
	elseif data.probeLoss then
		local text2 = string.format("%.0f %%", data.probeLoss * 100)
		local probeSilentPops = data.probeSilentPops
		table.insert(
			list,
			"  Probe loss (1 s)      "
				.. (if data.probeLoss > 0 then format.colorTag(format.COLOR_RED, text2) else text2)
				.. dim(if probeSilentPops and #probeSilentPops > 0 then " · " .. format.escapeRich(table.concat(probeSilentPops, ", ")) .. " not answering" else " · your link to the edge") -- inferred equivalent call
		)
	end
end

local function peerStatsPlausible(a: number?, b: number?): boolean
	if a and (a < 0 or a > 1) then
		return false
	end
	if b and (b < 0 or b > 1_000_000) then
		return false
	end
	return true
end

local function addPeerLines(list, data)
	if data.peerStatsInvalid then
		table.insert(list, "  RakNet peer stats     " .. dim("unavailable")) -- inferred equivalent call
	end
	if data.loss then
		local text = string.format("%.1f %%", data.loss * 100)
		table.insert(
			list,
			"  Packet loss           " .. (if data.loss >= 0.01 then format.colorTag(format.COLOR_RED, text) else text)
		)
	end

	if data.resendMsgs then
		table.insert(
			list,
			string.format(
				"  Resend queue          %d %s%s",
				data.resendMsgs,
				data.resendMsgs == 1 and "msg" or "msgs",
				if data.resendBytes then dim(string.format(" · %.1f KB", data.resendBytes / 1024)) else "" -- inferred equivalent call
			)
		)
	end

	if data.sendKbps or data.receiveKbps then
		table.insert(
			list,
			string.format(
				"  Bandwidth             ↑ %.0f kB/s · ↓ %.0f kB/s",
				data.sendKbps or 0,
				data.receiveKbps or 0
			)
		)
	end

	if data.congested ~= nil then
		table.insert(
			list,
			"  Congestion limited    "
				.. (if data.congested then format.colorTag(format.COLOR_RED, "<b>YES</b>") else "no")
		)
	end
end

local function locationText(data, p: string?)
	if data == nil then
		return "Connecting…"
	elseif data.localServer == true then
		return "LOCAL RCC" .. dim(" · this machine, region not applicable") -- inferred equivalent call
	elseif p then
		return format.escapeRich(if data.popCode then string.upper(data.popCode) else p)
	end
	return format.escapeRich(string.format("unknown location (DC %s)", tostring(data.dataCenterId or "?")))
end

local function render(data, items, data2, key: string?): string
	local result = statsByRegion(items)

	local v
	if data == nil or data.localServer then
		v = currentRegion(nil) -- inferred equivalent call
	elseif data.popCode then
		v = regionOf(data.popCode) -- inferred equivalent call
	else
		v = currentRegion(nil) -- inferred equivalent call
	end

	local data3 = if v then result[v] else nil
	local localServer = data ~= nil and data.localServer == true

	local list = {}
	table.insert(list, dim("CONNECTED TO"))
	table.insert(list, "<b>" .. locationText(data, v) .. "</b>")
	if data and data.udmuxEndpoint then
		table.insert(list, "  Edge (UDMUX)          " .. dim(format.escapeRich(data.udmuxEndpoint))) -- inferred equivalent call
	end
	if data and data.rccEndpoint then
		table.insert(list, "  RCC                   " .. dim(format.escapeRich(data.rccEndpoint))) -- inferred equivalent call
	end
	if data and data.ipVersion then
		table.insert(list, "  IP version            IPv" .. tostring(data.ipVersion))
	end
	if key then
		table.insert(list, "  Authority             " .. format.escapeRich(dict[key] or key))
	end

	local pingLines = addPingLines(list, data2)

	table.insert(list, "")
	table.insert(list, dim("CONNECTION"))
	table.insert(list, "  RakPing               " .. msText(data2.rakMs)) -- inferred equivalent call
	if not localServer then
		addProbeLines(list, data2, data3)
	end
	if not pingLines then
		local deltaText2 = deltaText(data2.dataMs, data2.rakMs) -- inferred equivalent call
		if deltaText2 then
			table.insert(list, "  Replication overhead  " .. deltaText2)
		end
	end
	local v2 = if localServer then nil else deltaText(data2.rakMs, if data3 then data3.medianMs else nil) -- inferred equivalent call
	if v2 then
		table.insert(list, "  RakPing vs probe      " .. v2)
	end
	addPeerLines(list, data2)

	local result2 = alternatives(result, v)
	if #result2 > 0 then
		table.insert(list, "")
		table.insert(list, dim(localServer and "PoP REGIONS · probe only" or "OTHER REGIONS · probe only"))
		for _, v3 in result2 do
			table.insert(
				list,
				string.format(
					"  %-20s  %s%s",
					format.escapeRich(v3.region),
					msText(v3.medianMs), -- inferred equivalent call
					jitterText(v3.jitterMs) -- inferred equivalent call
				)
			)
		end
	end

	return table.concat(list, "\n")
end

return {
	render = render,
	peerStatsPlausible = peerStatsPlausible,
	statsByRegion = statsByRegion,
	currentRegion = currentRegion,
	recentProbe = recentProbe,
}