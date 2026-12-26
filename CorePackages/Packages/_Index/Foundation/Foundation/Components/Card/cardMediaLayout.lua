local Foundation = script:FindFirstAncestor("Foundation")

local CardMediaAspectRatio = require(Foundation.Enums.CardMediaAspectRatio)
local CardMediaPlacement = require(Foundation.Enums.CardMediaPlacement)
local MediaScrimType = require(Foundation.Enums.MediaScrimType)

local Types = require(script.Parent.Types)
local Flags = require(Foundation.Utility.Flags)

local Constants = require(Foundation.Constants)

local Ratio2x1 = CardMediaAspectRatio.Ratio2x1
local Ratio1x1 = CardMediaAspectRatio.Ratio1x1
local LeftToRightHeavy = MediaScrimType.LeftToRightHeavy

local dict = {
	[CardMediaAspectRatio.Ratio1x1] = 1,
	[CardMediaAspectRatio.Ratio5x4] = 1.25,
	[CardMediaAspectRatio.Ratio4x3] = 4 / 3,
	[CardMediaAspectRatio.Ratio3x2] = 1.5,
	[CardMediaAspectRatio.Ratio16x9] = 16 / 9,
	[CardMediaAspectRatio.Ratio2x1] = 2,
}

local function isSidePlacement(placement): boolean -- 2 equivalent calls inferred from this helper
	return placement == CardMediaPlacement.Start or placement == CardMediaPlacement.End
end

local function resolve(image)
	if typeof(image) == "string" then
		return {
			image = image,
			placement = CardMediaPlacement.End,
			width = if Flags.FoundationCardSideMediaAspectRatio then 0 else Constants.CARD_SIDE_MEDIA_DEFAULT_WIDTH,
			aspectRatio = dict[Ratio2x1],
			scrimType = LeftToRightHeavy,
			sideAspectRatio = dict[Ratio1x1],
			hasExplicitWidth = false,
		}
	end

	if typeof(image) ~= "table" then
		return nil
	end

	local placement = image.placement or CardMediaPlacement.End
	local width = if isSidePlacement(placement) then image.width else nil -- inferred equivalent call
	local key
	if placement == CardMediaPlacement.Bottom and image.aspectRatio ~= nil then
		key = image.aspectRatio
	else
		key = Ratio2x1
	end

	local key2
	if image.aspectRatio == CardMediaAspectRatio.Ratio16x9 then
		key2 = CardMediaAspectRatio.Ratio16x9
	else
		key2 = Ratio1x1
	end

	return {
		image = image.image,
		placement = placement,
		width = if width ~= nil then width
			elseif Flags.FoundationCardSideMediaAspectRatio then 0
			else Constants.CARD_SIDE_MEDIA_DEFAULT_WIDTH,
		aspectRatio = dict[key],
		scrimType = if image.scrim and image.scrim.type then image.scrim.type else LeftToRightHeavy,
		sideAspectRatio = dict[key2],
		hasExplicitWidth = width ~= nil,
	}
end

local function getBottomHeight(p, p2: number): number
	if p == nil or p.placement ~= CardMediaPlacement.Bottom then
		return 0
	end

	return math.round(p2 / p.aspectRatio)
end

local function needsMeasuredHeight(p) -- 1 equivalent call inferred from this helper
	return Flags.FoundationCardSideMediaAspectRatio
		and p ~= nil
		and isSidePlacement(p.placement) -- inferred equivalent call
		and not p.hasExplicitWidth
end

local function getSideMediaWidth(p, p2: number, p3: number)
	if not needsMeasuredHeight(p) then -- inferred equivalent call
		return p.width
	end

	return math.round(math.min(p3 * p.sideAspectRatio, p2 * Constants.CARD_SIDE_MEDIA_MAX_WIDTH_SCALE))
end

return {
	resolve = resolve,
	getBottomHeight = getBottomHeight,
	getSideMediaWidth = getSideMediaWidth,
	needsMeasuredHeight = needsMeasuredHeight,
	isSidePlacement = isSidePlacement,
}