local list = { " ", "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" }

local color = Color3.fromRGB(14, 14, 18)
local color2 = Color3.fromRGB(70, 180, 200)
local white = Color3.fromRGB(255, 255, 255)
local color3 = Color3.fromRGB(140, 140, 150)
local color4 = Color3.fromRGB(200, 200, 220)
local color5 = Color3.fromRGB(220, 90, 90)
local color6 = Color3.fromRGB(80, 220, 100)
local color7 = Color3.fromRGB(220, 200, 80)
local color8 = Color3.fromRGB(220, 80, 80)
local color9 = Color3.fromRGB(110, 110, 120)

local function rttColor(x: number): Color3 -- 3 equivalent calls inferred from this helper
	if x < 0 then
		return color9
	elseif x < 30 then
		return color6
	elseif x < 80 then
		return color7
	end
	return color8
end

local function rgbTag(color: Color3): string -- 1 equivalent call inferred from this helper
	return string.format(
		"rgb(%d,%d,%d)",
		math.floor(color.R * 255),
		math.floor(color.G * 255),
		math.floor(color.B * 255)
	)
end

local function colorTag(color: Color3, tag: string): string -- 19 equivalent calls inferred from this helper
	return string.format('<font color="%s">%s</font>', rgbTag(color), tag) -- inferred equivalent call
end

local function escapeRich(text: string): string -- 10 equivalent calls inferred from this helper
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function glyphPad(count: number): string -- 1 equivalent call inferred from this helper
	return '<font transparency="1">' .. string.rep("█", count) .. "</font>"
end

local function cellPad(count: number, flag: boolean?) -- 5 equivalent calls inferred from this helper
	if flag then
		return glyphPad(count) -- inferred equivalent call
	end
	return (colorTag(color9, string.rep(" ", count))) -- inferred equivalent call
end

local function bar(p: number)
	if p < 0 then
		return colorTag(color9, string.rep("░", 18))
	end

	local count = math.max(1, math.min(18, math.floor(math.min(p / 300, 1) * 18 + 0.5)))
	return colorTag(rttColor(p), string.rep("█", count)) .. colorTag(color9, string.rep("▒", 18 - count)) -- inferred equivalent call
end

