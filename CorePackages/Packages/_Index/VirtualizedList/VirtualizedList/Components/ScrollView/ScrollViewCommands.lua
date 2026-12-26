-- 3 of 3 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)

local React = require(Packages.React)

return {
	default = {
		flashScrollIndicators = function(_)
			warn("flashScrollIndicators not implemented")
		end,
		scrollTo = function(viewRef, x: number, y: number, animated: boolean)
			if animated then
				viewRef._nativeRef.animateScrollTo(x, y)
			else
				viewRef._nativeRef.current.CanvasPosition = Vector2.new(x, y)
			end
		end,
		scrollToEnd = function(viewRef, animated: boolean)
			local x
			if viewRef._nativeRef.current.ScrollingDirection == Enum.ScrollingDirection.Y then
				x = 0
			else
				x = viewRef._nativeRef.current.AbsoluteCanvasSize.X
			end
			local y
			if viewRef._nativeRef.current.ScrollingDirection == Enum.ScrollingDirection.Y then
				y = viewRef._nativeRef.current.AbsoluteCanvasSize.Y
			else
				y = 0
			end

			if animated then
				viewRef._nativeRef.animateScrollTo(x, y)
			else
				viewRef._nativeRef.current.CanvasPosition = Vector2.new(x, y)
			end
		end,
		zoomToRect = function(_, _, _: boolean?)
			warn("zoomToRect not implemented")
		end,
	},
}