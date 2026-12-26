local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local Types = require(AuthCommon.Common.Types)

return function()
	local sessionScopedSignal, fn = createSessionScopedSignal({})

	local function setCountryCodeList(countryCodeList)
		fn(countryCodeList)
	end

	local function reset()
		fn({})
	end

	return {
		getCountryCodeList = sessionScopedSignal,
		setCountryCodeList = setCountryCodeList,
		reset = reset,
	}
end