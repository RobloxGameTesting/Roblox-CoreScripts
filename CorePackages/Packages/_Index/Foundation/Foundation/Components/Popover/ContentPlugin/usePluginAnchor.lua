local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local OverlayContext = require(Foundation.Providers.Overlay.OverlayContext)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useUniqueWidget = require(Foundation.Providers.StudioWidgets.useUniqueWidget)

local function usePluginAnchor(current, uri)
	local overlay = React.useContext(OverlayContext)
	local isVirtual = current ~= nil and typeof(current) ~= "Instance"

	local ref = React.useRef(nil)
	if not isVirtual and typeof(current) == "Instance" then
		ref.current = current
	end

	local current2, setCurrent = React.useState(nil)
	local ref2 = React.useRef(nil)
	ref2.current = current2

	local ref3 = React.useCallback(function(p)
		setCurrent(p)
	end, { setCurrent })

	local uniqueWidget = useUniqueWidget({
		forwardRef = if isVirtual then ref2 else ref,
	})

	local state, setState = React.useState(Vector2.zero)
	local state2, setState2 = React.useState(Vector2.one)
	local state3, setState3 = React.useState(Vector2.zero)

	React.useLayoutEffect(function()
		if not isVirtual or current == nil then
			return
		end

		local current3 = current
		local function updateFromAnchor() -- 1 equivalent call inferred from this helper
			setState(current3.AbsolutePosition)
			setState2(current3.AbsoluteSize)
		end
		updateFromAnchor() -- inferred equivalent call

		local absolutePositionChangedConnection = current3:GetPropertyChangedSignal("AbsolutePosition")
			:Connect(updateFromAnchor)
		local absoluteSizeChangedConnection = current3:GetPropertyChangedSignal("AbsoluteSize")
			:Connect(updateFromAnchor)

		return function()
			absolutePositionChangedConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { current, isVirtual })

	React.useLayoutEffect(function()
		if isVirtual then
			overlay.requestOverlay()
		end
	end, { overlay.requestOverlay, isVirtual })

	React.useLayoutEffect(function()
		if not isVirtual then
			return
		end

		local instance = overlay.instance
		if instance == nil or not instance:IsA("GuiObject") then
			setState3(Vector2.zero)
			return
		end

		local function updateOffset() -- 1 equivalent call inferred from this helper
			setState3(instance.AbsolutePosition)
		end
		updateOffset() -- inferred equivalent call

		local absolutePositionChangedConnection = instance:GetPropertyChangedSignal("AbsolutePosition")
			:Connect(updateOffset)
		return function()
			absolutePositionChangedConnection:Disconnect()
		end
	end, { overlay.instance, isVirtual })

	local flag = current ~= nil and (not isVirtual or overlay.instance ~= nil)

	local portal
	if isVirtual and overlay.instance then
		local element = React.createElement(View, {
			Position = UDim2.fromOffset(state.X - state3.X, state.Y - state3.Y),
			Size = UDim2.fromOffset(state2.X, state2.Y),
			Visible = true,
			ref = ref3,
		})

		portal = ReactRoblox.createPortal(element, overlay.instance)
	end

	return {
		uri = if uri ~= nil then uri else uniqueWidget.uri,
		element = portal,
		isVirtual = isVirtual,
		isReady = uri ~= nil or flag,
	}
end

return usePluginAnchor