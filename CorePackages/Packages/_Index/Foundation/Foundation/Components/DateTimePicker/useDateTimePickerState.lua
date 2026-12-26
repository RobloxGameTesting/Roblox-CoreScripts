local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local DateTimeCalendarViewUtilities = require(script.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeEqualityUtilities = require(script.Parent.Utilities.DateTimeEqualityUtilities)
local DateTimeParsingUtilities = require(script.Parent.Utilities.DateTimeParsingUtilities)
local DateTimePickerProps = require(script.Parent.DateTimePickerProps)
local DateTimeRangeSelectionUtilities = require(script.Parent.Utilities.DateTimeRangeSelectionUtilities)
local DateTimeUtilities = require(script.Parent.DateTimeUtilities)

local DateTimePickerVariant = require(Foundation.Enums.DateTimePickerVariant)

local Types = require(Foundation.Components.Types)
local GuiService = require(Foundation.Utility.Wrappers.Services).GuiService

local function useDateTimePickerState(data)
	local variant = data.variant or DateTimePickerVariant.Single
	local isDual = variant == DateTimePickerVariant.Dual or variant == DateTimePickerVariant.DualWithPresets
	local isDualWithPresets = variant == DateTimePickerVariant.DualWithPresets
	local isSingleWithTime = variant == DateTimePickerVariant.SingleWithTime

	local isOpen, setIsOpen = React.useState(false)
	local ref = React.useRef(nil)

	local dates = React.useMemo(function()
		local defaultDates = data.defaultDates
		if defaultDates == nil then
			return nil
		end
		return DateTimeRangeSelectionUtilities.normalizeDates({
			acceptsDateRange = isDual,
			dates = defaultDates,
		})
	end, { data.defaultDates, isDual })

	local state, setState = React.useState(if dates then DateTimeParsingUtilities.formatInputText({
		dates = dates,
		variant = variant,
	}) else "")

	local ref2 = React.useRef(state)
	ref2.current = state

	local state2, setState2 = React.useState(function()
		return dates
	end)

	local ref3 = React.useRef(state2)
	ref3.current = state2

	local viewAnchorDate, setViewAnchorDate = React.useState(nil)

	local state3, setState3 = React.useState(function()
		return dates
	end)

	local closeDateTimePicker = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local showDateTimePicker = React.useCallback(function()
		setIsOpen(true)
	end, {})

	local onFocusGained = React.useCallback(function()
		if GuiService.ViewportDisplaySize ~= Enum.DisplaySize.Small then
			showDateTimePicker()
		end
	end, { showDateTimePicker, GuiService.ViewportDisplaySize })

	local callback = React.useCallback(function(current, p)
		setState2(current)
		ref3.current = current
		if p and p.asApplied then
			setState3(current)
		end

		if p and p.anchor then
			setViewAnchorDate(p.anchor)
		end
	end, {})

	local function resolvedViewAnchor(state): DateTime -- 2 equivalent calls inferred from this helper
		local anchorDate = DateTimeCalendarViewUtilities.resolveAnchorDate(state, data.referenceDate)
		return DateTime.fromUnixTimestamp(anchorDate.UnixTimestamp)
	end

	local ref4 = React.useRef(nil)

	local updateInputText = React.useCallback(function(text: string)
		setState(text)

		if ref4.current ~= nil then
			local current = ref4.current
			ref4.current = nil
			if text == current then
				return
			end
		end

		local function clearDraftToReference()
			callback({}, {
				anchor = resolvedViewAnchor(nil), -- inferred equivalent call
				asApplied = true,
			})
		end

		if text:match("^%s*$") then
			clearDraftToReference()
			data.onChanged(nil)
			return
		end

		if isDual then
			local dualInputEndpoints, v = DateTimeParsingUtilities.parseDualInputEndpoints(text)
			data.onChanged(dualInputEndpoints, v)

			local inputToDraftDates = DateTimeParsingUtilities.parseInputToDraftDates(text, data.selectableDateRange)
			if inputToDraftDates then
				callback(inputToDraftDates, {
					anchor = inputToDraftDates[1],
					asApplied = true,
				})
			else
				clearDraftToReference()
			end
		else
			local anchor = DateTimeParsingUtilities.parseDateTimeFromText(DateTimeParsingUtilities.trimInputText(text))
			if
				anchor
				and (
					data.selectableDateRange == nil
					or DateTimeUtilities.isDateWithinRange(anchor, data.selectableDateRange)
				)
			then
				callback({ anchor }, {
					anchor = anchor,
					asApplied = true,
				})
			else
				clearDraftToReference()
			end
			data.onChanged(anchor)
		end
	end, { data.onChanged, isDual, isSingleWithTime, data.referenceDate, data.selectableDateRange, callback })

	local onFocusLost = React.useCallback(function(_)
		if not isDual then
			return
		end

		local current = ref2.current
		local dates = DateTimeParsingUtilities.parseInputToDraftDates(current, data.selectableDateRange)
		if not dates then
			return
		end

		local current2 = DateTimeParsingUtilities.formatInputText({
			dates = dates,
			variant = variant,
		})
		if current2 == current then
			return
		end

		local refCurrent = ref3.current
		if
			not (
				refCurrent
				and refCurrent[1]
				and refCurrent[2]
				and DateTimeEqualityUtilities.isSameDay(refCurrent[1], dates[1])
				and DateTimeEqualityUtilities.isSameDay(refCurrent[2], dates[2])
			)
		then
			return
		end

		ref4.current = current2
		setState(current2)
		data.onChanged(dates[1], dates[2])
	end, { isDual, data.onChanged, data.selectableDateRange, variant })

	local onDayActivated = React.useCallback(function(p)
		local rangeEndpoint = DateTimeRangeSelectionUtilities.selectRangeEndpoint(ref3.current, p)
		callback(rangeEndpoint)
	end, { callback })

	local onPresetSelected = React.useCallback(function(p)
		if
			data.selectableDateRange
			and not DateTimeEqualityUtilities.isRangeWithinSelectableRange(p, data.selectableDateRange)
		then
			return
		end

		callback({ p.startDate, p.endDate }, { anchor = p.startDate })
	end, { data.selectableDateRange, callback })

	local onSelectedDatesChanged = React.useCallback(function(list)
		local current = ref3.current
		local v = if current then current[1] else nil
		local v2 = if current then current[2] else nil
		local item = list[1]
		local item2 = list[2]

		if
			current
			and item
			and v
			and v.UnixTimestamp == item.UnixTimestamp
			and (not v2) == not item2
			and (not v2 or not item2 or v2.UnixTimestamp == item2.UnixTimestamp)
		then
			return
		end

		callback(list)
	end, { callback })

	local callback2 = React.useCallback(function()
		callback(state3, { anchor = resolvedViewAnchor(state3) }) -- inferred equivalent call
	end, { state3, data.referenceDate, callback })

	local onCancel = React.useCallback(function()
		callback2()
		closeDateTimePicker()
	end, { callback2, closeDateTimePicker })

	local onReset = React.useCallback(function()
		callback2()
	end, { callback2 })

	local callback3 = React.useCallback(function(anchors)
		local anchor = anchors[1]
		if not anchor then
			return
		end

		callback(anchors, { anchor = anchor })

		if isDual then
			local anchor2 = anchors[2]
			local formattedLocalTime = DateTimeUtilities.formatLocalTime(anchor)
			local formattedLocalTime2 = if anchor2 then DateTimeUtilities.formatLocalTime(anchor2) else ""
			local current = formattedLocalTime .. " - " .. formattedLocalTime2
			ref4.current = current
			setState(current)
			data.onChanged(anchor, anchor2)
		else
			local current = DateTimeUtilities.formatLocalTime(anchor, isSingleWithTime)
			ref4.current = current
			setState(current)
			data.onChanged(anchor)
		end
	end, { data.onChanged, isDual, isSingleWithTime, callback })

	local onApply = React.useCallback(function()
		local current = ref3.current
		if current then
			if isDualWithPresets and (not current[1] or not current[2]) then
				closeDateTimePicker()
				return
			end
			setState3(current)
			callback3(current)
		end
		closeDateTimePicker()
	end, { closeDateTimePicker, callback3, isDualWithPresets })

	local isApplyButtonDisabled = false
	if state2 then
		local entry = state2[1]
		local entry2 = state2[2]
		if isDualWithPresets or isDual then
			isApplyButtonDisabled = entry == nil or entry2 == nil or entry.UnixTimestamp > entry2.UnixTimestamp
		elseif variant == DateTimePickerVariant.Single or isSingleWithTime then
			isApplyButtonDisabled = entry == nil
		end
	elseif isDualWithPresets then
		isApplyButtonDisabled = true
	end

	local isResetButtonDisabled = not isDualWithPresets and not isSingleWithTime
		or DateTimeEqualityUtilities.areDatesEqual(state2, state3)

	return {
		closeDateTimePicker = closeDateTimePicker,
		isOpen = isOpen,
		onFocusGained = onFocusGained,
		onFocusLost = onFocusLost,
		showDateTimePicker = showDateTimePicker,
		textInputRef = ref,
		selectedDates = state2,
		inputText = state,
		updateInputText = updateInputText,
		viewAnchorDate = viewAnchorDate,
		onDayActivated = onDayActivated,
		onPresetSelected = onPresetSelected,
		onSelectedDatesChanged = onSelectedDatesChanged,
		onApply = onApply,
		onCancel = onCancel,
		onReset = onReset,
		isApplyButtonDisabled = isApplyButtonDisabled,
		isResetButtonDisabled = isResetButtonDisabled,
	}
end

return useDateTimePickerState