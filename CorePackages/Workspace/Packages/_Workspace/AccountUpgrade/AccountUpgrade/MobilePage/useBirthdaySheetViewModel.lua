local LocalizationService = game:GetService("LocalizationService")

local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Otter = require(parent.Otter)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AuthSignup = require(parent.AuthSignup)
local SharedFlags = require(parent.SharedFlags)

local useRequireManualSelection = require(AccountUpgrade.Hooks.useRequireManualSelection)
local BirthdaySheetView = require(script.Parent.BirthdaySheetView)

local DateHelper = require(parent.Time).DateHelper

local useValidatedBirthday = AuthSignup.Hooks.useValidatedBirthday

local FIntSinglePageSignupMinimumAge = SharedFlags.FIntSinglePageSignupMinimumAge

local v = { frequency = 3 }

local function useSlide(current)
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local state, setState = React.useBinding(if reducedMotion then 1 else 0)
	local singleMotor = React.useMemo(function()
		return Otter.createSingleMotor(if reducedMotion then 1 else 0)
	end, { reducedMotion })
	local ref = React.useRef(false)
	local ref2 = React.useRef(current)
	ref2.current = current

	React.useEffect(function()
		local fn = singleMotor:onStep(function(p: number)
			setState(p)
			if ref.current and p <= 0.1 then
				ref.current = false
				singleMotor:stop()
				ref2.current()
			end
		end)
		if not reducedMotion then
			singleMotor:setGoal(Otter.spring(1, v))
		end
		return function()
			fn()
			singleMotor:destroy()
		end
	end, { singleMotor, reducedMotion })

	local callback = React.useCallback(function()
		if reducedMotion then
			ref2.current()
			return
		end
		if ref.current then
			return
		end
		ref.current = true
		singleMotor:setGoal(Otter.spring(0, v))
	end, { singleMotor, reducedMotion })

	return state, callback
end

local function useBirthdaySheetViewModel(data)
	local slideProgress, onDismiss = useSlide(data.onClose)

	local validatedBirthday, fn = useValidatedBirthday(FIntSinglePageSignupMinimumAge)

	local requireManualSelection = useRequireManualSelection()

	local onConfirm = data.onConfirm
	local onConfirmActivated = React.useCallback(function()
		if validatedBirthday ~= nil then
			onConfirm(validatedBirthday)
		end
	end, { validatedBirthday, onConfirm })

	local onAllPicked = data.onAllPicked
	local ref = React.useRef(false)
	local updateBirthday = React.useCallback(function(p: number?, p2: number?, p3: number?)
		fn(p, p2, p3)
		if onAllPicked and not ref.current and p and p2 and p3 then
			ref.current = true
			onAllPicked()
		end
	end, { fn, onAllPicked })

	local validatedBirthday2 = if data.showsAgeSummary then validatedBirthday else nil
	local ageInYears = if validatedBirthday2 then validatedBirthday2:GetAgeInYears() else nil

	local onAgeSummaryShown = data.onAgeSummaryShown
	local ref2 = React.useRef(false)
	React.useEffect(function()
		if ageInYears ~= nil and onAgeSummaryShown and not ref2.current then
			ref2.current = true
			onAgeSummaryShown(ageInYears)
		end
	end, { ageInYears, onAgeSummaryShown })

	local localization = useLocalization({
		titleText = "Authentication.SignUp.Label.SelectBirthdaySentenceCase",
		confirmText = "Authentication.SignUp.Button.OKCaptialized",
		monthText = if validatedBirthday2 then DateHelper.MonthsLocalizationKeys[validatedBirthday2.Month] else nil,
		dayAffix = DateHelper.DayAffixLocalizationKey,
		yearAffix = DateHelper.YearAffixLocalizationKey,
	})

	local formattedFullString
	if validatedBirthday2 and localization.monthText then
		formattedFullString = DateHelper:GetFormattedFullString(
			localization.monthText,
			validatedBirthday2.Day,
			localization.dayAffix,
			validatedBirthday2.Year,
			localization.yearAffix,
			" ",
			LocalizationService.RobloxLocaleId
		)
	end
	local localization2 = useLocalization({
		ageSummaryText = if formattedFullString
			then {
				"Authentication.SignUp.Label.BirthdayPickerWithDateAndAge",
				date = formattedFullString,
				yearsOld = tostring(ageInYears),
			}
			else nil,
	})

	local birthday = data.birthday

	return {
		titleText = localization.titleText,
		confirmText = localization.confirmText,
		ageSummaryText = localization2.ageSummaryText,
		isCentered = data.isCentered == true,
		slideProgress = slideProgress,
		minAgeAllowed = FIntSinglePageSignupMinimumAge,
		requireManualSelection = requireManualSelection,
		updateBirthday = updateBirthday,
		initialMonth = if birthday then birthday.Month else nil,
		initialDay = if birthday then birthday.Day else nil,
		initialYear = if birthday then birthday.Year else nil,
		isConfirmEnabled = validatedBirthday ~= nil,
		onDismiss = onDismiss,
		onConfirmActivated = onConfirmActivated,
	}
end

return useBirthdaySheetViewModel