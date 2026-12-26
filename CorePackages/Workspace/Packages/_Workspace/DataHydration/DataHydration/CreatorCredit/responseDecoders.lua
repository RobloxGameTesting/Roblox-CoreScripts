local types = require(script.Parent.types)
local parent = script:FindFirstAncestor("DataHydration").Parent
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local reasons = {
	BLOCK_REASON_FREE_TRIAL_EXHAUSTED = "FreeTrialExhausted",
	BLOCK_REASON_DAILY_LIMIT_REACHED = "DailyLimitReached",
	BLOCK_REASON_INSUFFICIENT_ROBUX_BALANCE = "InsufficientRobuxBalance",
	[1] = "InsufficientRobuxBalance",
	[2] = "DailyLimitReached",
	[3] = "FreeTrialExhausted",
}

local byModelTier = {
	MODEL_TIER_DEFAULT = "default",
	MODEL_TIER_ADVANCED = "advanced",
	[1] = "default",
	[2] = "advanced",
}

local dict = {
	FREE_TRIAL_RESET_PERIOD_DAILY = "Daily",
	FREE_TRIAL_RESET_PERIOD_WEEKLY = "Weekly",
	FREE_TRIAL_RESET_PERIOD_MONTHLY = "Monthly",
}

local function decodeNumber(value) -- 7 equivalent calls inferred from this helper
	if typeof(value) == "number" then
		return value
	end
	if typeof(value) == "string" then
		return tonumber(value) or 0
	end
	return 0
end

local function decodeDailyLimitSettings(limitSettings)
	local limitSettings2 = if typeof(limitSettings) == "table" then limitSettings else {}
	local limitSettings3
	if typeof(limitSettings2.limitSettings) == "table" then
		limitSettings3 = limitSettings2.limitSettings
	else
		limitSettings3 = limitSettings2
	end
	return {
		additionalUsageEnabled = limitSettings3.additionalUsageEnabled == true,
		dailyLimitSet = limitSettings3.dailyLimitSet == true,
		dailyLimit = decodeNumber(limitSettings3.dailyLimit), -- inferred equivalent call
	}
end

local function decodeQuotaBlockReason(reason) -- 1 equivalent call inferred from this helper
	if typeof(reason) ~= "string" then
		return nil
	end
	return reasons[reason]
end

local function decodeFreeTrialResetPeriod(freeTrialResetPeriod) -- 1 equivalent call inferred from this helper
	if typeof(freeTrialResetPeriod) ~= "string" then
		return "Daily"
	end
	return dict[freeTrialResetPeriod] or "Daily"
end

local function decodeModelTier(modelTier) -- 1 equivalent call inferred from this helper
	if typeof(modelTier) ~= "string" and typeof(modelTier) ~= "number" then
		return nil
	end
	return byModelTier[modelTier]
end

local function decodeOptionalRobux(robux): number? -- 2 equivalent calls inferred from this helper
	if typeof(robux) ~= "number" and typeof(robux) ~= "string" then
		return nil
	end
	local number = tonumber(robux)
	if number == nil or number < 0 or number > 9007199254740991 or number % 1 ~= 0 then
		return nil
	end
	return number
end

local function decodeQuotaSummary(p)
	local v = if typeof(p) == "table" then p else {}
	local v2 = if typeof(v.summary) == "table" then v.summary else v
	local quotaSummary = {
		freeTrialDailyAllowance = decodeNumber(v2.freeTrialDailyAllowance), -- inferred equivalent call
		freeTrialRemaining = decodeNumber(v2.freeTrialRemaining), -- inferred equivalent call
		freeTrialPctUsed = decodeNumber(v2.freeTrialPctUsed), -- inferred equivalent call
		nextResetEligibleTime = v2.nextResetEligibleTime or "",
		robuxBalance = decodeNumber(v2.robuxBalance), -- inferred equivalent call
		limitSettings = decodeDailyLimitSettings(v2.limitSettings),
		robuxSpentToday = decodeNumber(v2.robuxSpentToday), -- inferred equivalent call
		limitRemaining = decodeNumber(v2.limitRemaining), -- inferred equivalent call
		allowed = if typeof(v2.allowed) == "boolean" then v2.allowed else nil,
		reason = decodeQuotaBlockReason(v2.reason), -- inferred equivalent call
		freeTrialResetPeriod = decodeFreeTrialResetPeriod(v2.freeTrialResetPeriod), -- inferred equivalent call
	}
	if FFlagDataHydrationAccountReset then
		local blockDetails = v2.blockDetails
		if typeof(blockDetails) == "table" then
			quotaSummary.blockDetails = {
				modelTier = decodeModelTier(blockDetails.modelTier), -- inferred equivalent call
				requiredRobux = decodeOptionalRobux(blockDetails.requiredRobux), -- inferred equivalent call
				availableRobux = decodeOptionalRobux(blockDetails.availableRobux), -- inferred equivalent call
			}
		end
	end
	return quotaSummary
end

local function decodeTierQuotaSummary(p)
	local quotaSummary = decodeQuotaSummary(p)
	local summary = if typeof(p) == "table" then p.summary else nil
	if typeof(summary) == "table" then
		if summary.allowed == nil then
			quotaSummary.allowed = false
		end
		if typeof(summary.reason) == "number" then
			quotaSummary.reason = reasons[summary.reason]
		end
	end
	return quotaSummary
end

return {
	decodeDailyLimitSettings = decodeDailyLimitSettings,
	decodeQuotaSummary = decodeQuotaSummary,
	decodeTierQuotaSummary = decodeTierQuotaSummary,
}