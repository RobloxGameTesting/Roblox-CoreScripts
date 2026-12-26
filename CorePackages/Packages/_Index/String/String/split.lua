-- 1 of 2 functions is the same as in String 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent
local findOr = require(parent.findOr)
local slice = require(parent.slice)

local parent2 = parent.Parent
local ES7Types = require(parent2.ES7Types)

local MAX_SAFE_INTEGER = require(parent2.Number).MAX_SAFE_INTEGER

local function split(str: string, _pattern, _limit: number?)
	if _pattern == nil then
		return { str }
	end
	if _limit == 0 then
		return {}
	end
	local limit = if _limit == nil or _limit < 0 then MAX_SAFE_INTEGER else _limit

	local patternList

	if typeof(_pattern) == "string" then
		if _pattern == "" then
			local result = {}
			for match in str:gmatch(".") do
				table.insert(result, match)
			end
			return result
		end
		patternList = { _pattern }
	else
		patternList = _pattern
	end
	local init = 1
	local result = {}
	local lastMatch
	local strLen, invalidBytePosition = utf8.len(str)
	assert(strLen ~= nil, ("string `%s` has an invalid byte at position %s"):format(str, tostring(invalidBytePosition)))

	repeat
		local match = findOr(str, patternList, init)
		if match ~= nil then
			table.insert(result, slice(str, init, match.index))
			local matchLength = utf8.len(match.match)

			init = match.index + matchLength
		else
			table.insert(result, slice(str, init, nil))
		end
		if match ~= nil then
			lastMatch = match
		end
	until match == nil or init > strLen or limit <= #result
	if lastMatch ~= nil then
		local lastMatchLength, invalidBytePosition_ = utf8.len(lastMatch.match)
		assert(
			lastMatchLength ~= nil,
			("string `%s` has an invalid byte at position %s"):format(lastMatch.match, tostring(invalidBytePosition_))
		)

		if lastMatch.index + lastMatchLength == strLen + 1 then
			table.insert(result, "")
		end
	end
	return result
end

return split