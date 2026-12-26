local parent = script.Parent
local responsive = parent.Parent.Responsive
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local ResponsiveLayoutContext = require(responsive.ResponsiveLayoutContext)
local ResponsiveLayoutConfigReader = require(responsive.ResponsiveLayoutConfigReader)

return function(items, kind)
	return function(callback)
		return Roact.createElement(ResponsiveLayoutContext.Consumer, {
			render = function(data)
				local dict = {}
				for k, item in pairs(items) do
					dict[k] = ResponsiveLayoutConfigReader.getValue({
						config = data.config,
						breakpoint = data.breakpoint,
						kind = kind or data.kind,
					}, k)
					if dict[k] == nil then
						dict[k] = item
					end
				end
				return callback(dict)
			end,
		})
	end
end