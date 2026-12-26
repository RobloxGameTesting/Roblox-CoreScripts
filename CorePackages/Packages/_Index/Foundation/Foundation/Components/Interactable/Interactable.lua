local Foundation = script:FindFirstAncestor("Foundation")

local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local blendColors = require(Foundation.Utility.blendColors)
local getOriginalBackgroundStyle = require(script.Parent.getOriginalBackgroundStyle)
local getStateLayerStyle = require(script.Parent.getStateLayerStyle)
local joinBindables = require(Foundation.Utility.joinBindables)
local mapBindable = require(Foundation.Utility.mapBindable)
local useCursor = require(Foundation.Providers.Cursor.useCursor)
local useGuiControlState = require(Foundation.Utility.Control.useGuiControlState)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local StateLayerMode = require(Foundation.Enums.StateLayerMode)

local ControlState = require(Foundation.Enums.ControlState)

local options = {
	component = "ImageButton",
	isDisabled = false,
}

local color = Color3.fromRGB(163, 162, 165)

local function Interactable(p, p2)
	local result = withDefaults(p, options)
	local ref = React.useRef(nil)
	local tokens = useTokens()
	local cursor = useCursor(result.cursor)
	local controlState, setControlState = React.useBinding(ControlState.Initialize)
	local ref2 = React.useRef(nil)

	local callback = React.useCallback(function(p)
		if controlState:getValue() == ControlState.Default and ref.current ~= nil then
			local backgroundColor = ref.current:GetStyled("BackgroundColor3")
			local backgroundTransparency = ref.current:GetStyled("BackgroundTransparency")
			if backgroundColor ~= color or backgroundTransparency ~= 0 then
				ref2.current = {
					Color3 = backgroundColor,
					Transparency = backgroundTransparency,
				}
			end
		end
		setControlState(p)
		if result.onStateChanged ~= nil then
			result.onStateChanged(p)
		end
	end, { result.onStateChanged })

	local originalBackgroundStyle = React.useMemo(function()
		return getOriginalBackgroundStyle(result.BackgroundColor3, result.BackgroundTransparency)
	end, { result.BackgroundColor3, result.BackgroundTransparency })

	local callback2 = React.useCallback(
		function(p, p3, p4, p5)
			if
				p == ControlState.Initialize
				or p == ControlState.Default
				or p == ControlState.Disabled
				or p5 == StateLayerAffordance.None
			then
				return p3
			end

			local state = {
				Color3 = p3.Color3,
				Transparency = p3.Transparency,
			}

			if p3.Color3 == nil then
				state.Color3 = if ref2.current then ref2.current.Color3 else nil
			end

			if p3.Transparency == nil then
				state.Transparency = if ref2.current then ref2.current.Transparency else nil
			end

			local stateLayerStyle = getStateLayerStyle(tokens, p4, p)

			return blendColors(state, stateLayerStyle)
		end,
		{
			tokens,
			result.BackgroundColor3,
			result.BackgroundTransparency,
		}
	)

	local joinedBindables = React.useMemo(
		function()
			return joinBindables({
				controlState = controlState,
				backgroundStyle = originalBackgroundStyle,
				mode = if result.stateLayer then result.stateLayer.mode else nil,
				affordance = if result.stateLayer then result.stateLayer.affordance else nil,
			}, function(data)
				return callback2(data.controlState, data.backgroundStyle, data.mode, data.affordance)
			end)
		end,
		{
			originalBackgroundStyle,
			controlState,
			callback2,
			if result.stateLayer then result.stateLayer.mode else nil,
			if result.stateLayer then result.stateLayer.affordance else nil,
		}
	)

	local ref3 = useGuiControlState(ref, callback)

	React.useImperativeHandle(p2, function()
		return ref.current
	end, {})

	local v = {
		BackgroundColor3 = mapBindable(joinedBindables, function(p)
			return p.Color3
		end),
		BackgroundTransparency = mapBindable(joinedBindables, function(p)
			return p.Transparency
		end),
		Active = not result.isDisabled,
		Interactable = not result.isDisabled,
		[React.Event.Activated] = if not result.isDisabled then result.onActivated else nil,
		[React.Event.SecondaryActivated] = if not result.isDisabled then result.onSecondaryActivated else nil,
		ref = ref3,
		SelectionImageObject = result.SelectionImageObject or cursor,
	}
	local props = Dash.union(result, v)

	props.component = nil
	props.isDisabled = nil
	props.onActivated = nil
	props.onSecondaryActivated = nil
	props.onStateChanged = nil
	props.stateLayer = nil
	props.cursor = nil

	return React.createElement(result.component, props)
end

return React.memo(React.forwardRef(Interactable))