local Package = script.Parent.Parent.Parent.Parent
local Foundation = require(Package.Foundation)
local useCursor = Foundation.Hooks.useCursor
local React = require(Package.React)
local mapCursorType = require(script.Parent.mapCursorType)

local function useCursorByType(p)
	return useCursor(mapCursorType(p))
end

return useCursorByType