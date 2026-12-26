local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent
local LocalizationService = game:GetService("LocalizationService")

local Cryo = require(parent.Cryo)
local Roact = require(parent.Roact)
local React = require(parent.React)
local fitChildren = require(parent.AuthCommon).Components.FitChildren
local ArgCheck = require(parent.ArgCheck)
local TimeUnit = require(parent.Time).TimeUnit
local DateTime = require(parent.Time).DateTime
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local UIBlox = require(parent.UIBlox)
local withStyle = UIBlox.Style.withStyle
local withLocalization = require(parent.Localization).withLocalization

local scrollingPicker = require(parent.AuthCommon).Components.ScrollingPicker
local DateHelper = require(parent.Time).DateHelper

local GetFFlagSignUpBirthdayRefactorNestedDefinition = require(parent.SharedFlags).GetFFlagSignUpBirthdayRefactorNestedDefinition

local GetFFlagSignUpBirthdayPickerRequireManualSelection = require(parent.SharedFlags).GetFFlagSignUpBirthdayPickerRequireManualSelection

local _ = {
	Default = "Default",
	Emphasized = "Emphasized",
	Muted = "Muted",
}

local list = {}
for i = 1, 31 do
	table.insert(list, i)
end

local confirms = {
	[Enum.KeyCode.ButtonA] = FocusNavigationEventNameEnum.Confirm,
	[Enum.KeyCode.Return] = FocusNavigationEventNameEnum.Confirm,
}

local ReasonDateInvalid = DateHelper.ReasonDateInvalid
local MonthsLocalizationKeys = DateHelper.MonthsLocalizationKeys
local DateTypeOrder = DateHelper.DateTypeOrder

local function renderWheelContainer(children, shouldExpandTapTarget, focusNavigationRef)
	return Roact.createElement("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 200),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ClipsDescendants = not shouldExpandTapTarget,
		[Roact.Ref] = focusNavigationRef,
	}, children)
end

local function buildEntries(p, fFlagSignUpBirthdayPickerRequireManualSelection: boolean, p2: string) -- 3 equivalent calls inferred from this helper
	if fFlagSignUpBirthdayPickerRequireManualSelection then
		return Cryo.List.join({ p2 }, p)
	end
	return p
end

local BirthdayPicker = Roact.PureComponent:extend("BirthdayPicker")

BirthdayPicker.defaultProps = {
	minAgeAllowed = 0,
	maxAgeAllowed = 99,
	NextSelectionUp = nil,
	NextSelectionDown = nil,
	skipUpdateOnMount = false,
	shouldExpandTapTarget = false,
	tapTargetExpansionSize = 0,
	requireManualSelection = false,
	placeholderTextMonth = "----",
	placeholderTextDay = "--",
	placeholderTextYear = "----",
}

local function useFocusNavigationBindings(p)
	local eventMap = ReactFocusNavigation.useEventMap(confirms, p)
	local result = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.Confirm] = {
				handler = InputHandlers.onRelease(function() end),
			},
		}
	end, {})
	return ReactFocusNavigation.useEventHandlerMap(result, eventMap)
end

