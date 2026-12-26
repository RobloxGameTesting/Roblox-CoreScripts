local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Cryo = require(parent.Cryo)

local function getShowItems(p)
	local list = {}
	local list2 = {}

	for originalIndex, item in ipairs(p.items) do
		if item.isYouTubeVideo then
			table.insert(
				list,
				Cryo.Dictionary.join(item, { originalIndex = originalIndex })
			)
		else
			table.insert(
				list2,
				Cryo.Dictionary.join(item, { originalIndex = originalIndex })
			)
		end
	end

	local joined = Cryo.List.join(list, list2)

	local numberOfThumbnails = p.numberOfThumbnails
	if numberOfThumbnails then
		for i = #joined + 1, numberOfThumbnails do
			joined[i] = {}
		end
	end

	return joined, #list, #list2
end

return getShowItems