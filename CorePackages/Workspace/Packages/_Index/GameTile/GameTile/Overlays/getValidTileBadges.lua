local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local mutedError = require(parent.Loggers).mutedError
local flaggedMutedError = require(parent.Loggers).flaggedMutedError

local GameTileTypes = require(GameTile.GameTileTypes)
local GameTileConstants = require(GameTile.GameTileConstants)
local TileBadgePositionCalculators = GameTileConstants.TileBadgePositionCalculators

local function isValidTileBadgePosition(key): boolean -- 1 equivalent call inferred from this helper
	local flag = TileBadgePositionCalculators[key] ~= nil

	if not flag then
		flaggedMutedError(
			"GameTileOverlayBadgeInvalidPositionError",
			`Unsupported game tile badge position: {key}`
		)
	end

	return flag
end

local function getValidTileBadges(items)
	local validTileBadges = {}
	for k, item in items do
		if isValidTileBadgePosition(k) and #item > 0 then -- inferred equivalent call
			local entry = item[1]

			if entry.tileBadgeType and entry.analyticsId then
				validTileBadges[k] = { item[1] }
			else
				mutedError("Invalid tile badge metadata.")
			end
		end
	end

	return validTileBadges
end

return getValidTileBadges