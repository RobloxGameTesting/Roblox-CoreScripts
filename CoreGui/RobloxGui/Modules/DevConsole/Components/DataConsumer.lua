local CorePackages = game:GetService("CorePackages")
local Components = script.Parent.Parent.Components

local Roact = require(CorePackages.Packages.Roact)
local Immutable = require(script.Parent.Parent.Immutable)
local DataContext = require(Components.DataContext)

return function(p, ...)
	if not p then
		error("Expected component to be passed to connection, got nil.")
	end

	local valuesByKey = {}
	for i = 1, select("#", ...) do
		valuesByKey[i] = select(i, ...)
	end

	local text = string.format("Consumer(%s)_DependsOn_%s", tostring(p), valuesByKey[1])
	local extended = Roact.Component:extend(text)

	function extended:init()
		local state = {}
		for _, value in pairs(valuesByKey) do
			local devConsoleData = self.props.DevConsoleData[value]
			if not devConsoleData then
				local message = string.format(
					"%s %s",
					tostring(value),
					"could not be found. Make sure DataProvider is above this consumer"
				)
				error(message)
				return
			end
			state[value] = devConsoleData
		end

		self:setState(state)
	end

	function extended:render()
		local props = Immutable.JoinDictionaries(self.props.componentProps, self.state)
		return Roact.createElement(p, props)
	end

	local function DataConsumerWrapper(componentProps)
		return Roact.createElement(DataContext.Consumer, {
			render = function(devConsoleData)
				return Roact.createElement(extended, {
					componentProps = componentProps,
					DevConsoleData = devConsoleData,
				})
			end,
		})
	end

	return DataConsumerWrapper
end