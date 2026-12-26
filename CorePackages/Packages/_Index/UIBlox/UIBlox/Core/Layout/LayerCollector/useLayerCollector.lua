local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local LayerCollectorContext = require(script.Parent.LayerCollectorContext)

return function()
	local layerCollector = React.useContext(LayerCollectorContext)
	return layerCollector
end