local Package = script.Parent.Parent

local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)
local defineFastFlag = game:DefineFastFlag("DontAssertOnUserIDInCaptureMetadata", false)

return function(data)
	if FFlagEnableCapturesGalleryRetrievalCoreScript and data.CaptureTime ~= nil then
		return {
			userId = 0,
			placeId = data.SourcePlaceId,
			unixTimestamp = data.CaptureTime.UnixTimestampMillis,
		}
	end

	if FFlagUseRbxstorageInGallery and data.type == CaptureType.Video then
		local userId = tonumber(data.userId)
		if not defineFastFlag then
			assert(userId ~= nil, "userId should not be nil")
		end

		return {
			userId = userId or 0,
			placeId = data.placeId,
			unixTimestamp = data.creationTimestamp,
		}
	end

	if FFlagUseRbxstorageInGallery and data.type ~= CaptureType.Screenshot then
		return nil
	end

	local filePath = data.filePath

	local match, match2, match3 = string.match(filePath, "(%d+)_(%d+)_(%d+)%.?%w*$")

	if match == nil or match2 == nil or match3 == nil then
		return nil
	end

	local userId = tonumber(match)
	local placeId = tonumber(match2)
	local unixTimestamp = tonumber(match3)

	if not defineFastFlag then
		assert(userId ~= nil, "userId should not be nil")
	end
	assert(placeId ~= nil, "placeId should not be nil")
	assert(unixTimestamp ~= nil, "unixTimestamp should not be nil")

	return {
		userId = userId or 0,
		placeId = placeId,
		unixTimestamp = unixTimestamp,
	}
end