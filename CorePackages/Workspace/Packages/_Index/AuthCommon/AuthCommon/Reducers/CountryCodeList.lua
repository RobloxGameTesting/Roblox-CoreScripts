local AuthCommon = script:FindFirstAncestor("AuthCommon")
local SetCountryCodeList = require(AuthCommon.Actions.SetCountryCodeList)

return function(options, p)
	options = options or {}
	assert(options, "")

	if p.type == SetCountryCodeList.name then
		options = p.countryCodeList
	end

	return options
end