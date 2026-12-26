local Package = script.Parent.Parent
local Roact = require(Package.Roact)
local Cryo = require(Package.Cryo)

local Logger = require(script.Parent.Logger)
local AppPolicyContext = require(script.Parent.AppPolicyContext)

local function mergePolicies(p, presentationPolicy)
	local v = {}

	for _, item in ipairs(presentationPolicy) do
		v = Cryo.Dictionary.join(v, item(p))
	end

	return v
end

return function(p)
	assert(p, "expected getPolicyImpl")

	return function(callback)
		assert(type(callback) == "function", "connect expects mapper to be a function")

		return function(p2)
			local text = ("AppPolicy(%s)"):format(tostring(p2))
			local result = Logger:new(text)
			result:setContext({ prefix = string.format("%s: ", text) })

			local text2 = string.format("%s: Not a descendent of PolicyProvider", text)
			local extended = Roact.PureComponent:extend(text)

			result:trace("Connected to component: {}", tostring(p2))

			function extended:init(p3)
				self.policyContext = p3.policy
				assert(self.policyContext, text2)

				function self.setWithEmptyPolicy()
					self.state = {
						policy = mergePolicies({}, self.policyContext.presentationPolicy),
					}
				end

				if self.policyContext.staticExternalPolicy then
					self.state = {
						policy = mergePolicies(
							self.policyContext.staticExternalPolicy,
							self.policyContext.presentationPolicy
						),
					}
				else
					local result2 = p.read()
					if result2 then
						self.state = {
							policy = mergePolicies(result2, self.policyContext.presentationPolicy),
						}
					else
						self.setWithEmptyPolicy()
						result:trace("No app policy data available")
					end

					function self.onPolicyChanged(p)
						self:setState({
							policy = mergePolicies(p, self.policyContext.presentationPolicy),
						})
					end
				end
			end

			function extended:didMount()
				if self.policyContext.staticExternalPolicy then
					return
				end
				self.connection = p.onPolicyChanged(function(p)
					result:trace("Received policy update from MemStorageService")
					self.onPolicyChanged(p)
				end)
			end

			function extended:render()
				local result = callback(self.state.policy, self.props.innerProps)
				local joined = Cryo.Dictionary.join(self.props.innerProps, result)
				return Roact.createElement(p2, joined)
			end

			function extended:willUnmount()
				if self.connection then
					self.connection:Disconnect()
				end

				self.onPolicyChange = nil
			end

			return function(innerProps)
				return Roact.createElement(AppPolicyContext.Consumer, {
					render = function(policy)
						return Roact.createElement(extended, {
							innerProps = innerProps,
							policy = policy,
						})
					end,
				})
			end
		end
	end
end