local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local Style = require(parent.Style)

local Foundation = require(parent.Foundation)

local memoize = require(parent.AppCommonLib).memoize
local GameTileTypes = require(GameTile.GameTileTypes)

local FFlagLuaAppUnifyPlayButtonTile = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonTile
local FFlagLuaAppUnifyPlayButtonTileIxp = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonTileIxp

local GameTileExperimentation = require(GameTile.GameTileExperimentation)

local function getImageAspectRatio(kind: string): number
	if kind == "Wide" or kind == "Event" then
		return 16 / 9
	end
	return 1
end

local function getInverseImageAspectRatio(kind: string): number -- 1 equivalent call inferred from this helper
	if kind == "Wide" or kind == "Event" then
		return 0.5625
	end
	return 1
end

local function getContainmentSidePadding(p, kind: string, p2)
	if p2 then
		if kind == "Wide" or kind == "Event" then
			return p2.Padding.Medium
		end
		return p2.Size.Size_150
	end

	if kind == "Wide" or kind == "Event" then
		return p.Size.Size_300
	end
	return p.Size.Size_150
end

local getElementSizes = memoize(
	function(p, value: number?, value2: number?, p2, flag: boolean?, value3: number?)
		local isPlayButtonMigrationEnabled
		if FFlagLuaAppUnifyPlayButtonTileIxp then
			isPlayButtonMigrationEnabled = GameTileExperimentation.getIsPlayButtonMigrationEnabled()
		end

		local v

		if p2 and flag then
			v = {
				footerTopPadding = p2.Gap.Medium,
				titleHeight = (value2 or 1) * (p2.Size.Size_500 + (value or 0)),
				paddingAboveMetadata = 0,
				metadataHeight = (value3 or 1) * (p2.Size.Size_500 + (value or 0)),
				footerBottomPadding = p2.Gap.Medium,
				playButtonHeight = if FFlagLuaAppUnifyPlayButtonTile and (not FFlagLuaAppUnifyPlayButtonTileIxp or isPlayButtonMigrationEnabled)
					then p2.Size.Size_1000
					else p2.Size.Size_900,
			}
		else
			v = {
				footerTopPadding = p.Size.Size_300,
				titleHeight = (value2 or 1) * (p.Size.Size_500 + (value or 0)),
				paddingAboveMetadata = 0,
				metadataHeight = (value3 or 1) * (p.Size.Size_500 + (value or 0)),
				footerBottomPadding = p.Size.Size_300,
				playButtonHeight = if FFlagLuaAppUnifyPlayButtonTile and (not FFlagLuaAppUnifyPlayButtonTileIxp or isPlayButtonMigrationEnabled)
					then p.Size.Size_1000
					else p.Size.Size_900,
			}
		end

		return v
	end
)

local function getFooterHeight(
	p,
	flag: boolean?,
	flag2: boolean?,
	flag3: boolean?,
	p2: number?,
	p3: number?,
	p4: number?,
	p5,
	flag4: boolean?,
	p6: number?
) -- 1 equivalent call inferred from this helper
	local elementSizes = getElementSizes(
		p,
		p2,
		p4,
		p5,
		flag4,
		p6
	)

	local footerTopPadding = elementSizes.footerTopPadding
	if not flag3 then
		footerTopPadding += elementSizes.titleHeight
	end
	if not flag2 then
		footerTopPadding += elementSizes.paddingAboveMetadata + elementSizes.metadataHeight
	end
	if flag then
		footerTopPadding += elementSizes.footerBottomPadding
	end
	if p3 then
		footerTopPadding += p3
	end
	return footerTopPadding
end

local function getTileHeight(
	p,
	p2: number,
	p3,
	flag: boolean?,
	flag2: boolean?,
	flag3: boolean?,
	p4: number?,
	p5: number?,
	p6: number?,
	p7: number?,
	p8,
	flag4: boolean?
)
	local inverseImageAspectRatio = getInverseImageAspectRatio(p3) -- inferred equivalent call
	return p2 * inverseImageAspectRatio + getFooterHeight(p, flag, flag2, flag3, p4, p5, p6, p8, flag4, p7) -- inferred equivalent call
end

return {
	getTileHeight = getTileHeight,
	getFooterHeight = getFooterHeight,
	getImageAspectRatio = getImageAspectRatio,
	getInverseImageAspectRatio = getInverseImageAspectRatio,
	getElementSizes = getElementSizes,
	getContainmentSidePadding = getContainmentSidePadding,
}