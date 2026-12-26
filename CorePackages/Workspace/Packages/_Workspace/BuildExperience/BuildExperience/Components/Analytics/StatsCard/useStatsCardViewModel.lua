local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local StatsCardView = require(script.Parent.StatsCardView)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local StatsCardValueFormat = require(script.Parent.StatsCardValueFormat)
local formatStatNumber = require(BuildExperience.Analytics.formatStatNumber)
local metricValueRoundsToZero = require(BuildExperience.Analytics.metricValueRoundsToZero)
local metricUnitTemplate = require(BuildExperience.Analytics.metricUnitTemplate)
local noDataPlaceholder = require(BuildExperience.Components.Analytics.noDataPlaceholder)

local templateFor = metricUnitTemplate.templateFor

local function useStatsCardViewModel(data)
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local v = data.hasData == nil or data.hasData

	local number = formatStatNumber(data.statValue, data.statUnit, data.statValueFormat, robloxLocaleId)
	local templateFor2 = templateFor(data.statUnit)

	local deltaValue = math.abs(data.deltaValue)

	local v2 = v
		and deltaValue ~= 0
		and not metricValueRoundsToZero(deltaValue, data.deltaUnit, data.deltaValueFormat, robloxLocaleId)

	local number2
	if v2 then
		number2 = formatStatNumber(deltaValue, data.deltaUnit, data.deltaValueFormat, robloxLocaleId)
	end

	local templateFor3 = templateFor(data.deltaUnit)

	local v3 = {}
	if v and templateFor2 ~= nil then
		v3.statText = { templateFor2, number = number }
	end
	if v2 and templateFor3 ~= nil then
		v3.deltaText = { templateFor3, number = number2 }
	end
	local localization = useLocalization(v3)

	local statText
	if not v then
		statText = noDataPlaceholder
	elseif templateFor2 == nil then
		statText = number
	else
		statText = localization.statText
	end

	local deltaText
	if v2 then
		if templateFor3 == nil then
			deltaText = number2
		else
			deltaText = localization.deltaText
		end
	end

	return {
		title = data.title,
		statText = statText,
		statIcon = if v then data.statIcon else nil,
		statIconPosition = data.statIconPosition,
		deltaText = deltaText,
		deltaIcon = data.deltaIcon,
		deltaIconPosition = data.deltaIconPosition,
		isDeltaPositive = v and data.deltaValue > 0,
		isLoading = data.isLoading == true,
		isSelected = data.isSelected,
		onActivated = data.onActivated,
		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return useStatsCardViewModel