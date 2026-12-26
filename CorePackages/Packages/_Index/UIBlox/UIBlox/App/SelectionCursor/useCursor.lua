local Package = script.Parent.Parent.Parent.Parent
local React = require(Package.React)
local Foundation = require(Package.Foundation)
local hooksUseCursor = Foundation.Hooks.useCursor

local function useCursor(radius: UDim?, offset: number?, borderWidth: number?)
	return hooksUseCursor({
		radius = radius,
		offset = offset,
		borderWidth = borderWidth,
	})
end

return useCursor