local AuthenticationStatus = script:FindFirstAncestor("AuthenticationStatus")
local parent = AuthenticationStatus.Parent

local Signals = require(parent.Signals)
local LoginStatus = require(parent.RobloxAppEnums).LoginStatus

local unknown = LoginStatus.UNKNOWN

local function createAuthenticationStatusStore()
	local signal, fn = Signals.createSignal(unknown)

	local function setAuthenticationStatus(authenticationStatus)
		fn(authenticationStatus)
	end

	local function reset()
		fn(unknown)
	end

	return {
		getStatus = signal,
		setAuthenticationStatus = setAuthenticationStatus,
		reset = reset,
	}
end

return createAuthenticationStatusStore