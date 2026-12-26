local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local CanvasContext = require(Graphing.CanvasContext)
local Types = require(Graphing.Types)

local function useViewportBinding(callback, items)
	local canvas = React.useContext(CanvasContext)
	local viewportRectGetter = canvas.viewportRectGetter

	local list = { viewportRectGetter }
	if items then
		for _, item in items do
			table.insert(list, item)
		end
	end

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			viewportRectGetter(p)
			return callback(canvas)
		end)
	end, list)

	return SignalsReact.useSignalBinding(computed)
end

local function useViewportVisibility(callback, items)
	local canvas = React.useContext(CanvasContext)
	local viewportRectGetter = canvas.viewportRectGetter

	local list = { viewportRectGetter }
	if items then
		for _, item in items do
			table.insert(list, item)
		end
	end

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			viewportRectGetter(p)
			return callback(canvas)
		end)
	end, list)

	return SignalsReact.useSignalState(computed)
end

return {
	useViewportBinding = useViewportBinding,
	useViewportVisibility = useViewportVisibility,
}