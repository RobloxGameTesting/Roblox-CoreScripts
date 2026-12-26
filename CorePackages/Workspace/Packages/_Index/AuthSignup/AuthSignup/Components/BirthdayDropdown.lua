local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AuthAnalytics = require(parent.AuthAnalytics)
local AuthCommon = require(parent.AuthCommon)
local Time = require(parent.Time)

local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local EventStreamConstants = AuthAnalytics.EventStreamConstants

local useLocalization = require(parent.Localization).Hooks.useLocalization
local validateBirthday = require(AuthSignup.Util.validateBirthday)
local Birthday = AuthCommon.Models.Birthday
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local View = Foundation.View
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local TimeUnit = Time.TimeUnit
local DateHelper = Time.DateHelper

local DropdownWithPopover = AuthCommon.Components.DropdownWithPopover

local function fn(localization)
	local result = {}
	for i = 1, 12 do
		table.insert(result, {
			text = localization[i],
			value = i,
		})
	end
	return result
end

local v = {
	minAgeAllowed = 0,
	maxAgeAllowed = 99,
}

local function BirthdayDropdown(p)
	local joined = Cryo.Dictionary.join(v, p)

	local tokens = useTokens()
	local localization = useLocalization({
		errorText = "Authentication.SignUp.Response.InvalidBirthday",
		monthLabel = "Authentication.SignUp.Label.Month",
		dayLabel = "Authentication.SignUp.Label.Day",
		yearLabel = "Authentication.SignUp.Label.Year",
	})
	local localization2 = useLocalization(DateHelper.MonthsLocalizationKeys)
	local initialBirthday = joined.initialBirthday
	local day, setDay = useState(if initialBirthday then initialBirthday.Day else nil)

	local month, setMonth = useState(if initialBirthday then initialBirthday.Month else nil)
	local year, setYear = useState(if initialBirthday then initialBirthday.Year else nil)
	local ref = useRef(initialBirthday ~= nil)
	local dropdownHeight = joined.dropdownHeight or 40
	local errorState, setErrorState = useState(false)

	local entry = DateHelper:getCurrentDate()[TimeUnit.Years]
	local minAgeAllowed = joined.minAgeAllowed
	local maxAgeAllowed = joined.maxAgeAllowed

	local difference = entry - maxAgeAllowed
	local difference2 = entry - minAgeAllowed

	local layoutOrders = DateHelper.DateTypeOrder[joined.localeId]
	local layoutOrder = layoutOrders[TimeUnit.Months]
	local layoutOrder2 = layoutOrders[TimeUnit.Days]
	local layoutOrder3 = layoutOrders[TimeUnit.Years]

	local cellDatas = React.useMemo(function()
		return DateHelper:generateYearCellDatas(difference, difference2)
	end, { difference, difference2 })
	local cellDatas2 = React.useMemo(function()
		return fn(localization2)
	end, { localization2 })
	local cellDatas3 = React.useMemo(function()
		return DateHelper:generateDayCellDatas()
	end, {})

	local focusOnMount = joined.focusOnMount

	useEffect(function()
		local current = ref.current
		ref.current = false
		if month == nil or day == nil or year == nil then
			return
		end

		local birthday = Birthday.new({
			Month = month,
			Day = day,
			Year = year,
		})

		if validateBirthday(month, day, year, minAgeAllowed) then
			joined.onBirthdaySelected(birthday, birthday:GetAgeInYears(), true)
			setErrorState(false)

			if not current then
				local text = EventStreamConstants.State.BirthdayDropdownBirthdaySelected .. ","
					.. birthday:ToString(",")
				authFormInteraction(
					joined.analyticsEventContext,
					EventStreamConstants.Field.BirthdayDropdown,
					text
				)
			end
		else
			joined.onBirthdaySelected(birthday, birthday:GetAgeInYears(), false)

			setErrorState(true)
			if not current then
				authFormInteraction(
					joined.analyticsEventContext,
					EventStreamConstants.Field.BirthdayDropdown,
					EventStreamConstants.State.BirthdayDropdownInvalidBirthdayError
				)
			end
		end
	end, { month, day, year })

	return React.createElement(
		View,
		{ tag = "col size-full-0 auto-y gap-small align-x-start" },
		{
			DropdownContainer = React.createElement(
				View,
				{ tag = "row size-full-0 flex-x-fill auto-y gap-medium" },
				{
					MonthDropdown = React.createElement(DropdownWithPopover, {
						placeholder = localization.monthLabel,
						value = month,
						cellDatas = cellDatas2,
						layoutOrder = layoutOrder,
						onChange = setMonth,
						errorState = errorState,
						focusOnMount = focusOnMount and layoutOrder == 1,
						backgroundColorToken = tokens.Color.Common.Shadow,
						dropdownHeight = dropdownHeight,
						onDropdownOpened = joined.onDropdownOpened,
						fixSizeToParent = true,
						chevronInset = joined.chevronInset,
						focusValueOnOpen = joined.focusValueOnOpen,
					}),
					DayDropdown = React.createElement(DropdownWithPopover, {
						placeholder = localization.dayLabel,
						value = day,
						cellDatas = cellDatas3,
						layoutOrder = layoutOrder2,
						onChange = setDay,
						errorState = errorState,
						focusOnMount = focusOnMount and layoutOrder2 == 1,
						backgroundColorToken = tokens.Color.Common.Shadow,
						dropdownHeight = dropdownHeight,
						onDropdownOpened = joined.onDropdownOpened,
						fixSizeToParent = true,
						chevronInset = joined.chevronInset,
						focusValueOnOpen = joined.focusValueOnOpen,
					}),
					YearDropdown = React.createElement(DropdownWithPopover, {
						placeholder = localization.yearLabel,
						value = year,
						cellDatas = cellDatas,
						layoutOrder = layoutOrder3,
						onChange = setYear,
						errorState = errorState,
						focusOnMount = focusOnMount and layoutOrder3 == 1,
						backgroundColorToken = tokens.Color.Common.Shadow,
						dropdownHeight = dropdownHeight,
						onDropdownOpened = joined.onDropdownOpened,
						fixSizeToParent = true,
						chevronInset = joined.chevronInset,
						focusValueOnOpen = joined.focusValueOnOpen,
					}),
				}
			),
			ErrorText = errorState and React.createElement(Text, {
				Text = localization.errorText,
				tag = "auto-xy text-body-small",
				padding = { bottom = UDim.new(0, 0) },
				textStyle = tokens.Color.System.Alert,
			}),
		}
	)
end

return React.memo(BirthdayDropdown)