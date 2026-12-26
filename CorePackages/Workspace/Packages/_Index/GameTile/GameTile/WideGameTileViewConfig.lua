local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local UIBlox = require(parent.UIBlox)

local function getMetadataHeight(p) -- 1 equivalent call inferred from this helper
	return p.Size.Size_500
end

local function getFooterHeight(p) -- 1 equivalent call inferred from this helper
	local size_500 = p.Size.Size_500
	local size_200 = p.Size.Size_200
	local size_100 = p.Size.Size_100
	return size_500 + getMetadataHeight(p) + size_200 + size_100 -- inferred equivalent call
end

local function getTileHeight(p, p2: number)
	return p2 * 0.5625 + getFooterHeight(p) -- inferred equivalent call
end

local function getPlayButtonHeight(p)
	return p.Size.Size_900
end

return {
	getTileHeight = getTileHeight,
	getFooterHeight = getFooterHeight,
	getMetadataHeight = getMetadataHeight,
	getPlayButtonHeight = getPlayButtonHeight,
}