local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local Types = require(MomentsCommon.Types)

local Constants = require(MomentsCommon.Constants)

local function getTagsForMoment(data)
	local tags = {}

	if data.captureType == Enum.CaptureType.Screenshot then
		table.insert(tags, "screenshot")
	elseif data.captureType == Enum.CaptureType.Video then
		table.insert(tags, "video")
	end

	if data.universeId then
		table.insert(tags, Constants.TagPrefix.Universe .. tostring(data.universeId))
	end

	if data.edits then
		if data.edits.trim then
			table.insert(tags, "trim")
		end
		if data.edits.music then
			table.insert(tags, "music")
			if data.edits.music.assetId then
				table.insert(tags, Constants.TagPrefix.Music .. tostring(data.edits.music.assetId))
			end
		end
		if data.edits.textOverlays then
			table.insert(tags, "text_overlay")
		end
	end

	return tags
end

return getTagsForMoment