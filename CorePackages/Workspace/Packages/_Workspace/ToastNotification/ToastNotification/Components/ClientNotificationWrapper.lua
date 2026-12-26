local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local RoactUtils = require(parent2.RoactUtils)
local ReactUtils = require(parent2.ReactUtils)
local Cryo = require(parent2.Cryo)

local Foundation = require(parent2.Foundation)
local Toast = Foundation.Toast
local KeyLabel = Foundation.KeyLabel
local View = Foundation.View
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local ControlState = Foundation.Enums.ControlState

local InputTypeConstants = require(parent2.InputType).InputTypeConstants
local useInputType = RoactUtils.Hooks.useInputType
local EventConnection = ReactUtils.EventConnection

local ReactFocusNavigation = require(parent2.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject

local constants = require(parent.constants)

local function ClientNotificationWrapper(props, _)
	local ref = React.useRef(nil)
	local selectionGroup, setSelectionGroup = React.useBinding(false)
	local state, setState = React.useBinding(Enum.SelectionBehavior.Escape)

	local inputType = useInputType()
	local focusGuiObject = useFocusGuiObject()

	local onStateChanged = if props.onHover
		then React.useCallback(function(p)
			props.onHover(
				p == ControlState.Hover or p == ControlState.Pressed or p == ControlState.SelectedPressed
			)
		end, { props.onHover })
		else nil

	local decoded = HttpService:JSONDecode(props.notificationInfo)
	local actions = {}
	if decoded.Buttons then
		for i, button in ipairs(decoded.Buttons) do
			local action = {
				text = button.Text,
				variant = button.ButtonType,
				onActivated = function()
					GuiService:OnNotificationInteraction(props.notificationId, i - 1)
				end,
			}
			table.insert(actions, action)
		end
	end

	return React.createElement(
		View,
		{
			tag = "auto-xy",
			GroupTransparency = if props.transparency ~= nil then props.transparency else nil,
			onStateChanged = onStateChanged,
			stateLayer = { affordance = StateLayerAffordance.None },
			SelectionGroup = selectionGroup,
			SelectionBehaviorUp = state,
			SelectionBehaviorDown = state,
			SelectionBehaviorLeft = state,
			SelectionBehaviorRight = state,
			ref = ref,
		},
		Cryo.Dictionary.join(props.children or {}, {
			Toast = React.createElement(Toast, {
				title = decoded.Title,
				text = decoded.Text,
				icon = decoded.Icon,
				actions = actions,
				width = props.width,
			}),
			KeyLabelView = if inputType == InputTypeConstants.Gamepad and #actions > 0
				then React.createElement(
					View,
					{ tag = "size-1400-1400 padding-medium anchor-top-right position-top-right" },
					{
						EventConnection = React.createElement(EventConnection, {
							event = UserInputService.InputBegan,
							callback = function(input)
								if input.KeyCode == Enum.KeyCode.ButtonB then
									focusGuiObject(nil)
									props.onPause(false)
								end
							end,
						}),
						KeyLabel = React.createElement(KeyLabel, {
							Size = UDim2.fromScale(1, 1),
							keyCode = Enum.KeyCode.ButtonStart,
							holdBehavior = {
								holdTime = constants.MenuButtonPressHoldTime,
								resetTime = constants.MenuButtonPressResetTime,
								onBeginHold = function()
									props.onPause(true)
								end,
								onEndHold = function(flag: boolean)
									if flag then
										if #actions == 1 then
											props.onPause(false)
											actions[1].onActivated()
										else
											setSelectionGroup(true)
											setState(Enum.SelectionBehavior.Stop)
											focusGuiObject(ref.current)
										end
									else
										props.onPause(false)
									end
								end,
							},
						}),
					}
				)
				else nil,
		})
	)
end

return React.memo(React.forwardRef(ClientNotificationWrapper))