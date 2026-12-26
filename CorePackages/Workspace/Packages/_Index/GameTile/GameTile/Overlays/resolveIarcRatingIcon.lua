local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local DataHydration = require(parent.DataHydration)

local function toIcon(contentId: string?, aspectRatio: number?, isMinimized: boolean) -- 2 equivalent calls inferred from this helper
	if type(contentId) == "string" and contentId ~= "" and type(aspectRatio) == "number" and aspectRatio > 0 then
		return { contentId = contentId, aspectRatio = aspectRatio, isMinimized = isMinimized }
	end
	return nil
end

local function resolveIarcRatingIcon(data, flag: boolean?)
	if not data or type(data.ageRatingDisplayText) ~= "string" or data.ageRatingDisplayText == "" then
		return nil
	end
	local icon = toIcon(data.ratingFullIconContentId, data.ratingFullIconAspectRatio, false) -- inferred equivalent call
	local icon2 = toIcon(data.ratingMinimizedIconContentId, data.ratingMinimizedIconAspectRatio, true) -- inferred equivalent call

	return if flag then icon2 or icon else icon or icon2
end

return resolveIarcRatingIcon