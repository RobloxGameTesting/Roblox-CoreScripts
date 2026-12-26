local parent = script:FindFirstAncestor("RobloxAppNavigation").Parent
local Navigation = require(parent.Navigation)
local Signals = require(parent.Signals)

local v

local flag = false

local functions = {
	dispatch = function(): boolean
		if not flag then
			flag = true
			print("AppNavigationRegistry: not registered. This is expected in tests that aren't testing navigation. If you *are* testing navigation, please ensure AppNavigation.lua has been required.")
		end
		return false
	end,
	getIsNavigating = function(): boolean
		return false
	end,
}

local function register(p)
	assert(v == nil, "Attempted to double-register AppNavigation")
	v = p
end

local function get() -- 1 equivalent call inferred from this helper
	return v or functions
end

local function isRegistered(): boolean
	return v ~= nil
end

local function isNavigationLocked(p)
	local result = get() -- inferred equivalent call
	local getIsPending = result.getIsPending
	return result.getIsNavigating(p) or getIsPending ~= nil and getIsPending(p)
end

local function _resetForTest()
	v = nil
end

return {
	register = register,
	get = get,
	isRegistered = isRegistered,
	isNavigationLocked = isNavigationLocked,
	_resetForTest = _resetForTest,
}