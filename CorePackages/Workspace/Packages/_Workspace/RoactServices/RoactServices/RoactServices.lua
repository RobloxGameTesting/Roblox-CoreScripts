local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)
local Immutable = require(parent2.AppCommonLib).Immutable
local Symbol = require(parent2.AppCommonLib).Symbol

local RoactServicesContext = require(script.Parent.RoactServicesContext)
local RoactServicesTypes = require(script.Parent.RoactServicesTypes)

local ServiceProvider = Roact.PureComponent:extend("ServiceProvider")
local RoactServices = { ServiceProvider = ServiceProvider }

function ServiceProvider:init(p)
	local services = {}
	if p and p.services then
		assert(p.services, "Expected some services to connect, found none")
		assert(type(p.services) == "table", "Expected the provided services to be a map")
		for k, service in pairs(p.services) do
			if type(k) == "table" then
				k.set(services, service)
			end
		end
	end
	self:setState({ services = services })
end

function ServiceProvider:render()
	return Roact.createElement(
		RoactServicesContext.Provider,
		{ value = self.state.services },
		Roact.oneChild(self.props[Roact.Children])
	)
end

function RoactServices.createService(value: string)
	assert(type(value) == "string", "Expected serviceName to be a string")
	local key = Symbol.named(value)

	local service = {}

	function service.get(services)
		return if services then services[key] else nil
	end

	function service.set(self, service)
		self[key] = service
	end

	return service
end

function RoactServices.connect(items)
	assert(items ~= nil, "Expected some services to connect, found none.")
	return function(p)
		assert(p ~= nil, "Expected a component to connect, found none.")

		local dict = {}
		local text = ("Services(%s)"):format(tostring(p))

		local extended = Roact.PureComponent:extend(text)

		function extended:init(p)
			for k, item in pairs(items) do
				assert(
					type(k) == "string",
					string.format("serviceMap must be indexed by strings, not %s", type(k))
				)

				assert(type(item) == "table", "serviceMap must have a service created by createService()")
				assert(type(item.get) == "function", "serviceMap must have a service created by createService()")
				assert(p.innerProps[k] == nil, "Naming conflict with prop : " .. k)
				dict[k] = item.get(p.services)
			end
		end

		function extended:render()
			local props = Immutable.JoinDictionaries(self.props.innerProps, dict)
			return Roact.createElement(p, props)
		end

		local ConnectionWrapper = Roact.PureComponent:extend("ConnectionWrapper")

		function ConnectionWrapper:render()
			return Roact.createElement(RoactServicesContext.Consumer, {
				render = function(services)
					return Roact.createElement(extended, {
						innerProps = self.props,
						services = services,
					})
				end,
			})
		end

		return ConnectionWrapper
	end
end

return RoactServices