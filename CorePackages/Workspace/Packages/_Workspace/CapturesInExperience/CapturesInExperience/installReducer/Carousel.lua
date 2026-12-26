local Package = script.Parent.Parent
local parent = Package.Parent

local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)

local CapturesRetrieved = require(Package.Actions.CapturesRetrieved)
local CaptureType = require(Package.Enums.CaptureType)
local CarouselClosed = require(Package.Actions.CarouselClosed)
local CarouselIndexSelected = require(Package.Actions.CarouselIndexSelected)
local CarouselOpened = require(Package.Actions.CarouselOpened)
local DeleteWarningModalClosed = require(Package.Actions.DeleteWarningModalClosed)
local DeleteWarningModalOpened = require(Package.Actions.DeleteWarningModalOpened)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local v = {
	IsOpen = false,
	IsDeleteWarningModalOpen = false,
	SelectedCaptureIndex = 0,
}

local function findNewSelectedCaptureIndex(captures, selectedCaptureIndex: number, selectedCapture)
	if
		not FFlagUseRbxstorageInGallery
		and captures[selectedCaptureIndex] ~= nil
		and captures[selectedCaptureIndex].filePath == selectedCapture.filePath
		and not FFlagEnableCapturesGalleryRetrievalCoreScript
	then
		return selectedCaptureIndex
	end

	return Cryo.List.findWhere(captures, function(capture): boolean
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			return tostring(capture.CaptureTime.UnixTimestampMillis) == tostring(selectedCapture.CaptureTime.UnixTimestampMillis)
		end
		if
			FFlagUseRbxstorageInGallery
			and capture.type == CaptureType.Video
			and selectedCapture.type == CaptureType.Video
		then
			return capture.thumbnailKey == selectedCapture.thumbnailKey
		end
		if
			FFlagUseRbxstorageInGallery
			and capture.type == CaptureType.Screenshot
			and selectedCapture.type == CaptureType.Screenshot
		then
			return capture.filePath == selectedCapture.filePath
		elseif not FFlagUseRbxstorageInGallery then
			return capture.filePath == selectedCapture.filePath
		end
		return false
	end)
end

return Rodux.createReducer(v, {
	[CapturesRetrieved.name] = function(p, p2)
		if p.IsOpen == false then
			return p
		end

		if #p2.captures == 0 then
			return Cryo.Dictionary.join(p, {
				IsOpen = false,
				SelectedCaptureIndex = 0,
			})
		end

		if p2.selectedCapture == nil then
			local len = #p2.captures
			return Cryo.Dictionary.join(p, {
				SelectedCaptureIndex = math.min(p.SelectedCaptureIndex, len),
			})
		end

		assert(p2.selectedCapture ~= nil, "CapturesRetrieved selectedCapture should not be nil")
		local selectedCapture = p2.selectedCapture

		local newSelectedCaptureIndex = findNewSelectedCaptureIndex(
			p2.captures,
			p.SelectedCaptureIndex,
			selectedCapture
		)

		if newSelectedCaptureIndex == p.SelectedCaptureIndex then
			return p
		end

		if newSelectedCaptureIndex ~= nil then
			return Cryo.Dictionary.join(p, { SelectedCaptureIndex = newSelectedCaptureIndex })
		end

		local max = #p2.captures
		return Cryo.Dictionary.join(p, {
			SelectedCaptureIndex = math.clamp(p.SelectedCaptureIndex - 1, 1, max),
		})
	end,

	[CarouselClosed.name] = function(p, _)
		return Cryo.Dictionary.join(p, { IsOpen = false, SelectedCaptureIndex = 0 })
	end,

	[CarouselIndexSelected.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { SelectedCaptureIndex = p2.index })
	end,

	[CarouselOpened.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			IsOpen = true,
			SelectedCaptureIndex = p2.index,
		})
	end,

	[DeleteWarningModalClosed.name] = function(p, _)
		return Cryo.Dictionary.join(p, { IsDeleteWarningModalOpen = false })
	end,

	[DeleteWarningModalOpened.name] = function(p, _)
		return Cryo.Dictionary.join(p, { IsDeleteWarningModalOpen = true })
	end,
})