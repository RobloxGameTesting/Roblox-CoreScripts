local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Logger = require(Foundation.Utility.Logger)
local React = require(parent.React)

local CursorType = require(Foundation.Enums.CursorType)

local Types = require(Foundation.Components.Types)

local context = React.createContext({
	refCache = {},
	setMountedCursors = function(_)
		Logger:warning("No Cursor Provider found")
	end,
	getCursor = function(_)
		Logger:warning("No Cursor Provider found")
	end,
})

return context