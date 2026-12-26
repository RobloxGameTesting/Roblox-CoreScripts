local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local tutils = require(parent.tutils)

local function hasCycle(items, dict): boolean
	if dict == nil then
		dict = {}
	end
	assert(dict, "seenNodes must exist")

	for _, item in items do
		if typeof(item) == "table" then
			if dict[item] then
				return true
			end

			dict[item] = true
			if hasCycle(item, dict) then
				return true
			end
		end
	end
	return false
end

local function stringifyValue(items)
	if typeof(items) == "table" then
		if hasCycle(items) then
			return "table-with-cycle"
		end
		return tutils.toString(items)
	end
	return tutils.toString(items)
end

return {
	hasCycle = hasCycle,
	stringifyValue = stringifyValue,
}