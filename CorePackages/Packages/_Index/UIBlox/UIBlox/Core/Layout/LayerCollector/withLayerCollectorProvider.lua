local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local LayerCollectorContext = require(script.Parent.LayerCollectorContext)

local function LayerCollectorConsumer(render)
	return Roact.createElement(LayerCollectorContext.Consumer, { render = render })
end

return LayerCollectorConsumer