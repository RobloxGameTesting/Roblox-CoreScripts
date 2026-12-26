local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local Foundation = require(parent.Foundation)

local FFlagLuaAppMigrateGameTileFixConsoleMetadataText = require(parent.SharedFlags).FFlagLuaAppMigrateGameTileFixConsoleMetadataText

local function getGameTileMetadataFont(flag: boolean?, p, p2, flag2: boolean?, flag3: boolean?)
	if flag2 and p2 then
		if flag3 or FFlagLuaAppMigrateGameTileFixConsoleMetadataText and flag == false then
			return p2.Typography.BodySmall
		end
		return p2.Typography.BodyMedium
	end

	if flag then
		return p.Typography.BodyLarge
	end
	return p.Typography.CaptionMedium
end

return getGameTileMetadataFont