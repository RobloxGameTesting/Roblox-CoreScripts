local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Icon = BuilderIcons.Icon

local DateTimePickerCalendarContent = require(script.Parent.DateTimePickerCalendarContent)
local DateTimePickerPanel = require(script.Parent.DateTimePickerPanel)
local DateTimePickerProps = require(script.Parent.DateTimePickerProps)

local useDateTimePickerState = require(script.Parent.useDateTimePickerState)

local DateTimePickerVariant = require(Foundation.Enums.DateTimePickerVariant)

local InputSize = require(Foundation.Enums.InputSize)
local Popover = require(Foundation.Components.Popover)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local TextInput = require(Foundation.Components.TextInput)
local Translator = require(Foundation.Utility.Localization.Translator)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	variant = DateTimePickerVariant.Single,
	testId = "--foundation-date-time-picker",
}

local function DateTimePickerBeta(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local variant = result.variant or DateTimePickerVariant.Single
	local isDualWithPresets = variant == DateTimePickerVariant.DualWithPresets
	local isSingleWithTime = variant == DateTimePickerVariant.SingleWithTime
	local v2 = isDualWithPresets or isSingleWithTime

	local dateTimePickerState = useDateTimePickerState(result)

	return React.createElement(Popover.Root, {
		isOpen = dateTimePickerState.isOpen,
		testId = result.testId,
	}, {
		DateInput = React.createElement(
			TextInput,
			withCommonProps(result, {
				hasError = result.hasError,
				hint = result.hint,
				iconTrailing = {
					name = Icon.Calendar,
					onActivated = dateTimePickerState.showDateTimePicker,
				},
				isDisabled = result.isDisabled,
				isRequired = result.isRequired,
				key = "date-input",
				label = result.label,
				onChanged = dateTimePickerState.updateInputText,
				onFocusGained = dateTimePickerState.onFocusGained,
				onFocusLost = dateTimePickerState.onFocusLost,
				placeholder = result.placeholder or Translator:FormatByKey("CommonUI.Controls.Label.SelectDate"),
				ref = dateTimePickerState.textInputRef,
				selectableDateRange = result.selectableDateRange,
				size = InputSize.Medium,
				testId = `{result.testId}--text-input`,
				text = dateTimePickerState.inputText,
				width = result.width,
			})
		),
		Anchor = React.createElement(Popover.Anchor, {
			anchorRef = dateTimePickerState.textInputRef,
		}),
		PopoverContent = React.createElement(Popover.Content, {
			align = PopoverAlign.Start,
			hasArrow = false,
			onPressedOutside = dateTimePickerState.closeDateTimePicker,
			selection = result.selection,
			selectionGroup = result.selectionGroup,
			side = {
				offset = tokens.Stroke.Standard + tokens.Padding.Small,
				position = PopoverSide.Bottom,
			},
		}, dateTimePickerState.isOpen and React.createElement(
			DateTimePickerPanel,
			{
				isApplyButtonDisabled = dateTimePickerState.isApplyButtonDisabled,
				isResetButtonDisabled = dateTimePickerState.isResetButtonDisabled,
				isSectioned = v2,
				onApply = dateTimePickerState.onApply,
				onCancel = dateTimePickerState.onCancel,
				onReset = if v2 then dateTimePickerState.onReset else nil,
				sectionedLayout = isDualWithPresets and "dual" or isSingleWithTime and "singleWithTime" or nil,
				showReset = v2,
				testId = result.testId,
			},
			React.createElement(DateTimePickerCalendarContent, {
				onDayActivated = dateTimePickerState.onDayActivated,
				onPresetSelected = dateTimePickerState.onPresetSelected,
				onSelectedDatesChanged = dateTimePickerState.onSelectedDatesChanged,
				referenceDate = result.referenceDate,
				selectableDateRange = result.selectableDateRange,
				selectedDates = dateTimePickerState.selectedDates,
				testId = result.testId,
				variant = variant,
				viewAnchorDate = dateTimePickerState.viewAnchorDate,
			})
		)),
	})
end

return React.memo(DateTimePickerBeta)