local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local ApiFetchCountryCodes = require(AuthCommon.Thunks.ApiFetchCountryCodes)
local CountryCodeDropdownView = require(AuthCommon.Components.InGame.CountryCodeDropdownView)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList
local GetCountryCodeListStore = require(AuthCommon.Stores.GetCountryCodeListStore)
local Types = require(AuthCommon.Common.Types)

local function CountryCodeDropdownContainer(props)
	local roactService = useRoactService(RoactNetworking)
	local dispatch = useDispatch()
	local position = props.position
	local maxHeight = props.maxHeight
	local dropdownVisible = props.dropdownVisible
	local onCountryCodeSelected = props.onCountryCodeSelected

	local function fn(roactService) -- 1 equivalent call inferred from this helper
		return dispatch(ApiFetchCountryCodes.Fetch(roactService))
	end

	local countryCodeList = if FFlagUseSignalsForCountryCodeList
		then useSignalState(GetCountryCodeListStore(false).getCountryCodeList)
		else useSelector(function(p)
			return p.CountryCodeList
		end)

	React.useEffect(function()
		fn(roactService):catch(function() end) -- inferred equivalent call
	end, {})

	return React.createElement(CountryCodeDropdownView, {
		dropdownVisible = dropdownVisible,
		countryCodeList = countryCodeList,
		onCountryCodeSelected = onCountryCodeSelected,
		maxHeight = maxHeight,
		position = position,
	})
end

return CountryCodeDropdownContainer