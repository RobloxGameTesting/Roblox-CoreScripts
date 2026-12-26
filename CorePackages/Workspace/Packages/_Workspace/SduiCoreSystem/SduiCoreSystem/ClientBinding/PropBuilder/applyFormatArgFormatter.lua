local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local Localization = require(parent.Localization)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiLogger = require(SduiCoreSystem.SduiLogger)

local LocalizationService = game:GetService("LocalizationService")

local function coerceNumericArg(value) -- 3 equivalent calls inferred from this helper
	if type(value) == "number" then
		return value
	elseif type(value) == "string" then
		return tonumber(value)
	end
	return nil
end

local function tryDateTimeFromIsoString(value: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return DateTime.fromIsoDate(value)
	end)
	if success and result then
		return result
	end
	return nil
end

local function resolveDateTimeForFormat(value)
	if type(value) == "number" then
		return DateTime.fromUnixTimestamp(value)
	end
	if type(value) == "string" then
		local coerceNumericArg2 = coerceNumericArg(value) -- inferred equivalent call
		if coerceNumericArg2 ~= nil then
			return DateTime.fromUnixTimestamp(coerceNumericArg2)
		end
		return tryDateTimeFromIsoString(value) -- inferred equivalent call
	elseif type(value) == "table" and value.seconds ~= nil then
		return resolveDateTimeForFormat(value.seconds)
	end
	return nil
end

local function applyFormatArgFormatter(value, p, p2: string, p3)
	if p.type == "TYPE_INVALID" or p.type == nil then
		local v = { message = "Formatter specified without a type" }
		if FFlagSduiErrorPaths then
			addSduiErrorContextFields(v, p3)
		end
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, p2)
		return nil
	elseif p.type == "TYPE_NUMBER_ABBREVIATE" then
		local coerceNumericArg2 = coerceNumericArg(value) -- inferred equivalent call
		if coerceNumericArg2 == nil then
			local v = {
				message = `Formatter TYPE_NUMBER_ABBREVIATE received incompatible type '{typeof(value)}'`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, p3)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, p2)
			return nil
		end

		return Localization.NumberLocalization.abbreviate(coerceNumericArg2, LocalizationService.RobloxLocaleId)
	elseif p.type == "TYPE_NUMBER_LOCALIZE" then
		local coerceNumericArg2 = coerceNumericArg(value) -- inferred equivalent call
		if coerceNumericArg2 == nil then
			local v = {
				message = `Formatter TYPE_NUMBER_LOCALIZE received incompatible type '{typeof(value)}'`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, p3)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, p2)
			return nil
		end

		return Localization.NumberLocalization.localize(coerceNumericArg2, LocalizationService.RobloxLocaleId)
	elseif p.type == "TYPE_DATE_FORMAT" then
		local dateTimeForFormat = resolveDateTimeForFormat(value)
		if dateTimeForFormat == nil then
			local v = {
				message = `Formatter TYPE_DATE_FORMAT received incompatible type '{typeof(value)}'`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, p3)
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, p2)
			return nil
		end
		local config = p.config

		local pattern
		if config and config.type == "date_config" and config.value.pattern and config.value.pattern ~= "" then
			pattern = config.value.pattern
		else
			pattern = "L"
		end

		return dateTimeForFormat:FormatLocalTime(pattern, LocalizationService.RobloxLocaleId)
	end

	local v = {
		message = `Unknown formatter type '{p.type}'`,
	}
	if FFlagSduiErrorPaths then
		addSduiErrorContextFields(v, p3)
	end
	SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToParseProp, v, p2)
	return nil
end

return { applyFormatArgFormatter = applyFormatArgFormatter }