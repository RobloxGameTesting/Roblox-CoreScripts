local SiteMessageStore = script:FindFirstAncestor("SiteMessageStore")
local parent = SiteMessageStore.Parent
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local SignalsUtils = require(parent.SignalsUtils)

return Signals.createComputed(function()
	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal(nil)
	local sessionScopedSignal2, fn2 = SignalsUtils.createSessionScopedSignal(nil)
	local sessionScopedSignal3, fn3 = SignalsUtils.createSessionScopedSignal(nil)
	local sessionScopedSignal4, fn4 = SignalsUtils.createSessionScopedSignal(false)

	local function processSiteAlertInfoPayload(data)
		SignalsExperimental.batch(function()
			fn(data.visible and data.text or nil)
			fn2(data.visible and data.link or nil)
			fn3(data.timestamp or nil)
			fn4(false)
		end)
	end

	local function refreshSiteAlertInfo(flag: boolean?)
		local v = flag == nil or flag
		fn4(v)
	end

	local function reset()
		SignalsExperimental.batch(function()
			fn(nil)
			fn2(nil)
			fn3(nil)
			fn4(false)
		end)
	end

	return {
		getText = sessionScopedSignal,
		getLink = sessionScopedSignal2,
		getTimestamp = sessionScopedSignal3,
		getUpdateRequested = sessionScopedSignal4,
		processSiteAlertInfoPayload = processSiteAlertInfoPayload,
		refreshSiteAlertInfo = refreshSiteAlertInfo,
		reset = reset,
	}
end)