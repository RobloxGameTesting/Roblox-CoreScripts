local parent = script.Parent.Parent
local Roact = require(parent.Roact)

local AppPolicyContext = require(script.Parent.AppPolicyContext)

return function()
	local PolicyProvider = Roact.Component:extend("PolicyProvider")

	function PolicyProvider:init(p)
		assert(type(p.policy) == "table", "Provider expects props.policy to be a table")

		self.policy = {
			presentationPolicy = p.policy,
			staticExternalPolicy = p.policyData,
		}
	end

	function PolicyProvider:render()
		return Roact.createElement(AppPolicyContext.Provider, { value = self.policy }, self.props[Roact.Children])
	end

	return PolicyProvider
end