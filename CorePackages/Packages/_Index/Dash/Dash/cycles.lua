-- 4 of 4 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)
local includes = require(Dash.includes)
local keys = require(Dash.keys)

local sort = table.sort

local function getDefaultCycles()
	return {
		visited = {},
		refs = {},
		nextRef = 1,
		omit = {},
	}
end

local function cycles(input, depth: number?, initialCycles)
	if depth == -1 then
		return initialCycles
	end

	if typeof(input) == "table" then
		local childCycles = initialCycles or getDefaultCycles()

		if childCycles.visited[input] then
			if not childCycles.refs[input] then
				childCycles.refs[input] = childCycles.nextRef
				childCycles.nextRef += 1
			end
			return nil
		end

		childCycles.visited[input] = true

		local inputKeys = keys(input)
		sort(inputKeys, function(left, right): boolean
			if typeof(left) == "number" and typeof(right) == "number" then
				return left < right
			end
			return tostring(left) < tostring(right)
		end)

		for _, key in ipairs(inputKeys) do
			local value = input[key]
			if includes(childCycles.omit, key) then
				continue
			end

			if depth then
				cycles(key, depth - 1, childCycles)
				cycles(value, depth - 1, childCycles)
			else
				cycles(key, nil, childCycles)
				cycles(value, nil, childCycles)
			end
		end

		return childCycles
	end

	return nil
end

return cycles