function BirthdayPicker:init()
	self.isMounted = false

	local values = DateTime.now():GetValues()

	self.currentDate = {
		[TimeUnit.Months] = ArgCheck.isNonNegativeNumber(values.Month, "current month in BirthdayPicker"),
		[TimeUnit.Days] = ArgCheck.isNonNegativeNumber(values.Day, "current day in BirthdayPicker"),
		[TimeUnit.Years] = ArgCheck.isNonNegativeNumber(values.Year, "current year in BirthdayPicker"),
	}

	local entry = self.currentDate[TimeUnit.Years]
	local minAgeAllowed = self.props.minAgeAllowed
	local maxAgeAllowed = self.props.maxAgeAllowed

	local minYear = entry - maxAgeAllowed
	local maxYear = entry - minAgeAllowed

	local fFlagSignUpBirthdayPickerRequireManualSelection = self.props.requireManualSelection
		and GetFFlagSignUpBirthdayPickerRequireManualSelection()

	self.dummyYears = {}
	if fFlagSignUpBirthdayPickerRequireManualSelection then
		for i = maxYear, minYear, -1 do
			table.insert(self.dummyYears, i)
		end
	else
		for i = minYear, maxYear do
			table.insert(self.dummyYears, i)
		end
	end

	self.minYear = minYear
	self.maxYear = maxYear

	self.placeholderOffset = if fFlagSignUpBirthdayPickerRequireManualSelection then 1 else 0

	local initialMonth = self.props.initialMonth
	local initialDay = self.props.initialDay
	local initialYear = self.props.initialYear

	local flag = not fFlagSignUpBirthdayPickerRequireManualSelection
		or initialMonth ~= nil and initialDay ~= nil and initialYear ~= nil

	local v = if fFlagSignUpBirthdayPickerRequireManualSelection then 2 else #self.dummyYears + -1

	local v2 = if flag then 1 + self.placeholderOffset else 1
	local v3 = if flag then 1 + self.placeholderOffset else 1
	local v4 = if flag then v + self.placeholderOffset else 1

	local selectedMonthIndex = if initialMonth then initialMonth + self.placeholderOffset else nil
	local selectedDayIndex = if initialDay then initialDay + self.placeholderOffset else nil
	local selectedYearIndex
	if initialYear then
		local clampedInitialYear = math.clamp(initialYear, minYear, maxYear)

		local v5
		if fFlagSignUpBirthdayPickerRequireManualSelection then
			v5 = maxYear - clampedInitialYear + 1
		else
			v5 = clampedInitialYear - minYear + 1
		end
		selectedYearIndex = v5 + self.placeholderOffset
	end

	self.state = {
		selectedMonthIndex = selectedMonthIndex or v2,
		selectedDayIndex = selectedDayIndex or v3,
		selectedYearIndex = selectedYearIndex or v4,
		continueButtonEnabled = flag,
		hasUserPickedMonth = flag,
		hasUserPickedDay = flag,
		hasUserPickedYear = flag,
	}

	self.datePickerRef = Roact.createRef()
	self.defaultRef = Roact.createRef()

	self.shouldExpandTapTarget = self.props.shouldExpandTapTarget
	self.tapTargetExpansionSize = self.props.tapTargetExpansionSize

	function self.renderEntryTextfunction(text, kind: string)
		return withStyle(function(p)
			local font = p.Font.Body.Font
			local textSize = p.Font.BaseSize * p.Font.Body.RelativeSize
			local color = p.Theme.TextDefault.Color
			local transparency = p.Theme.TextDefault.Transparency

			if kind == "Muted" then
				color = p.Theme.TextMuted.Color
				transparency = p.Theme.TextMuted.Transparency
			elseif kind == "Emphasized" then
				font = p.Font.Header1.Font
				textSize = p.Font.BaseSize * p.Font.Header1.RelativeSize
				color = p.Theme.TextEmphasis.Color
				transparency = p.Theme.TextEmphasis.Transparency
			end

			return Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = tostring(text),
				Font = font,
				TextSize = textSize,
				TextColor3 = color,
				TextTransparency = transparency,
			})
		end)
	end

	function self.renderWheelContainerFunction(children)
		return Roact.createElement("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 200),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			ClipsDescendants = not self.shouldExpandTapTarget,
			[Roact.Ref] = self.props.focusNavigationRef,
		}, children)
	end

	if GetFFlagSignUpBirthdayRefactorNestedDefinition() then
		function self.renderWheelContainerFunction(children)
			return renderWheelContainer(children, self.shouldExpandTapTarget, self.props.focusNavigationRef)
		end
	end

	local function makeChangeHandler(a: string, b: string) -- 3 equivalent calls inferred from this helper
		return function(p, flag)
			local flag2 = self.state[a] ~= p

			local v = flag and not self.state[b] and self.placeholderOffset < p

			if not flag2 and not v then
				return
			end

			spawn(function()
				if not self.isMounted then
					return
				end
				local state = {}
				if self.state[a] ~= p then
					state[a] = p
				end
				if flag and not self.state[b] and p > self.placeholderOffset then
					state[b] = true
				end
				if next(state) ~= nil then
					self:setState(state)
				end
			end)
		end
	end

	self.onSelectedIndexChangedForMonth = makeChangeHandler("selectedMonthIndex", "hasUserPickedMonth") -- inferred equivalent call
	self.onSelectedIndexChangedForDay = makeChangeHandler("selectedDayIndex", "hasUserPickedDay") -- inferred equivalent call
	self.onSelectedIndexChangedForYear = makeChangeHandler("selectedYearIndex", "hasUserPickedYear") -- inferred equivalent call

	function self.onActivated(_)
		if self.props.focusedGuiObject and self.datePickerRef and self.defaultRef.current then
			self.props.focusGuiObject(self.defaultRef.current, true)
		end
	end

	function self.onEntryActivated()
		if self.props.focusedGuiObject and self.datePickerRef and self.datePickerRef.current then
			self.props.focusGuiObject(self.datePickerRef.current, true)
		end
	end
