local LocalizationService = game:GetService("LocalizationService")
local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Localization2 = require(parent.RobloxAppLocales).Localization
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS

local function getPermanentPrice(items) -- 1 equivalent call inferred from this helper
	for _, item in items do
		if item.days == 0 then
			return item.price
		end
	end

	return 0
end

local function useWearTimeSelectedOptionViewModel(data)
	local tokens = useTokens()

	local localization = React.useMemo(function()
		return Localization2.new(LocalizationService.RobloxLocaleId)
	end, {})

	local selectedIndex, setSelectedIndex = React.useState(nil)

	React.useEffect(function()
		if FFlagAXDurablesForMIS and data.selectedTimedOptionIndexInReducer ~= nil then
			setSelectedIndex(data.selectedTimedOptionIndexInReducer)
		else
			for k, option in data.options do
				if option.selected then
					setSelectedIndex(k)
					return
				end
			end
		end
	end, { data.options, if FFlagAXDurablesForMIS then data.selectedTimedOptionIndexInReducer else nil })

	local selectedOption = if selectedIndex then data.options[selectedIndex] else nil

	local days = if selectedOption then selectedOption.days else 0
	local localizedText = useLocalization({
		infinite = "Feature.Durables.ItemDetails.WearTimeOptions.Button.Infinite",
		xDay = { "Feature.Durables.BottomBar.RentalDuration", num = days },
		xDays = { "Feature.Durables.BottomBar.RentalDurationPlural", num = days },
		xDayList = { "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDay", num = days },
		xDaysList = { "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDays", num = days },
	})

	local isOpen, setIsOpen = React.useState(false)
	local ref = React.useRef(nil)

	local price = if selectedOption then selectedOption.price else getPermanentPrice(data.options) -- inferred equivalent call
	local subLabelText, listLabelText

	if days == 0 then
		subLabelText = localizedText.infinite
		listLabelText = localizedText.infinite
	elseif days == 1 then
		subLabelText = localizedText.xDay
		listLabelText = localizedText.xDayList
	else
		subLabelText = localizedText.xDays
		listLabelText = localizedText.xDaysList
	end

	local handleOptionActivated = React.useCallback(function(p: number)
		setSelectedIndex(p)
		if data.onOptionActivated then
			data.onOptionActivated(p)
		end
		setIsOpen(false)
	end, { data.onOptionActivated })

	local updatedOptions = React.useMemo(function()
		local result = {}
		for k, option in data.options do
			result[k] = {
				days = option.days,
				price = option.price,
				selected = k == selectedIndex,
				discountInformation = option.discountInformation,
			}
		end
		return result
	end, { data.options, selectedIndex })

	return {
		tokens = tokens,
		localization = localization,
		selectedIndex = selectedIndex,
		setSelectedIndex = setSelectedIndex,
		selectedOption = selectedOption,
		days = days,
		localizedText = localizedText,
		isOpen = isOpen,
		setIsOpen = setIsOpen,
		anchorRef = ref,
		price = price,
		subLabelText = subLabelText,
		listLabelText = listLabelText,
		handleOptionActivated = handleOptionActivated,
		updatedOptions = updatedOptions,
		disableOptionSelection = data.disableOptionSelection,
	}
end

return useWearTimeSelectedOptionViewModel