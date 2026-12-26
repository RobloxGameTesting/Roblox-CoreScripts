local AppTopBanner = script:FindFirstAncestor("AppTopBanner")
local parent = AppTopBanner.Parent

local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local SignalsUtils = require(parent.SignalsUtils)

local AppTopBannerType = require(AppTopBanner.Enums.AppTopBannerType)
local Constants = require(AppTopBanner.Constants)

local function defaultOnAppTopBannerClick() end

return function()
	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal(true)

	local sessionScopedSignal2, fn2 = SignalsUtils.createSessionScopedSignal(false)

	local sessionScopedSignal3, fn3 = SignalsUtils.createSessionScopedSignal(AppTopBannerType.None)

	local sessionScopedSignal4, fn4 = SignalsUtils.createSessionScopedSignal(nil)

	local sessionScopedSignal5, fn5 = SignalsUtils.createSessionScopedSignal(0)

	local sessionScopedSignal6, fn6 = SignalsUtils.createSessionScopedSignal(
		{ callback = defaultOnAppTopBannerClick },
		function(a, b)
			return a.callback == b.callback
		end
	)

	local computed = Signals.createComputed(function(p)
		return sessionScopedSignal2(p) and not sessionScopedSignal(p)
	end)

	local function collapseToDefaults() -- 2 equivalent calls inferred from this helper
		SignalsExperimental.batch(function()
			fn2(false)
			fn3(AppTopBannerType.None)
			fn4(nil)
			fn5(0)
			fn6({ callback = defaultOnAppTopBannerClick })
		end)
	end

	local function setAppTopBanner(flag: boolean?, p, value, callback, p2: number?)
		if flag then
			SignalsExperimental.batch(function()
				fn2(flag)
				if p ~= nil then
					fn3(p)
				end
				if value ~= nil then
					fn4(value)
				end
				if callback ~= nil then
					fn6({ callback = callback })
				end
				fn5(p2 or Constants.CONTENT_HEIGHT)
			end)
		elseif sessionScopedSignal2(false) ~= flag then
			collapseToDefaults() -- inferred equivalent call
		end
	end

	local function disableAppTopBanner(flag: boolean)
		if sessionScopedSignal(false) ~= flag then
			fn(flag)
		end
	end

	local function reset()
		SignalsExperimental.batch(function()
			fn(true)
			collapseToDefaults() -- inferred equivalent call
		end)
	end

	return {
		getIsDisabled = sessionScopedSignal,
		getExpanded = sessionScopedSignal2,
		getAppTopBannerType = sessionScopedSignal3,
		getAppTopBannerContentProps = sessionScopedSignal4,
		getAppTopBannerContentHeight = sessionScopedSignal5,
		getOnAppTopBannerClick = sessionScopedSignal6,
		getIsVisible = computed,
		setAppTopBanner = setAppTopBanner,
		disableAppTopBanner = disableAppTopBanner,
		reset = reset,
	}
end