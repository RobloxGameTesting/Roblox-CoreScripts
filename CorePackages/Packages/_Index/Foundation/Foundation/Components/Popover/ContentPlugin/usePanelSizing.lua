local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Constants = require(Foundation.Constants)
local Types = require(Foundation.Providers.StudioPanels.Types)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local React = require(parent.React)
local positioning = require(script.Parent.Parent.positioning)

local SHADOW_SIZE = Constants.SHADOW_SIZE

local function useConnectSignals(instance, propertyNames, ref) -- 1 equivalent call inferred from this helper
	React.useLayoutEffect(function()
		local connections = {}
		if instance ~= nil then
			for _, propertyName in propertyNames do
				local propertyChangedSignal = instance:GetPropertyChangedSignal(propertyName)
				connections[propertyName] = propertyChangedSignal:Connect(if type(ref) == "table" then function()
					ref.current()
				end else ref)
			end
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { instance, ref })
end

local function usePanelSizing(p, p2, guiObject, value: number?, p3)
	local state, setState = React.useBinding(UDim2.new())
	local state2, setState2 = React.useBinding(UDim2.new())

	local ref = React.useRef(nil)
	local ref2 = React.useRef(function() end)

	local current = React.useCallback(function()
		if not guiObject then
			return
		end

		local absoluteSize = guiObject.AbsoluteSize

		local v = if type(p) == "table" then p.position else p
		local offset = if type(p) == "table" then p.offset else 0
		local offset2 = 0
		if type(p2) == "table" then
			offset2 = p2.offset
		end

		local popoverBounds = positioning.calculatePopoverBounds(v, offset, offset2, value or 0, absoluteSize)
		local sizeAsync = popoverBounds + Vector2.new(SHADOW_SIZE * 2, SHADOW_SIZE * 2)

		setState2(UDim2.fromOffset(absoluteSize.X, absoluteSize.Y))
		setState(UDim2.fromOffset(sizeAsync.X, sizeAsync.Y))

		local _absolutePosition = guiObject.AbsolutePosition

		if p3 then
			if ref.current then
				task.cancel(ref.current)
			end
			ref.current = task.spawn(function()
				p3.setSizeAsync(sizeAsync)
			end)
		end
	end, { guiObject, p, p2, value, p3 })

	ref2.current = current
	useConnectSignals(guiObject, { "AbsoluteSize" }, ref2) -- inferred equivalent call

	React.useLayoutEffect(function()
		current()
	end, { current })

	React.useEffect(function()
		return function()
			if ref.current then
				task.cancel(ref.current)
			end
		end
	end, {})

	return state, state2
end

return usePanelSizing