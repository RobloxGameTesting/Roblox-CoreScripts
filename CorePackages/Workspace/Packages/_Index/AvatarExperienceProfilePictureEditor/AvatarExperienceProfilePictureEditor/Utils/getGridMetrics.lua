local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local UIBlox = require(parent.UIBlox)
local GridMetrics = UIBlox.App.Grid.GridMetrics

local v = {
	minimumItemsPerRow = 4,
	minimumItemWidth = 140,
}

local customMetricsGetter = GridMetrics.makeCustomMetricsGetter(v)

local function getGridMetrics(data)
	local clamped = math.max(0, data.containerWidth - data.horizontalPadding * 2)
	local clamped2 = math.max(0, clamped - data.strokeInset * 2)

	if clamped2 <= 0 then
		return {
			itemsPerRow = v.minimumItemsPerRow,
			itemWidth = data.minTileSize,
		}
	end

	local result = customMetricsGetter(clamped2, data.gap)
	if result.itemWidth < v.minimumItemWidth then
		return {
			itemsPerRow = result.itemsPerRow,
			itemWidth = v.minimumItemWidth,
		}
	end

	return result
end

return getGridMetrics