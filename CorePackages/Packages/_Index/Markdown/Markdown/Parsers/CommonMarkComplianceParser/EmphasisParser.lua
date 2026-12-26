local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local Utils = require(script.Parent.Utils)

local EmphasisParser = {}

function EmphasisParser.collectDelimiterRun(list, delimiterInfo, startIdx: number)
	local length = delimiterInfo.length
	local v = startIdx + 1

	while v <= #list do
		local delimiterInfo2 = Utils.getDelimiterInfo(list[v].name)
		if not delimiterInfo2 or delimiterInfo2.char ~= delimiterInfo.char then
			break
		end
		length += delimiterInfo2.length
		v += 1
	end

	local prevChar
	local nextChar

	local item = list[startIdx]
	if item and item.context then
		prevChar = item.context.prevChar
	end

	local item2 = list[v - 1]
	if item2 and item2.context then
		nextChar = item2.context.nextChar
	end

	return {
		char = delimiterInfo.char,
		prevChar = prevChar,
		nextChar = nextChar,
		length = length,
		startIdx = startIdx,
		endIdx = v - 1,
	}
end

function EmphasisParser.processEmphasisRun(list, p: number, p2: number)
	local list2 = {}
	local v = p

	local withs = {}
	local list3 = {}
	local startIdx = 1

	while v <= p2 do
		local item = list[v]
		local delimiterInfo = Utils.getDelimiterInfo(item.name)

		if delimiterInfo then
			local delimiterRun = EmphasisParser.collectDelimiterRun(list, delimiterInfo, v)

			local canOpen = Utils.canOpenEmphasis(delimiterRun)
			local canClose = Utils.canCloseEmphasis(delimiterRun)

			table.insert(withs, {
				char = delimiterRun.char,
				runLength = delimiterRun.length,
				origRunLength = delimiterRun.length,
				canOpen = canOpen,
				canClose = canClose,
				startIdx = startIdx,
				tokenStart = delimiterRun.startIdx,
			})

			list2[startIdx] = {
				name = "DELIMITER_RUN",
				text = "",
				delimiterIndex = #withs,
				offset = list[delimiterRun.startIdx].offset,
			}
			startIdx += 1
			v = delimiterRun.endIdx + 1
		else
			list2[startIdx] = item

			if Utils.causesLineBreak(item) then
				table.insert(list3, v)
			end

			startIdx += 1
			v += 1
		end
	end

	local found = false
	for i = p2 + 1, #list do
		if Utils.causesLineBreak(list[i]) then
			found = true
			break
		end
	end

	local keys = {}

	for key, with in withs do
		if with.canClose and with.runLength > 0 then
			local count = #keys
			while count >= 1 do
				local with2 = withs[keys[count]]

				if with2.char == "`" and with.char ~= "`" and with2.canOpen then
					break
				end

				if with2.char ~= with.char or not with2.canOpen or not (with2.runLength > 0) then
					count -= 1
				else
					local canDelimitersMatch = Utils.canDelimitersMatch(with2, with)
					if not canDelimitersMatch then
						count -= 1
					else
						local length = math.min(2, with2.runLength, with.runLength)

						Utils.addDelimiterMatch(with2, {
							with = with,
							length = length,
							isOpener = true,
						})
						Utils.addDelimiterMatch(with, {
							with = with2,
							length = length,
							isOpener = false,
						})

						with2.runLength -= length
						with.runLength -= length

						for _ = #keys, count + 1, -1 do
							table.remove(keys)
						end

						if with2.runLength == 0 then
							table.remove(keys, count)
						end

						if with.runLength == 0 then
							break
						end

						count = #keys
					end
				end
			end
		end
		if with.canOpen and with.runLength > 0 then
			table.insert(keys, key)
		end
	end

	local result = {}

	for i, item in list2 do
		if item.name ~= "DELIMITER_RUN" then
			table.insert(result, item)
		else
			local with = withs[item.delimiterIndex]

			if
				with.char == "`"
				and with.runLength > 0
				and item.delimiterIndex == #withs
				and not found
				and i < #list2
			then
				local found2 = false
				for j = #list3, 1, -1 do
					local item2 = list3[j]
					if item2 > with.tokenStart then
						found2 = true
						break
					elseif item2 <= with.tokenStart then
						break
					end
				end

				if not found2 then
					table.insert(result, {
						name = "EMPHASIS_START",
						text = "INLINE_CODE",
						offset = list[with.tokenStart].offset,
					})
					continue
				end
			end

			local matches = with.matches
			if not matches or #matches == 0 then
				table.insert(result, {
					name = "TEXT",
					text = string.rep(with.char, with.origRunLength),
					offset = item.offset,
				})
			elseif matches[1].isOpener then
				local sum = 0
				for _, match in matches do
					sum += match.length
				end

				local count = with.origRunLength - sum
				if count > 0 then
					table.insert(result, {
						name = "TEXT",
						text = string.rep(with.char, count),
						offset = item.offset,
					})
				end

				for _, match in matches do
					local length = match.length
					while length > 0 do
						local clampedLength = math.min(length, 2)
						local tokenName = Utils.getTokenNameFromCharAndLength(with.char, clampedLength)

						table.insert(result, {
							name = "EMPHASIS_START",
							text = tokenName,
							offset = item.offset,
						})

						length -= clampedLength
					end
				end
			else
				local list4 = {}
				for _, match in matches do
					local length = match.length
					while length > 0 do
						local clampedLength = math.min(length, 2)

						table.insert(list4, {
							name = "EMPHASIS_END",
							text = "",
							offset = item.offset,
						})

						length -= clampedLength
					end
				end

				for j = #list4, 1, -1 do
					table.insert(result, list4[j])
				end

				local sum = 0
				for _, match in matches do
					sum += match.length
				end

				local count = with.origRunLength - sum
				if count > 0 then
					table.insert(result, {
						name = "TEXT",
						text = string.rep(with.char, count),
						offset = item.offset,
					})
				end
			end
		end
	end
	return result
end

return EmphasisParser