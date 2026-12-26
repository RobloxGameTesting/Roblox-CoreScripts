local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local UIBlox = require(parent.UIBlox)
local ModalWindow = UIBlox.App.Dialog.Modal.ModalWindow
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local FillBehavior = Foundation.Enums.FillBehavior
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local wrapForReactPortal = require(script.Parent.Parent.Wrappers.wrapForReactPortal)
local useIsSpatial = Responsive.useIsSpatial

local useAXPartialPageModalFocusHandler = require(script.Parent.useAXPartialPageModalFocusHandler)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local defineFastFlag = game:DefineFastFlag("AXPartialPageModalDockedPadding", false)
local FFlagAXFixAvatarScreenVR = AvatarExperienceFlags.FFlagAXFixAvatarScreenVR
local FFlagAXPartialPageModalBackgroundShim = AvatarExperienceFlags.FFlagAXPartialPageModalBackgroundShim

local defineFastInt = game:DefineFastInt("AXCatalogPartialPageModalBottomInsetMultiplier", 25)

local function selectDeviceOrientation(p)
	return p.DeviceOrientation
end

local function fn(p)
	return p.ScreenSize
end

local function fn2(p)
	return p.GlobalGuiInset and p.GlobalGuiInset.bottom or 0
end

local function AXPartialPageModal(props)
	local tokens = useTokens()
	local result = useSelector(fn)
	local medium = tokens.Margin.Medium
	local udim = UDim.new(0, tokens.Margin.Medium)
	local ref = React.useRef(nil)
	local ref2 = if FFlagAXFixAvatarScreenVR then React.useRef(nil) else nil
	local state, setState

	if FFlagAXFixAvatarScreenVR then
		state, setState = React.useState(Vector2.new(360, 700))
	end

	local result2 = useSelector(fn2)

	local isSpatial = if FFlagAXFixAvatarScreenVR then useIsSpatial() else nil

	local axPartialPageModalFocusHandler = useAXPartialPageModalFocusHandler(ref)

	if FFlagAXFixAvatarScreenVR then
		React.useLayoutEffect(function()
			if not isSpatial then
				return
			end

			local current = ref2.current
			if current == nil then
				return
			end

			local surfaceGui = current:FindFirstAncestorOfClass("SurfaceGui")
			if surfaceGui == nil then
				return
			end
			local function syncSize() -- 1 equivalent call inferred from this helper
				setState(surfaceGui.AbsoluteSize)
			end
			syncSize() -- inferred equivalent call
			local absoluteSizeChangedConnection = surfaceGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSize)

			return function()
				absoluteSizeChangedConnection:Disconnect()
			end
		end, { isSpatial, axPartialPageModalFocusHandler, setState })
	end

	local screenSize = if FFlagAXFixAvatarScreenVR and isSpatial then state else result

	if defineFastFlag then
		if screenSize.X < 540 then
			udim = UDim.new(0, tokens.Margin.Large + result2 * defineFastInt / 100)
		end
	else
		local result3 = useSelector(selectDeviceOrientation)
		local isPortrait = result3 == Responsive.Keys.Portrait
		if isPortrait then
			udim = UDim.new(0, tokens.Margin.Large + result2 * defineFastInt / 100)
		end
	end

	local position
	if props.position then
		position = props.position
	end

	local function fn3()
		local children = {}
		if props.buttonStackProps == nil then
			return {}
		end

		local buttons = props.buttonStackProps.buttons

		for i, _ in ipairs(buttons) do
			local props2 = buttons[i].props
			children[i] = React.createElement(
				View,
				{
					tag = "row gap-small wrap auto-y size-full-0 fill-x",
					key = props2.text or i,
				},
				React.createElement(Button, {
					text = props2.text,
					variant = props2.variant,
					onActivated = props2.onActivated,
					LayoutOrder = props2.layoutOrder or i,
					fillBehavior = FillBehavior.Fill,
					size = props2.size,
				})
			)
		end

		return children
	end

	local function fn4()
		local children = {}
		if props.buttonStackProps == nil then
			return {}
		end

		local buttons = props.buttonStackProps.buttons

		for i, _ in ipairs(buttons) do
			local props2 = buttons[i].props
			children[i] = React.createElement(Button, {
				text = props2.text,
				key = props2.text or i,
				variant = props2.variant,
				width = UDim.new(1, 0),
				onActivated = props2.onActivated,
				LayoutOrder = props2.layoutOrder or i,
				fillBehavior = FillBehavior.Fill,
				size = props2.size,
			})
		end

		return children
	end

	local visible = props.visible == nil or props.visible

	local element

	if FFlagAXPartialPageModalBackgroundShim then
		local partialPageModal = React.createElement(ModalWindow, {
			isFullHeight = false,
			screenSize = screenSize,
			position = position,
			anchorPoint = props.anchorPoint,
		}, {
			ContentContainer = React.createElement(
				View,
				{
					tag = "auto-y col size-full-0 align-x-left padding-x-xxlarge padding-top-xxlarge radius-medium",
					Position = UDim2.new(0, 0, 0, medium),
					backgroundStyle = tokens.Color.Surface.Surface_100,
					padding = { bottom = udim },
					ref = if axPartialPageModalFocusHandler == nil then ref else nil,
					selectionGroup = if axPartialPageModalFocusHandler == nil
						then {
							SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
							SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
							SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
							SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
						}
						else nil,
				},
				{
					Content = React.createElement(
						View,
						{ tag = "auto-y size-full-0" },
						props.children
					),
					Buttons = props.buttonStackProps and React.createElement(View, {
						tag = {
							["col gap-medium auto-y size-full-0 fill-x"] = not props.buttonStackProps.rowLayout,
							["row gap-small auto-y size-full-0 fill-x"] = props.buttonStackProps.rowLayout,
						},
					}, if props.buttonStackProps.rowLayout then fn4() else fn3()),
				}
			),
		})

		if props.hasBackgroundShim == true then
			element = React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5,
				Visible = visible,
				ref = if FFlagAXFixAvatarScreenVR then ref2 else nil,
			}, {
				Scrim = React.createElement("TextButton", {
					Text = "",
					AutoButtonColor = false,
					Selectable = false,
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					ZIndex = 1,
					[React.Event.Activated] = props.onBackgroundPress,
				}),
				SheetLayer = React.createElement("Frame", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
				}, { PartialPageModal = partialPageModal }),
			})
		else
			element = React.createElement("TextButton", {
				Text = "",
				AutoButtonColor = false,
				Selectable = false,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				[React.Event.Activated] = props.onBackgroundPress,
				ZIndex = 5,
				Visible = visible,
				ref = if FFlagAXFixAvatarScreenVR then ref2 else nil,
			}, { PartialPageModal = partialPageModal })
		end
	else
		element = React.createElement("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Selectable = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			[React.Event.Activated] = props.onBackgroundPress,
			ZIndex = 5,
			Visible = visible,
			ref = if FFlagAXFixAvatarScreenVR then ref2 else nil,
		}, {
			PartialPageModal = React.createElement(ModalWindow, {
				isFullHeight = false,
				screenSize = screenSize,
				position = position,
				anchorPoint = props.anchorPoint,
			}, {
				ContentContainer = React.createElement(
					View,
					{
						tag = "auto-y col size-full-0 align-x-left padding-x-xxlarge padding-top-xxlarge radius-medium",
						Position = UDim2.new(0, 0, 0, medium),
						backgroundStyle = tokens.Color.Surface.Surface_100,
						padding = { bottom = udim },
						ref = if axPartialPageModalFocusHandler == nil then ref else nil,
						selectionGroup = if axPartialPageModalFocusHandler == nil
							then {
								SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
								SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
								SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
								SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
							}
							else nil,
					},
					{
						Content = React.createElement(
							View,
							{ tag = "auto-y size-full-0" },
							props.children
						),
						Buttons = props.buttonStackProps and React.createElement(View, {
							tag = {
								["col gap-medium auto-y size-full-0 fill-x"] = not props.buttonStackProps.rowLayout,
								["row gap-small auto-y size-full-0 fill-x"] = props.buttonStackProps.rowLayout,
							},
						}, if props.buttonStackProps.rowLayout then fn4() else fn3()),
					}
				),
			}),
		})
	end

	if axPartialPageModalFocusHandler ~= nil then
		return wrapForReactPortal(element, axPartialPageModalFocusHandler, ref)
	end

	return element
end

return AXPartialPageModal