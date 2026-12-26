local parent = script:FindFirstAncestor("AvatarWorkshop").Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local function createUiStateStore()
	local signal, setLastMeasuredGridWidth = createSignal(0)

	local signal2, fn = createSignal(nil)
	local currentPreviewAnimationRequest

	local signal3, setIsRespawnDialogOpen = createSignal(false)

	return {
		getLastMeasuredGridWidth = signal,
		setLastMeasuredGridWidth = setLastMeasuredGridWidth,
		getPreviewAnimationRequest = signal2,
		setPreviewAnimationRequest = function(p, previewAnimationRequest)
			currentPreviewAnimationRequest = previewAnimationRequest
			fn(p)
		end,
		clearPreviewAnimationRequest = function(p)
			if currentPreviewAnimationRequest == p then
				currentPreviewAnimationRequest = nil
				fn(nil)
			end
		end,
		getIsRespawnDialogOpen = signal3,
		setIsRespawnDialogOpen = setIsRespawnDialogOpen,
	}
end

return createUiStateStore