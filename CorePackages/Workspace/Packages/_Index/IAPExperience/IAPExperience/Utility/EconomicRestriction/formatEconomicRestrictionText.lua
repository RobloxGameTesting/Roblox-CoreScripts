local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local getEconomicRestrictionLocalizedLabel = require(IAPExperience.Utility.EconomicRestriction.getEconomicRestrictionLocalizedLabel)
local default = require(parent.LoggingProtocol).default
local PurchaseErrorPromptCounter = require(IAPExperience.Generic.Events.PurchaseErrorPromptCounter)
local EconomicRestrictionsPromptShownCounter = PurchaseErrorPromptCounter.EconomicRestrictionsPromptShownCounter
local logger = require(IAPExperience.Utility.logger)
local getAppContext = require(IAPExperience.Utility.getAppContext)

return function(data, data2, flag: boolean)
	local timeoutMinutes = data2.timeoutMinutes or data2.expirationTimeInMinutes or data2.ExpirationTimeInMinutes
	local violationType = data2.violationType or data2.failureReason or data2.FailureReason
	default:logRobloxTelemetryCounter(EconomicRestrictionsPromptShownCounter, 1, {
		violationType = tostring(violationType),
		appContext = getAppContext(),
	})
	if not timeoutMinutes or not violationType then
		logger.error({
			error = "Timeout and violationType is required for economic restriction text. Showing unknown error.",
			timeoutMinutes = timeoutMinutes,
			violationType = violationType,
		})
		return data.unknownText
	end

	local economicRestrictionLocalizedLabel = getEconomicRestrictionLocalizedLabel(data, violationType)
	local scaledTimeoutMinutes = math.ceil(timeoutMinutes / 60)

	if scaledTimeoutMinutes >= 24 then
		local rounded = math.ceil(scaledTimeoutMinutes / 24)

		local v
		if flag then
			v = data.economicRestrictionBaseTextDaysGeneral
		else
			v = data.economicRestrictionBaseTextDays
		end

		return v:gsub("{day}", tostring(rounded)):gsub("{violation}", economicRestrictionLocalizedLabel)
	end

	local v
	if flag then
		v = data.economicRestrictionBaseTextHoursGeneral
	else
		v = data.economicRestrictionBaseTextHours
	end

	return v:gsub("{hour}", tostring(scaledTimeoutMinutes)):gsub("{violation}", economicRestrictionLocalizedLabel)
end