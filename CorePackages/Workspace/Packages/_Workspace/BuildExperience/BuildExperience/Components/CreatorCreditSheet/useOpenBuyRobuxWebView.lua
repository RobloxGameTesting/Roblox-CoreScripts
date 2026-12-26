local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
local ContentProvider = game:GetService("ContentProvider")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local WebViewUtils = require(parent.WebViewUtils)
local openWebViewSession = WebViewUtils.openWebViewSession
local useOpenWebView = WebViewUtils.useOpenWebView

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagAppNavMyStatsTab = require(parent.SharedFlags).FFlagAppNavMyStatsTab
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function getPurchaseRobuxContext(attempt): string -- 1 equivalent call inferred from this helper
	if attempt == nil then
		return "build-uapp"
	end
	local text = string.gsub(string.lower(attempt.context), "[^%w]+", "-")
	return `build-uapp-{text}`
end

local function getPurchaseRobuxUrl(attempt): string
	local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
	text = string.gsub(text, "http:", "https:")

	local purchaseRobuxContext
	if FFlagBuildExperienceAdsAndRobuxTelemetry then
		purchaseRobuxContext = getPurchaseRobuxContext(attempt) -- inferred equivalent call
	else
		purchaseRobuxContext = "build-uapp"
	end

	return `{text}upgrades/robux?ctx={purchaseRobuxContext}`
end

local function getCachedRobuxBalance() -- 1 equivalent call inferred from this helper
	local data = CreatorCredit.getCreatorCreditStore(false).getQuotaSummarySignals().data(false)
	return if data ~= nil then data.robuxBalance else nil
end

local function reportBuyRobuxReturn(current)
	local state = {
		buyRobuxAttemptId = current.attempt.id,
		context = current.attempt.context,
		isInExperience = game.GameId == 0 and "false" or "true",
		durationMs = tostring(math.max(0, DateTime.now().UnixTimestampMillis - current.openedAtMillis)),
	}
	local balanceBefore = current.balanceBefore
	if balanceBefore ~= nil then
		state.balanceBefore = tostring(balanceBefore)
	end
	local granularity = current.attempt.granularity or {}
	CreatorCredit.getCreatorCreditStore(false).refreshQuotaSummary()
		:andThen(function(p)
			local robuxBalance = if p ~= nil then p.robuxBalance else nil
			if robuxBalance == nil then
				state.refreshFailed = "true"
			else
				state.balanceAfter = tostring(robuxBalance)
				if balanceBefore ~= nil then
					state.purchaseDetected = robuxBalance > balanceBefore and "true" or "false"
				end
			end
			sendBuildExperienceEvent("BUY_ROBUX_RETURN", granularity, state)
		end, function()
			state.refreshFailed = "true"
			sendBuildExperienceEvent("BUY_ROBUX_RETURN", granularity, state)
		end)
end

local function useOpenBuyRobuxWebView(callback, p)
	local localization = useLocalization({
		title = LocalizationStrings.CREATOR_CREDIT_BUY_ROBUX_SHEET_TITLE,
	})
	local title = localization.title
	local openWebView = useOpenWebView()
	local ref = React.useRef(false)

	local ref2 = if FFlagBuildExperienceAdsAndRobuxTelemetry then React.useRef(nil) else nil

	local ref3 = if FFlagBuildExperienceAdsAndRobuxTelemetry then React.useRef(nil) else nil

	local callback2 = React.useCallback(function()
		if not ref.current then
			return
		end
		ref.current = false
		if callback then
			callback()
		end
	end, { callback })

	local v = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function()
			if ref3 ~= nil then
				ref3.current = nil
			end
			local current = if ref2 ~= nil then ref2.current else nil
			if ref2 ~= nil and current ~= nil then
				ref2.current = nil
				reportBuyRobuxReturn(current)
			end
			if FFlagAppNavMyStatsTab then
				callback2()
			end
		end, { callback2 })
		else nil

	React.useEffect(function()
		if callback == nil then
			return function() end
		end

		local onUnhideConnection = (p or AppLifecycleObserverService).OnUnhide:Connect(callback2)
		return function()
			ref.current = false
			onUnhideConnection:Disconnect()
		end
	end, { p, callback2, callback })

	if FFlagBuildExperienceAdsAndRobuxTelemetry then
		React.useEffect(function()
			return function()
				if ref2 ~= nil then
					ref2.current = nil
				end
				if ref3 ~= nil and ref3.current ~= nil then
					ref3.current()
					ref3.current = nil
				end
			end
		end, {})
	end

	return React.useCallback(function(attempt)
		ref.current = callback ~= nil
		local purchaseRobuxUrl = getPurchaseRobuxUrl(attempt)
		if ref2 ~= nil and ref3 ~= nil then
			ref2.current = nil
			if ref3.current ~= nil then
				ref3.current()
				ref3.current = nil
			end
			if attempt ~= nil then
				ref2.current = {
					attempt = attempt,
					openedAtMillis = DateTime.now().UnixTimestampMillis,
					balanceBefore = getCachedRobuxBalance(), -- inferred equivalent call
				}
				local _, current = openWebViewSession(purchaseRobuxUrl, title, v)
				ref3.current = current
				return
			end
		end
		openWebView(purchaseRobuxUrl, title, if callback ~= nil then callback2 else nil)
	end, { callback2, callback, openWebView, title, v })
end

return useOpenBuyRobuxWebView