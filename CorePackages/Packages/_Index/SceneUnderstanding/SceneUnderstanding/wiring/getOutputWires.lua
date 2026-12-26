local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local types = require(SceneUnderstanding.wiring.types)

local function getOutputWires(object)
	local connectedWires = {}
	local outputPins = object:GetOutputPins()

	for _, outputPin in outputPins do
		for _, connectedWire in object:GetConnectedWires(outputPin) do
			table.insert(connectedWires, connectedWire)
		end
	end

	return connectedWires
end

return getOutputWires