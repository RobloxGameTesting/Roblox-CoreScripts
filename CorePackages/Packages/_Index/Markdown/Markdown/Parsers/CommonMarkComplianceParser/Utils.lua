local Markdown = script:FindFirstAncestor("Markdown")
local Constants = require(Markdown.Parsers.Constants)
local Types = require(Markdown.Types)

local dict = {
	BOLD = { char = "*", length = 1 },
	BOLD_2 = { char = "*", length = 2 },
	ITALIC = { char = "_", length = 1 },
	ITALIC_2 = { char = "_", length = 2 },
	STRIKE = { char = "~", length = 1 },
	INLINE_CODE = { char = "`", length = 1 },
}

local Utils = {}

function Utils.getDelimiterInfo(key: string)
	return dict[key]
end

function Utils.causesLineBreak(p): boolean
	return p.name ~= "TEXT" or string.find(p.text, "\n", 0, true) ~= nil
end

function Utils.getTokenNameFromCharAndLength(kind, p: number): string
	if kind == "`" then
		return "INLINE_CODE"
	elseif kind == "~" then
		return "STRIKE"
	elseif p == 2 then
		return kind == "*" and "BOLD_2" or "ITALIC_2"
	end
	return kind == "*" and "BOLD" or "ITALIC"
end

function Utils.canDelimitersMatch(a, b): boolean
	if a.runLength == 0 or b.runLength == 0 then
		return false
	end

	local canClose = a.canOpen and a.canClose or b.canOpen and b.canClose
	if not canClose then
		return true
	end

	if a.runLength % 3 == 0 and b.runLength % 3 == 0 then
		return true
	end

	return (a.runLength + b.runLength) % 3 ~= 0
end

function Utils.addDelimiterMatch(self, value)
	local matches = self.matches or {}
	self.matches = matches

	local v = 1
	local v2 = #matches
	local index = v2 + 1

	local startIdx = value.with.startIdx

	while v <= v2 do
		local midpoint = math.floor((v + v2) / 2)
		if startIdx < matches[midpoint].with.startIdx then
			index = midpoint
			v2 = midpoint - 1
		else
			v = midpoint + 1
		end
	end

	table.insert(matches, index, value)
end

function Utils.isWhitespace(char: string?): boolean
	if not char or #char == 0 then
		return true
	end

	if char:match(Constants.ASCII.WHITESPACE_PATTERN) ~= nil then
		return true
	end

	if Constants.UNICODE.WHITESPACE[utf8.codepoint(char)] then
		return true
	end

	return false
end

function Utils.isPunctuation(char: string?): boolean
	if not char or #char == 0 then
		return false
	end

	if char:match(Constants.ASCII.PUNCTUATION_PATTERN) then
		return true
	end

	local key = utf8.codepoint(char)
	if Constants.UNICODE.PUNCTUATION[key] then
		return true
	end

	return false
end

function Utils.isLeftFlanking(prevChar: string?, nextChar: string?)
	if Utils.isWhitespace(nextChar) then
		return false
	end

	if not Utils.isPunctuation(nextChar) then
		return true
	end

	return Utils.isWhitespace(prevChar) or Utils.isPunctuation(prevChar)
end

function Utils.isRightFlanking(prevChar: string?, nextChar: string?)
	if Utils.isWhitespace(prevChar) then
		return false
	end

	if not Utils.isPunctuation(prevChar) then
		return true
	end

	return Utils.isWhitespace(nextChar) or Utils.isPunctuation(nextChar)
end

function Utils.canOpenEmphasis(data)
	if data.char == "`" then
		return true
	end

	local leftFlanking = Utils.isLeftFlanking(data.prevChar, data.nextChar)

	if not leftFlanking then
		return false
	end

	if data.char ~= "_" then
		return true
	end

	local rightFlanking = Utils.isRightFlanking(data.prevChar, data.nextChar)
	return not rightFlanking or Utils.isPunctuation(data.prevChar)
end

function Utils.canCloseEmphasis(data)
	if data.char == "`" then
		return true
	end

	local rightFlanking = Utils.isRightFlanking(data.prevChar, data.nextChar)

	if not rightFlanking then
		return false
	end

	if data.char ~= "_" then
		return true
	end

	local leftFlanking = Utils.isLeftFlanking(data.prevChar, data.nextChar)
	return not leftFlanking or Utils.isPunctuation(data.nextChar)
end

function Utils.getCharacterContext(p: string, p2: number, p3: number)
	if #p == 0 then
		return {}
	end

	local prevChar, nextChar

	if p2 > 1 then
		local result = utf8.offset(p, -1, p2)
		if result then
			prevChar = utf8.char(utf8.codepoint(p, result))
		end
	end

	local sum = p2 + p3
	if sum <= #p then
		local result = utf8.offset(p, 1, sum)
		if result then
			nextChar = utf8.char(utf8.codepoint(p, result))
		end
	end

	return {
		prevChar = prevChar,
		nextChar = nextChar,
	}
end

function Utils.isInsideInlineCode(list, p: number, y: number?)
	local states = {}
	local state
	for i = y or #list, 1, -1 do
		local item = list[i]
		if item.offset <= p then
			break
		end
		if item.name ~= "INLINE_CODE" then
			continue
		end
		if state and state.offset - 1 == item.offset then
			state.length += 1
			state.offset -= 1
		else
			state = {
				offset = item.offset,
				length = #item.text,
			}
			table.insert(states, 1, state)
		end
	end

	local found = false
	local v = 1
	while v <= #states do
		local length = states[v].length
		local foundIndex
		for i = v + 1, #states do
			if states[i].length == length then
				foundIndex = i
				break
			end
		end

		if foundIndex then
			v = foundIndex + 1
		else
			found = true
			break
		end
	end

	return found
end

return Utils