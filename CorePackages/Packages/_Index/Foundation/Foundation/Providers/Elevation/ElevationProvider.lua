local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local elevation = require(script.Parent.elevation)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)

local context = React.createContext(nil)
local context2 = React.createContext(nil)

local function ElevationProvider(props)
	local ref = React.useRef({
		[ElevationLayer.Popover] = 0,
		[ElevationLayer.Floating] = 0,
		[ElevationLayer.Drawer] = 0,
		[ElevationLayer.Sheet] = 0,
		[ElevationLayer.Dialog] = 0,
		[ElevationLayer.Notification] = 0,
	})

	local value = React.useMemo(function()
		return {
			acquire = function(layer, p)
				local elevationLayer = elevation.ELEVATION_LAYERS[layer]
				local index = -1
				local zIndex
				local flag = true

				if p.owner then
					zIndex = p.owner.zIndex + 1
					flag = p.owner.zIndex <= elevationLayer.finish
				elseif p.reserve then
					local v = ref.current[layer] or 0
					zIndex = elevationLayer.start + (v + 1) * elevationLayer.step
					ref.current[layer] = v + 1
					index = v
				else
					zIndex = elevationLayer.start
				end

				if flag and zIndex > elevationLayer.finish then
					warn(
						string.format(
							"Layer '%s' capacity exceeded (%d/%d). Capping zIndex at %d.",
							tostring(layer),
							zIndex,
							elevationLayer.finish,
							elevationLayer.finish
						)
					)
					zIndex = elevationLayer.finish
				end

				return { layer = layer, index = index, zIndex = zIndex }
			end,
			peek = function(key)
				return ref.current[key] or 0
			end,
			releaseIfTop = function(key, p: number)
				local v = ref.current[key] or 0

				if p ~= nil and p >= 0 and p == v - 1 then
					ref.current[key] = v - 1
				end
			end,
		}
	end, {})

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function ElevationOwnerScope(props)
	return React.createElement(context2.Provider, { value = props.owner }, props.children)
end

local function useElevationManager()
	local context3 = React.useContext(context)

	if not context3 then
		error("useElevationManager must be used under <ElevationProvider>")
	end

	return context3
end

local function useOwnerToken()
	local context = React.useContext(context2)

	return context
end

return {
	ElevationProvider = ElevationProvider,
	ElevationOwnerScope = ElevationOwnerScope,
	useElevationManager = useElevationManager,
	useOwnerToken = useOwnerToken,
}