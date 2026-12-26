local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Rodux = require(parent.Rodux)

local CountryCodeList = require(AuthCommon.Reducers.CountryCodeList)

local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList

return function()
	return Rodux.combineReducers({
		CountryCodeList = if FFlagUseSignalsForCountryCodeList then nil else CountryCodeList,
	})
end