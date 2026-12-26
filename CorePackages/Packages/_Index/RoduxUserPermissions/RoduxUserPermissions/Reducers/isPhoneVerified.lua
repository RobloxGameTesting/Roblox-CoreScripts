local parent = script.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)

return function(p)
	local networkingAccountInformation = p.networkingAccountInformation

	return Rodux.createReducer(false, {
		[networkingAccountInformation.GetPhoneInformation.Succeeded.name] = function(_, p)
			return p.responseBody and p.responseBody.isVerified
		end,
	})
end