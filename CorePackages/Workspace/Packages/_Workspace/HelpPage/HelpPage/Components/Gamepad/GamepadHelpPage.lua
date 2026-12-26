local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Display = require(parent.Display)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local ActionText = require(Package.Components.Common.ActionText)
local GamepadList = require(Package.Components.Gamepad.GamepadList)
local DiagramLayoutView = require(Package.Components.Common.DiagramLayoutView)
local Constants = require(Package.Constants)
local useKeybinds = require(Package.Hooks.useKeybinds)
local SignalsReact = require(parent.SignalsReact)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)

local function getGamepadInput(p, isSpatial: boolean, platform) -- 1 equivalent call inferred from this helper
	local gamepadInput = p.gamepadInput
	if gamepadInput == nil then
		return nil
	end

	local input
	if FFlagHelpPageCCL and isSpatial and gamepadInput.spatialGamepadInput ~= nil then
		input = gamepadInput.spatialGamepadInput
	else
		input = gamepadInput.input
	end
	if input == nil then
		if isSpatial then
			return gamepadInput.spatialGamepadInput
		elseif Constants.HELP_PAGE.GAMEPAD_PLAYSTATION_PLATFORMS[platform] then
			return gamepadInput.playstationInput
		end
		input = gamepadInput.xboxInput
	end

	return input
end

local function getAbilitySlot(text: string): number? -- 1 equivalent call inferred from this helper
	return tonumber(string.match(text, "^AbilityAction(%d+)$"))
end

local function getResolvedControls(controls, isSpatial: boolean, platform)
	local resolvedControls = {}
	local controlsByAbilitySlot = {}

	local function addControl(p)
		local gamepadInput = getGamepadInput(p, isSpatial, platform) -- inferred equivalent call
		if gamepadInput == nil then
			return
		end

		for _, v in ipairs(gamepadInput) do
			if isSpatial and Constants.HELP_PAGE.GAMEPAD_ICON_MAP_SPATIAL[v] == nil then
				continue
			end

			local input = { v }
			local text = tostring(v)
			local resolvedControl = resolvedControls[text]

			if resolvedControl == nil then
				local resolvedControl2 = {
					label = p.label,
					gamepadInput = { input = input },
					actionLabels = {
						{
							label = p.label,
							disabled = p.disabled,
						},
					},
				}
				resolvedControls[text] = resolvedControl2
			else
				table.insert(resolvedControl.actionLabels, {
					label = p.label,
					disabled = p.disabled,
				})
			end
		end
	end

	for k, control in controls do
		local abilitySlot = getAbilitySlot(k) -- inferred equivalent call
		if abilitySlot == nil then
			addControl(control)
		else
			controlsByAbilitySlot[abilitySlot] = control
		end
	end

	local keys = {}
	for key in controlsByAbilitySlot do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in ipairs(keys) do
		addControl(controlsByAbilitySlot[key])
	end

	return resolvedControls
end

