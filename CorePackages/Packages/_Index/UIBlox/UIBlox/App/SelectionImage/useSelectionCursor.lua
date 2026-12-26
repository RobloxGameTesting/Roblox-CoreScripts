local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = script.Parent.Parent.Parent

local Foundation = require(parent2.Foundation)
local useCursor = Foundation.Hooks.useCursor
local mapCursorType = require(parent3.App.SelectionCursor.mapCursorType)

local function useSelectionCursor(p)
	return useCursor(mapCursorType(p, true))
end

return useSelectionCursor