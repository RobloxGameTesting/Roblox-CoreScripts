local HttpService = game:GetService("HttpService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local useOpenBuyRobuxWebView = require(BuildExperience.Components.CreatorCreditSheet.useOpenBuyRobuxWebView)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local set = {
	FreeTrialExhausted = true,
	DailyLimitReached = true,
	InsufficientRobuxBalance = true,
}
local v = {}

local function getContext(p) -- 2 equivalent calls inferred from this helper
	return if p ~= nil then p.context else "chat_card"
end

local function getGranularity(p) -- 2 equivalent calls inferred from this helper
	return if p ~= nil then p.granularity else v
end

local function getCardParameters(context: string, key: string?, tier: string?, requiredRobux: number?)
	local cardParameters = {
		context = context,
		isInExperience = game.GameId == 0 and "false" or "true",
		reason = if key ~= nil and set[key] then key else "generic",
		tier = tier or "default",
	}
	if requiredRobux ~= nil then
		cardParameters.requiredRobux = tostring(requiredRobux)
	end
	return cardParameters
end

local function withParameter(cardParameters, key: string, p: string) -- 4 equivalent calls inferred from this helper
	local clone = table.clone(cardParameters)
	clone[key] = p
	return clone
end

local function useCardBuyRobux(p, p2: string?, tier: string?, requiredRobux: number?, callback)
	return React.useCallback(function()
		local context = getContext(p) -- inferred equivalent call
		local granularity = getGranularity(p) -- inferred equivalent call
		local id = HttpService:GenerateGUID(false)
		sendBuildExperienceEvent(
			"BUY_ROBUX_CLICK",
			granularity,
			withParameter(getCardParameters(context, p2, tier, requiredRobux), "buyRobuxAttemptId", id) -- inferred equivalent call
		)
		callback({ id = id, context = context, granularity = granularity })
	end, { p, p2, tier, requiredRobux, callback })
end

local function useCardEvents(data)
	local telemetry = data.telemetry
	local context = getContext(telemetry) -- inferred equivalent call
	local granularity = getGranularity(telemetry) -- inferred equivalent call
	local v = data.isCardVisible and (telemetry == nil or telemetry.isSurfaceVisible ~= false)
	local reason = data.reason
	local cardParameters = React.useMemo(function()
		return getCardParameters(context, reason, data.namedTier, data.requiredRobux)
	end, { context, reason, data.namedTier, data.requiredRobux })
	local text = data.isPromptFailure and "prompt_failure" or "quota"

	local ref = React.useRef(nil)
	React.useEffect(function()
		if not v then
			ref.current = nil
			return
		end
		if ref.current == reason then
			return
		end
		ref.current = reason
		sendBuildExperienceEvent(
			"CREATOR_CREDIT_CARD_IMPRESSION",
			granularity,
			withParameter(cardParameters, "trigger", text) -- inferred equivalent call
		)
	end, { v, reason, cardParameters, granularity, text })

	local primaryAction = data.primaryAction
	local onPrimaryAction = data.onPrimaryAction
	local secondaryAction = data.secondaryAction
	local onSecondaryAction = data.onSecondaryAction
	local onPrimaryAction2 = React.useCallback(function()
		sendBuildExperienceEvent(
			"CREATOR_CREDIT_CARD_CLICK",
			granularity,
			withParameter(cardParameters, "action", primaryAction) -- inferred equivalent call
		)
		onPrimaryAction()
	end, { granularity, cardParameters, primaryAction, onPrimaryAction })
	local onSecondaryAction2 = React.useCallback(function()
		sendBuildExperienceEvent(
			"CREATOR_CREDIT_CARD_CLICK",
			granularity,
			withParameter(cardParameters, "action", secondaryAction) -- inferred equivalent call
		)
		onSecondaryAction()
	end, { granularity, cardParameters, secondaryAction, onSecondaryAction })

	return {
		onPrimaryAction = onPrimaryAction2,
		onSecondaryAction = onSecondaryAction2,
	}
end

return {
	useCardBuyRobux = useCardBuyRobux,
	useCardEvents = useCardEvents,
}