local function GamepadHelpPage(props)
	local platform = if props.getPlatform then props.getPlatform() else UserInputService:GetPlatform()
	local deviceOrientation = useDeviceOrientation()
	local controls = useKeybinds().controls
	local tokens = useTokens()
	local state, setState = React.useState(math.huge)
	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(nil)
	local signalState = SignalsReact.useSignalState(Display.GetDisplayStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getViewportSize)
	local isPortrait = not props.isSpatial
		and (
			signalState2.X < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_X
			or signalState2.Y < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_Y
		)
		and deviceOrientation == DeviceOrientationMode.Portrait

	local controls2, controls3, controls4 = React.useMemo(function()
		local controls2 = {}
		local controls3 = {}
		local controls4 = {}

		if FFlagHelpPageCCL then
			for k, resolvedControl in pairs(getResolvedControls(controls, props.isSpatial, platform)) do
				local input = resolvedControl.gamepadInput.input

				if input ~= nil and #input > 0 then
					local entry = Constants.HELP_PAGE.GAMEPAD_LAYOUT_ORDER[input[1]]
					if entry <= Constants.HELP_PAGE.GAMEPAD_CUTOFFS.LEFT_COL then
						controls2[k] = resolvedControl
					else
						controls4[k] = resolvedControl
					end
				end
			end
			return controls2, controls3, controls4
		end

		for k, control in controls do
			if control.gamepadInput == nil then
				continue
			end

			local gamepadInput = control.gamepadInput
			local input = gamepadInput.input

			if input == nil then
				if props.isSpatial then
					input = gamepadInput.spatialGamepadInput
				elseif Constants.HELP_PAGE.GAMEPAD_PLAYSTATION_PLATFORMS[platform] then
					input = gamepadInput.playstationInput
				else
					input = gamepadInput.xboxInput
				end
			end

			if input ~= nil and #input > 0 then
				local entry = Constants.HELP_PAGE.GAMEPAD_LAYOUT_ORDER[input[1]]

				if entry <= Constants.HELP_PAGE.GAMEPAD_CUTOFFS.LEFT_COL then
					controls2[k] = control
				elseif
					entry <= Constants.HELP_PAGE.GAMEPAD_CUTOFFS.BOTTOM_RIGHT_COL
					and Constants.HELP_PAGE.GAMEPAD_PLAYSTATION_PLATFORMS[platform]
				then
					controls3[k] = control
				else
					controls4[k] = control
				end
			end
		end

		return controls2, controls3, controls4
	end, if FFlagHelpPageCCL then { controls, platform, props.isSpatial } else { controls })

	local element = React.createElement("ImageLabel", {
		Name = "GamepadImage",
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Image = props.isSpatial and "rbxasset://textures/ui/Gamepad/VRController.png"
			or "rbxasset://textures/ui/Gamepad/Controller@3x.png",
		BackgroundTransparency = 1,
	})

	local udim = React.useMemo(
		function(): UDim
			if
				not props.isSpatial
				and (
					signalState2.X < Constants.HELP_PAGE.TOUCH_OFFSETS.SMALL_SCREEN_CUTOFF_X
					or signalState2.Y < Constants.HELP_PAGE.GAMEPAD_SIZES.NO_PADDING_CUTOFF_Y
				)
			then
				return UDim.new(0, 0)
			end

			return UDim.new(0, tokens.Size.Size_2400)
		end,
		if FFlagHelpPageCCL then { signalState2, props.isSpatial, tokens.Size.Size_2400 } else { signalState2 }
	)

	local v, v2, v3, v4, v5, v6 = React.useMemo(
		function()
			if props.isSpatial and not FFlagHelpPageCCL then
				return Vector2.new(1, 0.5), UDim2.new(
					Constants.HELP_PAGE.GAMEPAD_SIZES.LEFT_COL_SCALE,
					0,
					0,
					state * Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_VR * 0.5
						/ Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_ASPECT_RATIO
				), Vector2.new(0, 0.5), UDim2.new(
					Constants.HELP_PAGE.GAMEPAD_SIZES.RIGHT_COL_SCALE_VR,
					0,
					0,
					state * Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_VR * 0.5
						/ Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_ASPECT_RATIO
				), Constants.HELP_PAGE.GAMEPAD_SIZES.COL_SCALE_VR, Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_VR
			elseif isPortrait then
				return Vector2.new(0, 0), UDim2.fromOffset(
					0,
					state * Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_PORTRAIT
						/ Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_ASPECT_RATIO
				), Vector2.new(1, 0), UDim2.new(
					1,
					0,
					0,
					state * Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_PORTRAIT
						/ Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_ASPECT_RATIO
				), Constants.HELP_PAGE.GAMEPAD_SIZES.COL_SCALE_PORTRAIT, Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_PORTRAIT
			end
			local product = state * Constants.HELP_PAGE.GAMEPAD_SIZES.LEFT_COL_SCALE
			local product2 = state * (1 - Constants.HELP_PAGE.GAMEPAD_SIZES.RIGHT_COL_SCALE)

			local v = 1

			if
				state2 ~= nil
				and state3 ~= nil
				and state2.X > 0
				and state3.X > 0
				and (product < state2.X or product2 < state3.X)
			then
				v = math.min(product / state2.X, product2 / state3.X)
			end

			return
				Vector2.new(1, 0),
				UDim2.fromScale(Constants.HELP_PAGE.GAMEPAD_SIZES.LEFT_COL_SCALE, 0),
				Vector2.new(0, 0),
				UDim2.fromScale(Constants.HELP_PAGE.GAMEPAD_SIZES.RIGHT_COL_SCALE, 0),
				v,
				Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_MULTIPLIER_DEFAULT
		end,
		if FFlagHelpPageCCL then {
			state,
			props.isSpatial,
			isPortrait,
			state2,
			state3,
		} else { signalState2, state, props.isSpatial }
	)

	local columnWidth
	if FFlagHelpPageCCL and isPortrait then
		columnWidth = Constants.HELP_PAGE.GAMEPAD_SIZES.COL_SIZE_PORTRAIT
	elseif FFlagHelpPageCCL then
		columnWidth = Constants.HELP_PAGE.GAMEPAD_SIZES.COL_SIZE
	end

	if FFlagHelpPageCCL then
		return React.createElement(DiagramLayoutView, {
			layout = {
				leftAnchor = v,
				leftPosition = v2,
				rightAnchor = v3,
				rightPosition = v4,
				columnWidth = columnWidth,
				columnTopPadding = UDim.new(0, tokens.Padding.Large),
				columnScale = v5,
				diagramSize = Vector2.new(
					state * v6,
					state * v6 / Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_ASPECT_RATIO
				),
				diagramOffsetY = nil,
				topPadding = udim,
				bottomPadding = nil,
			},
			left = React.createElement(GamepadList, {
				controls = controls2,
				layoutOrderReversed = false,
				addBlankIcon = false,
				isSpatial = props.isSpatial,
				platform = platform,
			}),
			right = React.createElement(GamepadList, {
				controls = controls4,
				layoutOrderReversed = true,
				addBlankIcon = false,
				isSpatial = props.isSpatial,
				platform = platform,
			}),
			diagram = element,
			testId = "Gamepad",
			diagramTestId = "VRGamepadInstructions",
			onSizeChanged = function(guiObject)
				setState(guiObject.AbsoluteSize.X)
			end,
			onLeftSizeChanged = function(guiObject)
				if state2 == nil then
					setState2(guiObject.AbsoluteSize)
				end
			end,
			onRightSizeChanged = function(guiObject)
				if state3 == nil then
					setState3(guiObject.AbsoluteSize)
				end
			end,
		})
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		padding = { top = udim },
		onAbsoluteSizeChanged = function(guiObject)
			setState(guiObject.AbsoluteSize.X)
		end,
	}, {
		LeftColContainer = React.createElement(View, {
			tag = "auto-xy padding-top-large",
			AnchorPoint = v,
			Position = v2,
			scale = v5,
			onAbsoluteSizeChanged = function(guiObject)
				if state2 == nil then
					setState2(guiObject.AbsoluteSize)
				end
			end,
		}, {
			LeftCol = React.createElement(GamepadList, {
				controls = controls2,
				layoutOrderReversed = false,
				addBlankIcon = false,
				isSpatial = props.isSpatial,
				platform = platform,
			}),
		}),
		ImageComponentContainer = React.createElement(View, {
			Position = UDim2.fromScale(0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0),

			Size = UDim2.fromOffset(
				state * v6,
				state * v6 / Constants.HELP_PAGE.GAMEPAD_SIZES.IMAGE_ASPECT_RATIO
			),
			testId = "VRGamepadInstructions",
		}, { ImageComponent = element }),
		RightColContainer = React.createElement(View, {
			tag = "auto-xy padding-top-large",
			AnchorPoint = v3,
			Position = v4,
			scale = v5,
			onAbsoluteSizeChanged = function(guiObject)
				if state3 == nil then
					setState3(guiObject.AbsoluteSize)
				end
			end,
		}, {
			RightCol = React.createElement(
				View,
				{ tag = "col auto-xy" },
				{
					TopRightColContainer = React.createElement(
						View,
						{ tag = "auto-xy", LayoutOrder = 1 },
						{
							TopRightCol = React.createElement(GamepadList, {
								controls = controls4,
								layoutOrderReversed = true,
								addBlankIcon = false,
								isSpatial = props.isSpatial,
								platform = platform,
							}),
						}
					),
					BottomRightColContainer = React.createElement(
						View,
						{ tag = "auto-xy", LayoutOrder = 2 },
						{
							BottomRightCol = React.createElement(GamepadList, {
								controls = controls3,
								layoutOrderReversed = true,
								addBlankIcon = true,
								isSpatial = props.isSpatial,
								platform = platform,
							}),
						}
					),
				}
			),
		}),
	})
end

return React.memo(GamepadHelpPage)