local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local UserInputService = game:GetService("UserInputService")

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Localization = require(parent.Localization)
local React = require(parent.React)
local Responsive = require(parent.Responsive)

local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceModelPickerChipHash = require(BuildExperience.Flags.FFlagBuildExperienceModelPickerChipHash)

local CreatorAgentChat = if FFlagBuildExperienceModelPicker then require(parent.DataHydration.CreatorAgentChat) else nil

local enabled = FFlagBuildExperienceModelPicker and CreatorAgentChat.experimentOverride.isEnabled()
local Signals = if enabled then require(parent.Signals) else nil
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)
local ModelPickerTypes = require(script.Parent.ModelPickerTypes)
local ModelPickerView = require(script.Parent.ModelPickerView)

local function useModelPickerViewModel(props)
	local internalTesting = if enabled then props.internalTesting else nil
	local localization = Localization.Hooks.useLocalization({
		title = LocalizationStrings.MODEL_PICKER_TITLE,
		unavailable = LocalizationStrings.MODEL_PICKER_UNAVAILABLE,
		defaultLabel = LocalizationStrings.MODEL_PICKER_DEFAULT_LABEL,
		defaultDescription = LocalizationStrings.MODEL_PICKER_DEFAULT_DESCRIPTION,
		advancedLabel = LocalizationStrings.MODEL_PICKER_ADVANCED_LABEL,
		advancedDescription = LocalizationStrings.MODEL_PICKER_ADVANCED_DESCRIPTION,
		internalLabel = if internalTesting then LocalizationStrings.MODEL_PICKER_INTERNAL_LABEL else nil,
		internalDescription = if internalTesting then LocalizationStrings.MODEL_PICKER_INTERNAL_DESCRIPTION else nil,
		internalSpecLabel = if internalTesting then LocalizationStrings.MODEL_PICKER_INTERNAL_SPEC_LABEL else nil,
		internalSpecPlaceholder =
			if internalTesting then LocalizationStrings.MODEL_PICKER_INTERNAL_SPEC_PLACEHOLDER else nil,

		internalSpecHint = if internalTesting then LocalizationStrings.MODEL_PICKER_INTERNAL_SPEC_HINT else nil,
	})

	local state, setState = React.useState(nil)
	local isSelected = internalTesting ~= nil and internalTesting.isSelected

	local isDisabled = FFlagBuildExperienceModelPicker and props.isDisabled
	local isOpen = state == "picker" and not isDisabled
	local isSpecOpen = state == "spec" and isSelected and not isDisabled
	if enabled then
		React.useEffect(function()
			if not isOpen then
				return nil
			end
			return Signals.createEffect(function(p)
				CreatorAgentChat.PreviewSpecs.getPreviewSpecsStore(false).getAndFetchPreviewSpecs(p)
			end)
		end, { isOpen })
	end
	if FFlagBuildExperienceModelPicker then
		React.useEffect(function()
			if state ~= nil and (props.isDisabled or state == "spec" and not isSelected) then
				setState(nil)
			end
		end, { state, isSelected, props.isDisabled })
	end
	local onSelect = React.useCallback(function()
		if isOpen and not props.isDisabled and internalTesting then
			internalTesting.onSelect()
		end
	end, { isOpen, props.isDisabled, internalTesting })
	local onOpenSpec = React.useCallback(function()
		if isOpen and isSelected and not props.isDisabled and internalTesting then
			setState("spec")
		end
	end, { isOpen, isSelected, props.isDisabled, internalTesting })
	local onClearSpec = React.useCallback(function()
		if
			isOpen
			and isSelected
			and not props.isDisabled
			and internalTesting
			and internalTesting.previewHash ~= nil
			and internalTesting.previewHash ~= ""
		then
			internalTesting.onSaveSpec(nil, internalTesting.previewSpecName)
		end
	end, { isOpen, isSelected, props.isDisabled, internalTesting })
	local onSaveSpec = React.useCallback(function(p: string?, p2)
		if isSpecOpen and not props.isDisabled and internalTesting then
			internalTesting.onSaveSpec(p, p2)
		end
	end, { isSpecOpen, props.isDisabled, internalTesting })
	local onCloseSpec = React.useCallback(function()
		setState("picker")
	end, {})
	local onOpen = React.useCallback(function()
		if not props.isDisabled then
			if FFlagBuildExperienceModelPicker then
				local focusedTextBox = UserInputService:GetFocusedTextBox()
				if focusedTextBox then
					focusedTextBox:ReleaseFocus()
				end
			end
			setState("picker")
		end
	end, { props.isDisabled })
	local onClose = React.useCallback(function()
		setState(nil)
	end, {})
	local onSelect2 = React.useCallback(function(id: string)
		if not isOpen or props.isDisabled then
			return
		end
		for _, option in props.data.options do
			if option.id == id and option.isAvailable then
				setState(nil)
				props.onSelect(id)
				return
			end
		end
	end, { isOpen, props.isDisabled, props.data, props.onSelect })

	local focusRootRef = useClosableFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
		isOpen = isOpen or isSpecOpen,
		onClose = if isSpecOpen then onCloseSpec else onClose,
	})
	local preferredInput = Responsive.usePreferredInput()

	local options = {}
	for _, option in props.data.options do
		local label = localization.unavailable
		local description
		if option.model == "Default" then
			label = localization.defaultLabel
			description = localization.defaultDescription
		elseif option.model == "Advanced" then
			label = localization.advancedLabel
			description = localization.advancedDescription
		end
		table.insert(options, {
			id = option.id,
			model = option.model,
			isAvailable = option.isAvailable,
			label = label,
			description = description,
		})
	end

	local label = localization.title
	if props.selectedId ~= nil then
		label = localization.unavailable
		for _, option in options do
			if option.id == props.selectedId then
				label = option.label
				break
			end
		end
	end

	if FFlagBuildExperienceModelPickerChipHash and isSelected and internalTesting then
		label = internalTesting.previewHash ~= "" and internalTesting.previewHash or localization.internalLabel
	elseif isSelected then
		label = localization.internalLabel
	end

	return {
		internalTesting = if internalTesting
			then {
				isSelected = isSelected,
				previewHash = internalTesting.previewHash,
				previewSpecName = internalTesting.previewSpecName,
				onSelect = onSelect,
				onSaveSpec = onSaveSpec,
				onOpenSpec = onOpenSpec,
				onClearSpec = onClearSpec,
				label = localization.internalLabel,
				description = localization.internalDescription,
				specLabel = localization.internalSpecLabel,
				placeholder = localization.internalSpecPlaceholder,
				hint = localization.internalSpecHint,
			}
			else nil,

		isSpecOpen = isSpecOpen,
		onCloseSpec = onCloseSpec,
		data = { options = options },
		selectedId = props.selectedId,
		isDisabled = props.isDisabled,
		LayoutOrder = props.LayoutOrder,
		label = label,
		title = localization.title,
		unavailableText = localization.unavailable,
		isOpen = isOpen,
		onOpen = onOpen,
		onClose = onClose,
		onSelect = onSelect2,
		focusRootRef = focusRootRef,
		hasCloseAffordance = preferredInput ~= Responsive.Input.Directional,
	}
end

return useModelPickerViewModel