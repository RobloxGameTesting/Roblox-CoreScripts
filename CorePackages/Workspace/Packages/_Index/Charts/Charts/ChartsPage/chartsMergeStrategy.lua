local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiChartsRequestPlaceholders = SharedFlags.FFlagSduiChartsRequestPlaceholders

local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local function hasAnyOverlap(list, items): boolean
	if list == nil or #list == 0 then
		return false
	end

	local set = {}
	for _, item in list do
		set[item] = true
	end

	for _, item in items do
		if set[item] then
			return true
		end
	end

	return false
end

local function chartsMergeStrategy(list, items, list2)
	if FFlagSduiChartsRequestPlaceholders and #list == 1 and list[1] == "entry_order" then
		return hasAnyOverlap(list2, items) and "replace" or "append"
	end
	return nil
end

return chartsMergeStrategy