local CommonMark = script:FindFirstAncestor("CommonMark")
local Scanner = require(CommonMark.parser.beta.Scanner)

local byte = string.byte

local set = {}

for i = 1, 32 do
	set[byte("!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~", i)] = true
end

local function isEscapable(key: number): boolean -- 4 equivalent calls inferred from this helper
	return set[key] == true
end

local LinkScanner = {}

function LinkScanner.scanLinkLabelContent(object): boolean
	while object:hasNext() do
		local result = object:peek()
		if result == 92 then
			object:next()
			if isEscapable(object:peek()) then -- inferred equivalent call
				object:next()
			end
		elseif result == 93 then
			return true
		elseif result == 91 then
			return false
		else
			object:next()
		end
	end
	return true
end

local function scanLinkDestinationWithBalancedParens(object): boolean
	local count = 0
	local first = true
	while object:hasNext() do
		local result = object:peek()
		if result == 32 then
			return not first
		elseif result == 92 then
			object:next()
			if isEscapable(object:peek()) then -- inferred equivalent call
				object:next()
			end
		elseif result == 40 then
			count += 1

			if count > 32 then
				return false
			end
			object:next()
		elseif result == 41 then
			if count == 0 then
				return true
			end
			count -= 1

			object:next()
		else
			if result < 32 or result == 127 then
				return not first
			end
			object:next()
		end
		first = false
	end
	return true
end

function LinkScanner.scanLinkDestination(object)
	if not object:hasNext() then
		return false
	end

	if object:nextChar(60) then
		while object:hasNext() do
			local result = object:peek()
			if result == 92 then
				object:next()
				if isEscapable(object:peek()) then -- inferred equivalent call
					object:next()
				end
			elseif result == 10 or result == 60 then
				return false
			elseif result == 62 then
				object:next()
				return true
			else
				object:next()
			end
		end
		return false
	end
	return scanLinkDestinationWithBalancedParens(object)
end

function LinkScanner.scanLinkTitle(object): boolean
	if not object:hasNext() then
		return false
	end

	local v
	local result = object:peek()
	if result == 34 then
		v = 34
	elseif result == 39 then
		v = 39
	elseif result == 40 then
		v = 41
	else
		return false
	end
	object:next()

	if not LinkScanner.scanLinkTitleContent(object, v) then
		return false
	end
	if not object:hasNext() then
		return false
	end
	object:next()
	return true
end

function LinkScanner.scanLinkTitleContent(object, p: number): boolean
	while object:hasNext() do
		local result = object:peek()
		if result == 92 then
			object:next()
			if isEscapable(object:peek()) then -- inferred equivalent call
				object:next()
			end
		elseif result == p then
			return true
		elseif p == 41 and result == 40 then
			return false
		else
			object:next()
		end
	end
	return true
end

return LinkScanner