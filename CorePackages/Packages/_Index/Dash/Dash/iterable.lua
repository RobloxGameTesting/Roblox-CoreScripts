-- 3 of 3 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local function iterable(input)
	local currentIndex = 1
	local inOrderedKeys = true
	local currentKey

	local function iterateFn()
		if inOrderedKeys then
			local value = input[currentIndex]
			if value == nil then
				inOrderedKeys = false
			else
				local index = currentIndex
				currentIndex += 1
				return index, value
			end
		end
		while true do
			currentKey = next(input, currentKey)

			if
				typeof(currentKey) ~= "number"
				or not (currentKey > 0)
				or not (currentKey < currentIndex)
				or currentKey % 1 ~= 0
			then
				if currentKey == nil then
					return nil
				end
				return currentKey, input[currentKey]
			end
		end
	end
	return iterateFn
end

return iterable