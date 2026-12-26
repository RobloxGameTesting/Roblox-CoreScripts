local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)

local parent = script.Parent.Parent
local UtilAndTab = require(parent.UtilAndTab)
local InputDebugApi = require(script.Parent.InputDebugApi)
local InputDebugUtils = require(script.Parent.InputDebugUtils)
local InputEnumerationContent = require(script.Parent.InputEnumerationContent)
local InputInspectionContent = require(script.Parent.InputInspectionContent)

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local segments = {
	{ id = "Enumeration", text = "Enumeration" },
	{ id = "Inspection", text = "Inspection" },
}

local options = { Keyboard = {}, Mouse = {}, Gamepad = {} }

local function keepIfEqual(expected) -- 2 equivalent calls inferred from this helper
	return function(p)
		return if InputDebugUtils.deepEqual(p, expected) then p else expected
	end
end

local function MainViewInputDebug(props)
	local inputDebugApi = props.inputDebugApi or InputDebugApi
	local runService = props.runService or RunService

	local state, setState = React.useState("Enumeration")
	local devices, setDevices = React.useState({})
	local state2, setState2 = React.useState(options)
	local state3, onHeightChanged = React.useState(0)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local current = ref.current
		local sizeChangedConnection
		if current then
			local function syncHeight() -- 1 equivalent call inferred from this helper
				onHeightChanged(current.Size.Y.Offset)
			end
			syncHeight() -- inferred equivalent call
			sizeChangedConnection = current:GetPropertyChangedSignal("Size"):Connect(syncHeight)
		end
		return function()
			if sizeChangedConnection then
				sizeChangedConnection:Disconnect()
			end
		end
	end, {})

	React.useEffect(function()
		inputDebugApi.setMonitoringEnabled(true)
		return function()
			inputDebugApi.setMonitoringEnabled(false)
		end
	end, { inputDebugApi })

	React.useEffect(function()
		local function poll() -- 2 equivalent calls inferred from this helper
			if state == "Enumeration" then
				setDevices(keepIfEqual(inputDebugApi.getDevices())) -- inferred equivalent call
			elseif state == "Inspection" then
				setState2(keepIfEqual(inputDebugApi.getStates())) -- inferred equivalent call
			end
		end

		poll() -- inferred equivalent call

		local elapsed = 0
		local heartbeatConnection = runService.Heartbeat:Connect(function(dt: number)
			elapsed += dt
			if state ~= "Enumeration" or elapsed >= 0.5 then
				elapsed = 0
				poll() -- inferred equivalent call
			end
		end)
		return function()
			heartbeatConnection:Disconnect()
		end
	end, { inputDebugApi, runService, state })

	local onActivated = React.useCallback(function(p)
		setState(p)
	end, {})

	local body
	if state == "Enumeration" then
		body = React.createElement(InputEnumerationContent, { devices = devices })
	elseif state == "Inspection" then
		body = React.createElement(InputInspectionContent, {
			keys = state2.Keyboard,
			mice = state2.Mouse,
			gamepads = state2.Gamepad,
		})
	end

	local size = props.size
	return React.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, MainRowPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		UtilAndTab = React.createElement(UtilAndTab, {
			windowWidth = size.X.Offset,
			formFactor = props.formFactor,
			tabList = props.tabList,
			layoutOrder = 1,
			refForParent = ref,
			onHeightChanged = onHeightChanged,
		}),

		Body = state3 > 0 and React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, -state3),
			LayoutOrder = 2,
			BackgroundTransparency = 1,
		}, {
			Foundation = React.createElement(
				Foundation.FoundationProvider,
				{ colorMode = Foundation.Enums.ColorMode.Dark },
				{
					Layout = React.createElement(
						Foundation.View,
						{ tag = "col gap-small size-full" },
						{
							Subtabs = React.createElement(Foundation.SegmentedControl, {
								segments = segments,
								value = state,
								onActivated = onActivated,
								size = Foundation.Enums.InputSize.Small,
								testId = "InputDebugSubtabs",
								LayoutOrder = 1,
							}),
							Content = React.createElement("ScrollingFrame", {
								Size = UDim2.fromScale(1, 0),
								LayoutOrder = 2,
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								ScrollBarThickness = 8,
								VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
								AutomaticCanvasSize = Enum.AutomaticSize.Y,
								CanvasSize = UDim2.new(),
							}, {
								Fill = React.createElement("UIFlexItem", {
									FlexMode = Enum.UIFlexMode.Fill,
								}),
								Body = body,
							}),
						}
					),
				}
			),
		}),
	})
end

return MainViewInputDebug