local function sparkline(list2, flag: boolean?)
	if not list2 or #list2 == 0 then
		return cellPad(12, flag) -- inferred equivalent call
	end
	local maxItem = 1
	for _, item in ipairs(list2) do
		if item >= 0 and item > maxItem then
			maxItem = item
		end
	end
	local count = 12 - #list2
	local list3 = {}
	if count > 0 then
		table.insert(list3, cellPad(count, flag)) -- inferred equivalent call
	end
	for _, item in ipairs(list2) do
		if item < 0 then
			table.insert(list3, colorTag(color9, flag and "░" or "×"))
		else
			local min = math.min(#list, math.max(1, math.floor(item / maxItem * (#list - 1) + 1)))
			table.insert(list3, if min == 1 and flag then cellPad(1, true) else colorTag(rttColor(item), list[min])) -- inferred equivalent call
		end
	end
	return table.concat(list3)
end

local function committedHistory(history)
	local foundIndex
	for i = 1, #history do
		local item = history[i]
		if item and item >= 0 then
			foundIndex = i
			break
		end
	end
	if not foundIndex then
		return {}
	end
	local result = {}
	for i = foundIndex, #history do
		result[#result + 1] = history[i]
	end
	return result
end

local function historyStats(list)
	local count, sum, count2 = 0, 0, 0
	for _, item in ipairs(list) do
		if item < 0 then
			count += 1
		else
			sum += item
			count2 += 1
		end
	end
	local v = 0
	if count2 >= 2 then
		local ratio = sum / count2
		local sum2 = 0
		for _, item in ipairs(list) do
			if item >= 0 then
				sum2 += (item - ratio) * (item - ratio)
			end
		end
		v = math.sqrt(sum2 / count2)
	end
	return #list, count, v
end

local function historyMedian(list)
	local list2 = {}
	for _, item in ipairs(list) do
		if item >= 0 then
			list2[#list2 + 1] = item
		end
	end
	if #list2 == 0 then
		return nil
	end
	table.sort(list2)
	local len = #list2
	if len % 2 == 1 then
		return list2[(len + 1) // 2]
	end
	return (list2[len // 2] + list2[len // 2 + 1]) / 2
end

local function historyMean(list) -- 2 equivalent calls inferred from this helper
	local sum, count = 0, 0
	for _, item in ipairs(list) do
		if item >= 0 then
			sum += item
			count += 1
		end
	end
	if count == 0 then
		return nil
	end
	return sum / count
end

local function statsCell(list)
	local v, count, v2 = historyStats(list)
	if v == 0 then
		return colorTag(color9, escapeRich(string.format("%-" .. 11 .. "s", "—"))) -- inferred equivalent call
	end
	local rounded = math.floor(count / v * 100 + 0.5)
	local text = string.format("%d%% ±%dms", rounded, math.floor(v2 + 0.5))
	local color = count == 0 and color6 or rounded >= 25 and color8 or color7
	return colorTag(color, escapeRich(string.format("%-" .. 11 .. "s", text))) -- inferred equivalent call
end

local function rttCell(p: number?)
	if not p or p < 0 then
		return colorTag(color9, string.rep(" ", 7) .. "—")
	end

	local text = string.format("%" .. 8 .. "s", string.format("%.1fms", p))
	return colorTag(rttColor(p), escapeRich(text)) -- inferred equivalent call
end

local function timeoutCell() -- 2 equivalent calls inferred from this helper
	return colorTag(color9, escapeRich(string.format("%" .. 8 .. "s", "timeout"))) -- inferred equivalent call
end

local function formatInterval(p: number): string
	if not p or p <= 0 then
		return "?"
	end
	local rounded = math.floor(p / 1000 + 0.5)
	if rounded < 60 then
		return string.format("%ds", rounded)
	end
	local v = rounded / 60
	if v == math.floor(v) then
		return string.format("%dm", v)
	end
	return string.format("%.1fm", v)
end

local function formatElapsed(x: number): string
	local seconds = math.max(0, math.floor(x))
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	return string.format("%d:%02d:%02d", hours, minutes, seconds % 60)
end

local function formatIp(ipString: string): string
	local texts = {}
	for match in ipString:gmatch("[^.]+") do
		table.insert(texts, string.format("%3s", match))
	end
	return table.concat(texts, ".")
end

local function separator(value: number?)
	return colorTag(color2, string.rep("─", value or 96))
end

local function vipCell(ipString: string, port: number?, flag: boolean, value: number?) -- 1 equivalent call inferred from this helper
	local v = value or 20
	local text = ":" .. tostring(port and port > 0 and port or 3478)
	local text2

	if not flag then
		text2 = formatIp(ipString) .. text
	else
		local v2 = v - #text - 2
		if v2 >= #ipString then
			text2 = "[" .. ipString .. "]" .. text
		else
			local v3 = v2 - 1
			local rounded = math.ceil(v3 / 2)
			local v4 = ipString:sub(1, rounded)
			local v5 = ipString:sub(#ipString - (v3 - rounded) + 1)
			local match = v4:match("^(.*:)[^:]*$")
			if match and #match * 2 >= #v4 then
				v4 = match
			end
			local match2 = v5:match("^[^:]*(:.*)$")
			if match2 and #match2 * 2 >= #v5 then
				v5 = match2
			end
			text2 = "[" .. v4 .. "~" .. v5 .. "]" .. text
		end
	end
	return colorTag(color3, escapeRich(text2 .. string.rep(" ", math.max(0, v - (utf8.len(text2) or #text2))))) -- inferred equivalent call
end

local text = "    └ v6" .. string.rep(" ", 6)

local text2 = "    └ v6 dbg" .. string.rep(" ", 2)

local function ipv6DeltaCell(p: number?, __med: number?) -- 1 equivalent call inferred from this helper
	if not p or not __med then
		return ""
	end
	local difference = p - __med
	return "   " .. colorTag(difference <= 0 and color6 or color8, escapeRich(string.format("Δ %+.1fms", difference))) -- inferred equivalent call
end

local function renderIpv6Row(v6, __med: number?, value: number)
	local list = committedHistory(v6.history or {})

	local flag = v6.rttMs ~= nil and v6.rttMs >= 0
	local v = flag and historyMedian(list) or nil
	local v2 = flag and historyMean(list) or nil -- inferred equivalent call
	local v3 = flag and rttCell(v6.rttMs) or timeoutCell() -- inferred equivalent call
	return colorTag(color3, v6.debug and text2 or text) .. rttCell(v) .. " " .. rttCell(v2) .. " " .. v3 .. "   " -- inferred equivalent call
		.. statsCell(list) .. "   " .. vipCell(tostring(v6.ipString or "?"), tonumber(v6.port), true, value) .. "   "
		.. bar(v or -1) .. "   " .. sparkline(list, true) .. ipv6DeltaCell(v, __med) -- inferred equivalent call
end

local function renderPopRows(list, data, p: string, flag: boolean, value: number, flag2: boolean)
	local popCode = tostring(data.popCode or "?")
	local ipString = tostring(data.ipString or "—")

	local text = p .. " " .. colorTag(flag and white or color3, escapeRich(string.format("%-10s", popCode))) -- inferred equivalent call
		.. rttCell(flag and data.__med or nil) .. " " .. rttCell(flag and data.__avg or nil) .. " "
		.. (flag and rttCell(data.rttMs) or timeoutCell()) .. "   " .. statsCell(data.__hist) .. "   " -- inferred equivalent call
		.. vipCell(ipString, tonumber(data.port), nil, value) .. "   " .. bar(flag and data.__sort or -1) .. "   " -- inferred equivalent call
		.. sparkline(data.__hist, flag2)
	table.insert(list, text)
	if data.v6 then
		table.insert(list, renderIpv6Row(data.v6, flag and data.__med or nil, value))
	end
end

local function prepareRows(list)
	local result = {}
	local result2 = {}
	for _, item in ipairs(list) do
		item.__hist = committedHistory(item.history or {})
		if item.rttMs and item.rttMs >= 0 then
			item.__med = historyMedian(item.__hist)
			item.__avg = historyMean(item.__hist) -- inferred equivalent call
			item.__sort = item.__med or item.rttMs
			table.insert(result, item)
		else
			table.insert(result2, item)
		end
	end

	table.sort(result, function(a, b)
		return a.__sort < b.__sort
	end)
	table.sort(result2, function(a, b)
		return tostring(a.popCode) < tostring(b.popCode)
	end)
	return result, result2
end

local function anyIpv6Enabled(list): boolean -- 1 equivalent call inferred from this helper
	for _, item in ipairs(list) do
		if item.ipv6Enabled then
			return true
		end
	end
	return false
end

local function renderSnapshot(list, p: number, p2: number, p3: number): string
	local list2 = {}
	local list3 = {}
	for _, item in ipairs(list) do
		table.insert(item.debug and list3 or list2, item)
	end
	local result, result2 = prepareRows(list2)
	local result3, result4 = prepareRows(list3)

	local found = false
	for _, item in ipairs(list) do
		if item.v6 then
			found = true
			break
		end
	end

	local value = if found then 107 else 96
	local v = 20
	for _, item in ipairs(list) do
		if found or (tonumber(item.port) or 0) >= 10000 then
			v = 21
			break
		end
	end

	local list4 = {}

	local maxSampleEpochMs = 0
	for _, item in ipairs(list) do
		local lastSampleEpochMs = item.lastSampleEpochMs or 0
		if lastSampleEpochMs > maxSampleEpochMs then
			maxSampleEpochMs = lastSampleEpochMs
		end
	end
	local text = ""
	if maxSampleEpochMs > 0 and p3 and p3 > 0 then
		local clamped = math.max(0, math.floor((maxSampleEpochMs + p3 - os.time() * 1000) / 1000 + 0.5))
		text = string.format("   next %ds", clamped)
	end
	local text3 = string.format(
		"probe #%d   every %s%s   up %s",
		p,
		formatInterval(p3),
		text,
		formatElapsed(p2)
	)
	local anyIpv6Enabled2 = anyIpv6Enabled(list) -- inferred equivalent call
	local text4 = anyIpv6Enabled2 and "[engine] [v6 enabled]" or "[engine]"
	local count = value - #("Roblox TURN/STUN UDP Latency Monitor " .. text4 .. "   " .. text3)
	if count < 3 then
		count = 3
	end

	local text5 = colorTag(white, "Roblox TURN/STUN UDP Latency Monitor") .. " " .. colorTag(color3, text4) -- inferred equivalent call
		.. string.rep(" ", count) .. colorTag(color3, text3) -- inferred equivalent call

	table.insert(list4, text5)
	table.insert(list4, separator(value))

	local text6 = "%" .. 8 .. "s"
	local formatString = "%-3s %-10s" .. text6 .. " " .. text6 .. " " .. text6 .. "   " .. ("%-" .. 11 .. "s")
		.. "   " .. ("%-" .. v .. "s") .. "   "
	local text7 = escapeRich(string.format( -- inferred equivalent call
		formatString, "#", "PoP", "Med RTT", "Avg RTT", "Last RTT", "Loss/Jit", "TURN VIP"
	)) .. "Bar" .. (if anyIpv6Enabled2 then cellPad(15, true) else string.rep(" ", 15)) .. "   Trend" -- inferred equivalent call
		.. (if found then cellPad(7, true) .. "   Δ v6" else "") -- inferred equivalent call
	table.insert(list4, colorTag(color4, text7))
	table.insert(list4, separator(value))

	local count2 = 1
	for _, item in ipairs(result) do
		renderPopRows(
			list4,
			item,
			colorTag(color3, escapeRich(string.format("%2d.", count2))), -- inferred equivalent call
			true,
			v,
			anyIpv6Enabled2
		)
		count2 += 1
	end
	for _, item in ipairs(result2) do
		renderPopRows(list4, item, colorTag(color9, " — "), false, v, anyIpv6Enabled2) -- inferred equivalent call
	end

	if #list3 > 0 then
		table.insert(list4, colorTag(color3, escapeRich("debug — public STUN servers, not Roblox PoPs"))) -- inferred equivalent call
		for _, item in ipairs(result3) do
			renderPopRows(list4, item, colorTag(color3, " · "), true, v, anyIpv6Enabled2) -- inferred equivalent call
		end
		for _, item in ipairs(result4) do
			renderPopRows(list4, item, colorTag(color9, " — "), false, v, anyIpv6Enabled2) -- inferred equivalent call
		end
	end

	table.insert(list4, separator(value))

	local count3, sum = 0, 0
	local popCode, min___sort, popCode2, max___sort
	for _, item in ipairs(result) do
		count3 += 1
		local __sort = item.__sort
		sum += __sort
		if not min___sort or __sort < min___sort then
			min___sort = __sort
			popCode = tostring(item.popCode)
		end
		if not max___sort or __sort > max___sort then
			max___sort = __sort
			popCode2 = tostring(item.popCode)
		end
	end
	local v2 = count3 > 0 and sum / count3 or 0
	local len = #result2
	local texts = {}
	if popCode then
		table.insert(texts, "best " .. colorTag(color6, string.format("%s %.1fms", popCode, min___sort))) -- inferred equivalent call
	end
	if popCode2 then
		table.insert(texts, "worst " .. colorTag(color8, string.format("%s %.1fms", popCode2, max___sort))) -- inferred equivalent call
	end
	if count3 > 0 then
		table.insert(texts, "avg " .. colorTag(color7, string.format("%.1fms", v2))) -- inferred equivalent call
	end
	table.insert(texts, string.format("%d ok   ", count3) .. colorTag(color9, string.format("%d timeout", len))) -- inferred equivalent call

	local count4, count5 = 0, 0
	for _, item in ipairs(list2) do
		if item.v6 and not item.v6.debug then
			count4 += 1
			if item.v6.rttMs and item.v6.rttMs >= 0 then
				count5 += 1
			end
		end
	end
	if count4 > 0 then
		table.insert(
			texts,
			"v6 " .. colorTag(count5 > 0 and color6 or color8, string.format("%d/%d ok", count5, count4)) -- inferred equivalent call
		)
	end
	local text8 = table.concat(texts, "   │   ")
	table.insert(list4, text8)

	return table.concat(list4, "\n")
end

return {
	POLL_INTERVAL_SECONDS = 1,
	HISTORY_LEN = 12,
	TEXT_SIZE = 14,
	SEP_WIDTH = 96,

	COLOR_BG = color,
	COLOR_BORDER = color2,
	COLOR_HEADER = color4,
	COLOR_DIM = color3,
	COLOR_CLOSE = color5,
	COLOR_RED = color8,
	rttColor = rttColor,
	colorTag = colorTag,
	escapeRich = escapeRich,
	bar = bar,
	sparkline = sparkline,
	rttCell = rttCell,
	formatIp = formatIp,
	vipCell = vipCell,
	separator = separator,
	formatInterval = formatInterval,
	formatElapsed = formatElapsed,
	committedHistory = committedHistory,
	historyStats = historyStats,
	historyMedian = historyMedian,
	historyMean = historyMean,
	renderSnapshot = renderSnapshot,
}