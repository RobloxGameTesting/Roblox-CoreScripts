local GameTile = script:FindFirstAncestor("GameTile")

local GameTileTypes = require(GameTile.GameTileTypes)

local function getTileBadgeByPositionConfigFromEntry(data)
	if data.badgePosition and data.badgeAnalyticsId and data.badgeType and (data.badgeText or data.badgeIcon) then
		return {
			[data.badgePosition] = {
				{
					analyticsId = data.badgeAnalyticsId,
					tileBadgeType = data.badgeType,
					text = data.badgeText,
					icons = if data.badgeIcon then { data.badgeIcon } else nil,
					tileBadgeComponentType = data.badgeComponentType,
				},
			},
		}
	end

	return nil
end

return getTileBadgeByPositionConfigFromEntry