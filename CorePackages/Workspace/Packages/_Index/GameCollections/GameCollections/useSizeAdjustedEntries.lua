local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local function useSizeAdjustedEntries(items, value: number?, value2: number?)
	return React.useMemo(function()
		local result = {}
		local flag = false

		for _, item in items do
			local spanOverride = item.spanOverride
			if spanOverride then
				flag = true
				local colSpan = spanOverride.colSpan or 1
				local rowSpan = spanOverride.rowSpan or 1
				table.insert(
					result,
					Cryo.Dictionary.join(item, {
						sizeOverride = UDim2.new(
							colSpan,
							(value or 0) * (colSpan - 1),
							rowSpan,
							(value2 or 0) * (rowSpan - 1)
						),
					})
				)
			else
				table.insert(result, item)
			end
		end

		if not flag then
			return items
		end

		return result
	end, { items, value, value2 })
end

return useSizeAdjustedEntries