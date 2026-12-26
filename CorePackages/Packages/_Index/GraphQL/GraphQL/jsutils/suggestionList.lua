-- 5 of 6 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object

local naturalCompare = require(script.Parent.naturalCompare).naturalCompare

local LexicalDistance = {}

local function suggestionList(input: string, options)
	local optionsByDistance = {}
	local lexicalDistance = LexicalDistance.new(input)

	local threshold = math.floor(input:len() * 0.4) + 1
	for i = 1, #options do
		local option = options[i]
		local distance = lexicalDistance:measure(option, threshold)
		if distance ~= nil then
			optionsByDistance[option] = distance
		end
	end

	local keys = Object.keys(optionsByDistance)

	table.sort(keys, function(a, b): boolean
		local distanceDiff = optionsByDistance[a] - optionsByDistance[b]
		if distanceDiff ~= 0 then
			return distanceDiff < 0
		end
		return naturalCompare(a, b) < 0
	end)

	return keys
end

local stringToArray

LexicalDistance.__index = LexicalDistance

function LexicalDistance.new(input: string)
	local self = (setmetatable({}, LexicalDistance))
	self._input = input
	self._inputLowerCase = input:lower()
	self._inputArray = stringToArray(self._inputLowerCase)

	local inputLength = input:len()
	self._rows = {
		table.create(inputLength + 1, 0),
		table.create(inputLength + 1, 0),
		table.create(inputLength + 1, 0),
	}
	return self
end

function LexicalDistance:measure(option: string, threshold: number)
	if self._input == option then
		return 0
	end

	local optionLowerCase = option:lower()

	if self._inputLowerCase == optionLowerCase then
		return 1
	end

	local a = stringToArray(optionLowerCase)
	local b = self._inputArray

	if #a < #b then
		b, a = a, b
	end

	local aLength = #a
	local bLength = #b

	if threshold < aLength - bLength then
		return nil
	end

	local rows = self._rows
	for j = 0, bLength do
		rows[1][j + 1] = j
	end

	for i = 1, aLength do
		local upRow = rows[(i - 1) % 3 + 1]
		local currentRow = rows[i % 3 + 1]

		currentRow[1] = i
		local smallestCell = i
		for j = 1, bLength do
			local cost = if a[i] == b[j] then 0 else 1

			local currentCell = math.min(
				upRow[j + 1] + 1,
				currentRow[j] + 1,
				upRow[j] + cost
			)

			if i > 1 and j > 1 and a[i] == b[j - 1] and a[i - 1] == b[j] then
				local doubleDiagonalCell = rows[(i - 2) % 3 + 1][j - 1]
				currentCell = math.min(currentCell, doubleDiagonalCell + 1)
			end

			if currentCell < smallestCell then
				smallestCell = currentCell
			end

			currentRow[j + 1] = currentCell
		end

		if smallestCell > threshold then
			return nil
		end
	end

	local distance = rows[aLength % 3 + 1][bLength + 1]
	if distance <= threshold then
		return distance
	end

	return nil
end

function stringToArray(str: string)
	local strLength = str:len()
	local array = {}
	for i = 1, strLength do
		array[i] = str:byte(i)
	end
	return array
end

return { suggestionList = suggestionList }