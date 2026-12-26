local GuiService = game:GetService("GuiService")

local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local ReactionSize = require(MomentsCommon.Enums.ReactionSize)
local ReactionType = require(MomentsCommon.Enums.ReactionType)

local dict = {
	[ReactionType.ThumbsUp] = "thumbs-up",
	[ReactionType.Heart] = "heart",
	[ReactionType.LaughJoy] = "laugh-joy",
	[ReactionType.Wow] = "wow",
	[ReactionType.Cry] = "crying",
	[ReactionType.Fire] = "fire",
	[ReactionType.Skull] = "skull",
}

local dict2 = {
	[ReactionSize.XSmall] = "xsmall",
	[ReactionSize.Small] = "small",
	[ReactionSize.Medium] = "medium",
	[ReactionSize.Large] = "large",
}

local dict3 = {
	[ReactionSize.XSmall] = 20,
	[ReactionSize.Small] = 24,
	[ReactionSize.Medium] = 32,
	[ReactionSize.Large] = 48,
}

local defineFastFlag = game:DefineFastFlag("MomentsUpdateReactionIllustrationQuality", false)

local function getScaleSuffix(x: number): string -- 1 equivalent call inferred from this helper
	if x > 2.5 then
		return "@3x"
	elseif x > 1.5 then
		return "@2x"
	end
	return ""
end

local function getAssetKey(key) -- 2 equivalent calls inferred from this helper
	return dict[key]
end

local function getSizeKey(key) -- 1 equivalent call inferred from this helper
	return dict2[key]
end

local function getSizePixels(key)
	return dict3[key]
end

local function getStaticImageUri(p, p2, p3: number?): string?
	local assetKey = getAssetKey(p) -- inferred equivalent call
	local sizeKey = getSizeKey(p2) -- inferred equivalent call
	if assetKey == nil or sizeKey == nil then
		return nil
	end

	local scaleSuffix = if defineFastFlag then getScaleSuffix(p3 or GuiService:GetResolutionScale()) else "" -- inferred equivalent call

	return `rbxasset://textures/ui/Moments/Reactions/{assetKey}-{sizeKey}{scaleSuffix}.png`
end

local function getAnimatedImageUri(p: string): string
	return `rbxasset://textures/ui/Moments/Reactions/Animated/{p}.png`
end

local function getStickerImageUri(p): string?
	local assetKey = getAssetKey(p) -- inferred equivalent call
	if assetKey == nil then
		return nil
	end

	return `rbxasset://textures/ui/Moments/Reactions/{assetKey}-large@3x.png`
end

return {
	getAssetKey = getAssetKey,
	getAnimatedImageUri = getAnimatedImageUri,
	getSizeKey = getSizeKey,
	getSizePixels = getSizePixels,
	getStaticImageUri = getStaticImageUri,
	getStickerImageUri = getStickerImageUri,
}