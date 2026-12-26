local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local BuildAppStorage = require(BuildExperience.Storage.BuildAppStorage)
local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)

local EducationalTooltip = Foundation.EducationalTooltip
local OverlayProvider = Foundation.OverlayProvider
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local FIntUnpublishedPlaytestModeTooltipDisplayLimit = SharedFlags.FIntUnpublishedPlaytestModeTooltipDisplayLimit

local function getCanShow(anchorRef) -- 2 equivalent calls inferred from this helper
	return FIntUnpublishedPlaytestModeTooltipDisplayLimit > 0
		and BuildModeLaunch:hasBuildMode()
		and BuildAppStorage.getUnpublishedPlaytestModeTooltipDisplayCount() < FIntUnpublishedPlaytestModeTooltipDisplayLimit
		and anchorRef ~= nil
		and anchorRef.current ~= nil
end

local function UnpublishedPlaytestModeTooltip(props)
	local localization = useLocalization({
		description = LocalizationStrings.UNPUBLISHED_PLAYTEST_MODE_TOOLTIP_DESCRIPTION,
		title = LocalizationStrings.UNPUBLISHED_PLAYTEST_MODE_TOOLTIP_TITLE,
	})
	local isOpen, setIsOpen = React.useState(getCanShow(props.anchorRef)) -- inferred equivalent call
	local ref = React.useRef(false)

	local callback = React.useCallback(function()
		setIsOpen(false)
	end, {})

	React.useEffect(function()
		setIsOpen(getCanShow(props.anchorRef)) -- inferred equivalent call
	end, { props.anchorRef })

	React.useEffect(function()
		if isOpen and not ref.current then
			ref.current = true
			BuildAppStorage.incrementUnpublishedPlaytestModeTooltipDisplayCount()
		end
	end, { isOpen })

	if not isOpen then
		return nil
	end

	return React.createElement(OverlayProvider, nil, {
		Tooltip = React.createElement(EducationalTooltip, {
			anchorRef = props.anchorRef,
			title = localization.title,
			text = localization.description,
			side = PopoverSide.Bottom,
			align = PopoverAlign.Start,
			isOpen = isOpen,
			onClose = callback,
			onPressedOutside = callback,
			testId = "unpublished-playtest-mode-tooltip",
			Visible = props.isVisible,
		}),
	})
end

return React.memo(UnpublishedPlaytestModeTooltip)