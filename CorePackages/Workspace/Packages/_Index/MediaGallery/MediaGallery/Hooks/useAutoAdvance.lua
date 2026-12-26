local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)

local MediaGalleryConstants = require(MediaGallery.MediaGalleryConstants)
local useGuiObjectVisibility = require(MediaGallery.Hooks.useGuiObjectVisibility)

local function useAutoAdvance(data)
	local intervalSeconds = data.intervalSeconds or MediaGalleryConstants.AUTO_ADVANCE_DURATION_SECONDS

	local elapsedTimeBinding, setElapsedTimeBinding = React.useBinding(0)
	local progressBinding, setProgressBinding = React.useBinding(0)

	local resetProgress = React.useCallback(function()
		setElapsedTimeBinding(0)
		setProgressBinding(0)
	end, {})

	local onVideoEnded = React.useCallback(function()
		if not data.enabled then
			return
		end
		data.scrollRight()
	end, { data.enabled, data.scrollRight })

	local callback = React.useCallback(function(x: number)
		local sum = elapsedTimeBinding:getValue() + x

		if sum >= intervalSeconds then
			setElapsedTimeBinding(0)
			setProgressBinding(0)
			data.scrollRight()
		else
			setElapsedTimeBinding(sum)
			setProgressBinding(sum / intervalSeconds)
		end
	end, { elapsedTimeBinding, data.scrollRight, intervalSeconds })

	local v = data.enabled and not data.isMediaGalleryOccluded and not data.isAutoAdvanceTimerSuspended

	useGuiObjectVisibility(data.galleryRef, v, callback, resetProgress)

	return {
		elapsedTimeBinding = elapsedTimeBinding,
		progressBinding = progressBinding,
		resetProgress = resetProgress,
		onVideoEnded = onVideoEnded,
		onVideoProgressChanged = setProgressBinding,
	}
end

return useAutoAdvance