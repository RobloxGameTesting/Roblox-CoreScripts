local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsTypes = require(parent.MomentsTypes)
local MomentsCommon = require(parent.MomentsCommon)

local GetFFlagMomentsStickerButton = MomentsCommon.Flags.GetFFlagMomentsStickerButton

local _ = {
	PrimaryAsset = "PrimaryAsset",
	Music = "Music",
	Sticker = "Sticker",
}

local function makeRegistrationInfo(p, p2, customTags)
	local edits = p2.edits
	local attributes = {}

	local duration

	if edits and edits.trim then
		table.insert(attributes, {
			AssetId = 0,
			Description = "PrimaryAsset",
			TrimStartTime = edits.trim.startTime,
		})
		duration = edits.trim.endTime - edits.trim.startTime
	else
		table.insert(attributes, {
			AssetId = 0,
			Description = "PrimaryAsset",
			TrimStartTime = 0,
		})
		duration = p2.assetTotalDuration
	end

	if edits and edits.music then
		table.insert(attributes, {
			AssetId = edits.music.assetId,
			Description = "Music",
			TrimStartTime = edits.music.startTime,
		})
	end

	if GetFFlagMomentsStickerButton() and edits and edits.stickerOverlays then
		for _, stickerOverlay in edits.stickerOverlays do
			if stickerOverlay.stickerURI then
				table.insert(attributes, {
					AssetId = 0,
					Description = "Sticker",
					Text = stickerOverlay.stickerURI,
				})
			end
		end
	end

	return {
		attributes = attributes,
		contentType = if p.CaptureType == Enum.CaptureType.Screenshot
			then Enum.RecommendationItemContentType.Static
			else Enum.RecommendationItemContentType.Dynamic,
		customTags = customTags or {},
		duration = duration,
	}
end

return makeRegistrationInfo