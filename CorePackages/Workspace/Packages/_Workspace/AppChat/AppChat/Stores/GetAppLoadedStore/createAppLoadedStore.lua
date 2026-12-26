local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createAppLoadedStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(false)

	local function setAppLoaded(appLoaded: boolean)
		fn(appLoaded)
	end

	return {
		getAppLoaded = sessionScopedSignal,
		setAppLoaded = setAppLoaded,
	}
end

return createAppLoadedStore