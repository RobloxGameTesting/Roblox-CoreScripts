local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FFlagBuildExperienceLocalizeCaptureShowMore = require(BuildExperience.Flags.FFlagBuildExperienceLocalizeCaptureShowMore)

local useLocalization = Localization.Hooks.useLocalization

local function useCaptureSelectionViewModel(p)
	local captures = SignalsReact.useSignalState(p.captureSource.getCaptures)
	local isFinished = SignalsReact.useSignalState(p.captureSource.getIsFinished)
	local selectedCapture, setSelectedCapture = React.useState(nil)

	local localization
	if FFlagBuildExperienceLocalizeCaptureShowMore then
		localization = useLocalization({ showMore = LocalizationStrings.MEDIA_SELECTION_SHOW_MORE })
	end

	local content = React.useMemo(function()
		if selectedCapture ~= nil and typeof(selectedCapture) == "Object" then
			return Content.fromObject(selectedCapture)
		end
		return nil
	end, { selectedCapture })

	local onCaptureSelected = React.useCallback(function(p)
		setSelectedCapture(p)
	end, {})

	local onConfirm = React.useCallback(function()
		if selectedCapture ~= nil then
			p.onCaptureConfirmed(selectedCapture)
		end
	end, { selectedCapture, p.onCaptureConfirmed })

	return {
		captures = captures,
		selectedCapture = selectedCapture,
		previewContent = content,
		isFinished = isFinished,
		onCaptureSelected = onCaptureSelected,
		onConfirm = onConfirm,
		onShowMore = p.captureSource.fetchMore,
		showMoreText = if FFlagBuildExperienceLocalizeCaptureShowMore then localization.showMore else nil,
	}
end

return useCaptureSelectionViewModel