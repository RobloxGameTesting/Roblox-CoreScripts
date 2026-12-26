local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local RoactServices = require(parent.RoactServices).RoactServices
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local Cryo = require(parent.Cryo)
local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagUseSignalsForCountryCodeList = require(parent.SharedFlags).FFlagUseSignalsForCountryCodeList
local GetCountryCodeListStore = require(AuthCommon.Stores.GetCountryCodeListStore)

local ListSearchWidget = require(AuthCommon.Components.ListSearchWidget)
local ApiFetchCountryCodes = require(AuthCommon.Thunks.ApiFetchCountryCodes)

local CountryCodeSelectorButton = require(AuthCommon.Components.CountryCodeSelectorButton)

local v = Roact.PureComponent:extend("CountryCodeSelector")

function v.init(p)
	p.props.fetchCountryCodes(p.props.networking):catch(function() end)
end

local ListSearchWidget2 = ListSearchWidget
local CountryCodeSelectorButton2 = CountryCodeSelectorButton

function v.render(p)
	return Roact.createElement(ListSearchWidget2, {
		Heading = "Authentication.SignUp.Heading.CountryCodeSelector",
		CloseCallback = p.props.CloseCallback,
		VisibilityTarget = if p.props.WidgetVisible then 1 else 0,
		List = p.props.countryCodeList,
		ListButton = CountryCodeSelectorButton2,
		SelectionCallback = p.props.SelectionCallback,
	})
end

local ApiFetchCountryCodes2 = ApiFetchCountryCodes
v = RoactRodux.connect(
	if FFlagUseSignalsForCountryCodeList then nil else function(p)
		return { countryCodeList = p.CountryCodeList }
	end,
	function(callback)
		return {
			fetchCountryCodes = function(networking)
				return callback(ApiFetchCountryCodes2.Fetch(networking))
			end,
		}
	end
)(v)

if FFlagUseSignalsForCountryCodeList then
	local useSignalState2 = useSignalState
	local GetCountryCodeListStore2 = GetCountryCodeListStore
	local v2 = v
	local Cryo2 = Cryo
	v = React.memo(
		function(p)
			local countryCodeList = useSignalState2(GetCountryCodeListStore2(false).getCountryCodeList)
			return Roact.createElement(
				v2,
				Cryo2.Dictionary.union(p, { countryCodeList = countryCodeList })
			)
		end
	)
end

return RoactServices.connect({ networking = RoactNetworking })(v)