local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsTypes = require(parent.MomentsTypes)

local Constants = require(MomentsCreation.Constants)

local function makeMomentMetadata(sound, description: string?, edits, p: number?, commentsEnabled: boolean?)
	return {
		assetTotalDuration = if sound.CaptureType == Enum.CaptureType.Screenshot
			then Constants.ScreenshotMusicDuration
			elseif p ~= nil and p > 0 then p
			else sound.TimeLength,
		captureType = sound.CaptureType,
		description = description,
		universeId = sound.SourceUniverseId,
		placeId = sound.SourcePlaceId,
		edits = edits,
		commentsEnabled = commentsEnabled,
	}
end

return makeMomentMetadata