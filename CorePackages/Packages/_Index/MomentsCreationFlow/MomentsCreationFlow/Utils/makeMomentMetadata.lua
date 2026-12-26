local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local MomentsCommon = require(parent.MomentsCommon)

local function makeMomentMetadata(sound, description: string?, edits)
	return {
		assetTotalDuration = if sound.CaptureType == Enum.CaptureType.Screenshot
			then MomentsCommon.Constants.ScreenshotMusicDuration
			else sound.TimeLength,
		captureType = sound.CaptureType,
		description = description,
		universeId = sound.SourceUniverseId,
		placeId = sound.SourcePlaceId,
		edits = edits,
	}
end

return makeMomentMetadata