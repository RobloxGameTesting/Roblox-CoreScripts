local AuthenticationStatus = script:FindFirstAncestor("AuthenticationStatus")
local parent = AuthenticationStatus.Parent
local LoginStatus = require(parent.RobloxAppEnums).LoginStatus
local SetAuthenticationStatus = require(AuthenticationStatus.Actions.SetAuthenticationStatus)
local Cryo = require(parent.Cryo)

return function(p, p2)
	p = p or { status = LoginStatus.UNKNOWN }

	if p2.type == SetAuthenticationStatus.name then
		p = Cryo.Dictionary.join(p, { status = p2.status })
	end

	return p
end