end

function BirthdayPicker:getActualIndex(key: string, key2: string, len: number)
	if not self.state[key] then
		return nil
	end
	local difference = self.state[key2] - self.placeholderOffset
	if difference < 1 or difference > len then
		return nil
	end
	return difference
end

function BirthdayPicker:getActualMonth()
	return self:getActualIndex("hasUserPickedMonth", "selectedMonthIndex", #MonthsLocalizationKeys)
end

function BirthdayPicker:getActualDay()
	return self:getActualIndex("hasUserPickedDay", "selectedDayIndex", #list)
end

function BirthdayPicker:getActualYear()
	local actualIndex = self:getActualIndex("hasUserPickedYear", "selectedYearIndex", #self.dummyYears)
	return if actualIndex then self.dummyYears[actualIndex] else nil
end

function BirthdayPicker:didMount()
	local updateBirthday = self.props.updateBirthday

	if updateBirthday and not self.props.skipUpdateOnMount then
		updateBirthday(self:getActualMonth(), self:getActualDay(), self:getActualYear())
	end

	if self.props.focusedGuiObject and self.datePickerRef and self.datePickerRef.current then
		self.props.focusGuiObject(self.datePickerRef.current, true)
	end

	self.isMounted = true
end

function BirthdayPicker:willUnmount()
	self.isMounted = false
end

function BirthdayPicker:updatePickerState()
	local actualMonth = self:getActualMonth()
	local actualDay = self:getActualDay()
	local actualYear = self:getActualYear()
	local flag = actualMonth ~= nil and actualDay ~= nil and actualYear ~= nil

	local flag2 = false
	local sum
	local validDate = false

	if flag then
		local v
		validDate, v = DateHelper:isValidDate(actualMonth, actualDay, actualYear)
		if not validDate and v == ReasonDateInvalid.IsInvalidDayOfMonth then
			flag2 = true
			local lastDayOfTheMonthInYear = DateHelper:getLastDayOfTheMonthInYear(actualMonth, actualYear)
			sum = lastDayOfTheMonthInYear + self.placeholderOffset
		end
	end

	spawn(function()
		if self.isMounted then
			self:setState({
				selectedDayIndex = flag2 and sum or nil,
				continueButtonEnabled = flag and validDate,
			})
		end
	end)
end

function BirthdayPicker:didUpdate()
	local updateBirthday = self.props.updateBirthday
	local actualMonth = self:getActualMonth()
	local actualDay = self:getActualDay()
	local actualYear = self:getActualYear()
	local continueButtonEnabled = self.state.continueButtonEnabled

	local validDate = false
	local v

	if actualMonth ~= nil and actualDay ~= nil and actualYear ~= nil then
		validDate, v = DateHelper:isValidDate(actualMonth, actualDay, actualYear)
	end

	local isIsInvalidDayOfMonth = not validDate and v == ReasonDateInvalid.IsInvalidDayOfMonth
	if validDate ~= continueButtonEnabled or isIsInvalidDayOfMonth then
		self:updatePickerState()
	end

	if updateBirthday then
		updateBirthday(actualMonth, actualDay, actualYear)
	end
end

function BirthdayPicker:render()
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local layoutOrders = DateTypeOrder[robloxLocaleId]

	local flag = not self.shouldExpandTapTarget or self.tapTargetExpansionSize <= 0

	local layoutOrder = self.props.layoutOrder

	local fFlagSignUpBirthdayPickerRequireManualSelection = self.props.requireManualSelection
		and GetFFlagSignUpBirthdayPickerRequireManualSelection()
	local placeholderTextMonth = self.props.placeholderTextMonth
	local placeholderTextDay = self.props.placeholderTextDay
	local placeholderTextYear = self.props.placeholderTextYear

	local entries = buildEntries( -- inferred equivalent call
		MonthsLocalizationKeys,
		fFlagSignUpBirthdayPickerRequireManualSelection,
		placeholderTextMonth
	)
	local entries2 = buildEntries(list, fFlagSignUpBirthdayPickerRequireManualSelection, placeholderTextDay) -- inferred equivalent call
	local entries3 = buildEntries(self.dummyYears, fFlagSignUpBirthdayPickerRequireManualSelection, placeholderTextYear) -- inferred equivalent call

	local selectedMonthIndex = self.state.selectedMonthIndex
	local selectedDayIndex = self.state.selectedDayIndex
	local selectedYearIndex = self.state.selectedYearIndex

	local minTargetIndex =
		if fFlagSignUpBirthdayPickerRequireManualSelection and self.state.hasUserPickedMonth then 2 else 1
	local minTargetIndex2 =
		if fFlagSignUpBirthdayPickerRequireManualSelection and self.state.hasUserPickedDay then 2 else 1
	local minTargetIndex3 =
		if fFlagSignUpBirthdayPickerRequireManualSelection and self.state.hasUserPickedYear then 2 else 1

	local actualMonth = self:getActualMonth()
	local actualYear = self:getActualYear()
	local hasUserPickedMonth = self.state.hasUserPickedMonth
	local hasUserPickedDay = self.state.hasUserPickedDay
	local hasUserPickedYear = self.state.hasUserPickedYear

	return withStyle(function(_)
		return withLocalization({ continueText = "Authentication.SignUp.Label.Continue" })(function(_)
			return Roact.createElement(fitChildren.FitFrame, {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, 0, 0, 0),
				fitAxis = fitChildren.FitAxis.Height,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, {
				ListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 14),
				}),
				DatePickerWrap = Roact.createElement(fitChildren.FitFrame, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 0),
					fitAxis = fitChildren.FitAxis.Height,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
				}, {
					CenterFrame = Roact.createElement("ImageLabel", {
						Size = UDim2.new(1, 0, 0, 50),
						Image = "rbxasset://textures/ui/LuaApp/graphic/Auth/DatePickerDivider.png",
						BackgroundTransparency = 1,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(2, 2, 4, 4),
						Position = UDim2.new(0, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0, 0.5),
						ZIndex = 2,
					}),
					DatePicker = Roact.createElement(fitChildren.FitTextButton, {
						Size = UDim2.new(1, 0, 0, 0),
						fitAxis = fitChildren.FitAxis.Height,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						Selectable = true,
						NextSelectionUp = self.props.NextSelectionUp,
						NextSelectionDown = self.props.NextSelectionDown,
						NextSelectionLeft = self.datePickerRef.current,
						NextSelectionRight = self.datePickerRef.current,
						Text = "",
						[Roact.Ref] = self.datePickerRef,
						[Roact.Event.Activated] = self.onActivated,
					}, {
						ListLayout = Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						WheelContainer = self.renderWheelContainerFunction({
							ListLayout = Roact.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
								VerticalAlignment = if flag then Enum.VerticalAlignment.Center else nil,
							}),

							Padding = Roact.createElement("UIPadding", {
								PaddingLeft = UDim.new(0, 5),
								PaddingRight = UDim.new(0, 5),
								PaddingTop = UDim.new(0, 5),
								PaddingBottom = UDim.new(0, 5),
							}),
							MonthWheel = Roact.createElement(scrollingPicker, {
								layoutOrder = layoutOrders[TimeUnit.Months],
								size = UDim2.new(0.45, 0, 0, 200),
								renderEntry = function(monthText)
									if monthText == placeholderTextMonth then
										if hasUserPickedMonth then
											return self.renderEntryTextfunction("", "Default")
										end
										return self.renderEntryTextfunction(placeholderTextMonth, "Muted")
									end
									return withStyle(function(_)
										return withLocalization({ monthText = monthText })(function(p)
											local entry = entries[selectedMonthIndex]

											local text = "Default"

											if monthText == entry and hasUserPickedMonth then
												text = "Emphasized"
											end

											return self.renderEntryTextfunction(
												p.monthText,
												text
											)
										end)
									end)
								end,
								getEntryWrapperProps = function(p)
									local entry = entries[selectedMonthIndex]
									return {
										[Roact.Ref] = if p == entry then self.defaultRef else nil,
									}
								end,
								entries = entries,
								entrySizeOnScrollingAxis = 50,
								onSelectedIndexChanged = self.onSelectedIndexChangedForMonth,
								parentSpecifiedTarget = selectedMonthIndex,
								minTargetIndex = minTargetIndex,
								onEntryActivated = self.onEntryActivated,
								shouldExpandTapTarget = self.shouldExpandTapTarget,
								tapTargetExpansionSize = self.tapTargetExpansionSize,
							}),
							DayWheel = Roact.createElement(scrollingPicker, {
								layoutOrder = layoutOrders[TimeUnit.Days],
								size = UDim2.new(0.2, 0, 0, 200),
								renderEntry = function(value)
									if type(value) ~= "number" then
										if hasUserPickedDay then
											return self.renderEntryTextfunction("", "Default")
										end
										return self.renderEntryTextfunction(placeholderTextDay, "Muted")
									end
									return withLocalization({
										dayAffix = DateHelper.DayAffixLocalizationKey,
									})(function(p)
										local entry = entries2[selectedDayIndex]
										local flag = value == entry
										local formattedDayString = DateHelper:GetFormattedDayString(
											value,
											p.dayAffix,
											robloxLocaleId
										)

										local text = "Default"

										if
											actualMonth
											and actualYear
											and DateHelper:isInvalidDayOfTheMonth(actualMonth, value, actualYear)
										then
											text = "Muted"
										elseif flag and hasUserPickedDay then
											text = "Emphasized"
										end

										return self.renderEntryTextfunction(formattedDayString, text)
									end)
								end,
								entries = entries2,
								entrySizeOnScrollingAxis = 50,
								onSelectedIndexChanged = self.onSelectedIndexChangedForDay,
								parentSpecifiedTarget = selectedDayIndex,
								minTargetIndex = minTargetIndex2,
								onEntryActivated = self.onEntryActivated,
								shouldExpandTapTarget = self.shouldExpandTapTarget,
								tapTargetExpansionSize = self.tapTargetExpansionSize,
							}),
							YearWheel = Roact.createElement(scrollingPicker, {
								layoutOrder = layoutOrders[TimeUnit.Years],
								size = UDim2.new(0.35, 0, 0, 200),
								renderEntry = function(value)
									if type(value) ~= "number" then
										if hasUserPickedYear then
											return self.renderEntryTextfunction("", "Default")
										end
										return self.renderEntryTextfunction(placeholderTextYear, "Muted")
									end
									return withLocalization({
										yearAffix = DateHelper.YearAffixLocalizationKey,
									})(function(p)
										local entry = entries3[selectedYearIndex]
										local flag = value == entry
										local formattedYearString = DateHelper:GetFormattedYearString(
											value,
											p.yearAffix,
											robloxLocaleId
										)

										local text = "Default"
										if flag and hasUserPickedYear then
											text = "Emphasized"
										end

										return self.renderEntryTextfunction(formattedYearString, text)
									end)
								end,
								entries = entries3,
								entrySizeOnScrollingAxis = 50,
								onSelectedIndexChanged = self.onSelectedIndexChangedForYear,
								parentSpecifiedTarget = selectedYearIndex,
								minTargetIndex = minTargetIndex3,
								onEntryActivated = self.onEntryActivated,
								shouldExpandTapTarget = self.shouldExpandTapTarget,
								tapTargetExpansionSize = self.tapTargetExpansionSize,
							}),
						}),
					}),
				}),
			})
		end)
	end)
end
return function(p)
	local focusedGuiObject = ReactFocusNavigation.useFocusedGuiObject()
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local focusNavigationRef = useFocusNavigationBindings(nil)
	return Roact.createElement(
		BirthdayPicker,
		Cryo.Dictionary.join(p, {
			focusedGuiObject = focusedGuiObject,
			focusGuiObject = focusGuiObject,
			focusNavigationRef = focusNavigationRef,
		})
	)
end