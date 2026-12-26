local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch

local GetCountryCodes = require(AuthCommon.Http.Requests.GetCountryCodes)
local CountryCode = require(AuthCommon.Models.CountryCode)
local SetCountryCodeList = require(AuthCommon.Actions.SetCountryCodeList)
local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList
local GetCountryCodeListStore = require(AuthCommon.Stores.GetCountryCodeListStore)

local ApiFetchCountryCodes = {}

function ApiFetchCountryCodes._updateStoreWithCountryCodes(object, p)
	local countryCodeList = {}
	for k, v in pairs(p.responseBody) do
		countryCodeList[k] = CountryCode.fromJSON(v)
	end
	if FFlagUseSignalsForCountryCodeList then
		GetCountryCodeListStore(false).setCountryCodeList(countryCodeList)
	else
		object:dispatch(SetCountryCodeList(countryCodeList))
	end
	return Promise.resolve()
end

function ApiFetchCountryCodes.Fetch(p)
	return PerformFetch.Single("luaapp.countriesapi.countrycodes", function(object)
		return GetCountryCodes(p):andThen(function(p)
			if p and p.responseBody then
				return ApiFetchCountryCodes._updateStoreWithCountryCodes(object, p)
			end
			return Promise.reject()
		end)
	end)
end

function ApiFetchCountryCodes.GetFetchingStatus(p)
	return PerformFetch.GetStatus(p, "luaapp.countriesapi.countrycodes")
end

return ApiFetchCountryCodes