local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Divider = Foundation.Divider
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local PlayerContextualMenuStore = require(Package.Common.PlayerContextualMenuStore)
local PlayerContextMenuHeader = require(Package.Components.Presentation.PlayerContextMenuHeader)
local MenuActionRow = require(Package.Components.Presentation.MenuActionRow)
local usePreferredBackgroundStyle = require(Package.Hooks.usePreferredBackgroundStyle)
local Constants = require(Package.Common.Constants)

local useSlideOpenCloseAnimation = require(Package.Hooks.useSlideOpenCloseAnimation)
local useSlideOpenCloseAnimation2 = useSlideOpenCloseAnimation.useSlideOpenCloseAnimation
local MENU_SLIDE_CONFIG = useSlideOpenCloseAnimation.MENU_SLIDE_CONFIG
local MENU_ZOOM_CLOSED_SCALE = useSlideOpenCloseAnimation.MENU_ZOOM_CLOSED_SCALE

local backgroundStyle = { Color3 = Color3.new(0, 0, 0), Transparency = 1 }
local stateLayer = { affordance = StateLayerAffordance.None }

local function fn() end

local function isPositionInsideGuiObject(guiObject, position: Vector3): boolean -- 4 equivalent calls inferred from this helper
	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize
	return position.X >= absolutePosition.X
		and position.X <= absolutePosition.X + absoluteSize.X
		and position.Y >= absolutePosition.Y
		and position.Y <= absolutePosition.Y + absoluteSize.Y
end

local function isPositionOnMenu(current, position: Vector3): boolean
	if isPositionInsideGuiObject(current, position) then -- inferred equivalent call
		return true
	end
	for _, guiObject in current:GetDescendants() do
		if guiObject:IsA("GuiObject") and guiObject.Visible and isPositionInsideGuiObject(guiObject, position) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function isPositionOnRow(anchorRow, position: Vector3): boolean
	if not isPositionInsideGuiObject(anchorRow, position) then -- inferred equivalent call
		return false
	end
	local parent = anchorRow.Parent
	while parent ~= nil and parent:IsA("GuiObject") do
		local parent2 = parent
		if parent2.ClipsDescendants and not isPositionInsideGuiObject(parent2, position) then -- inferred equivalent call
			return false
		end
		parent = parent2.Parent
	end
	return true
end

local function isGamepad(): boolean -- 1 equivalent call inferred from this helper
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end

local function PlayerContextualMenuView(props)
	local current = SignalsReact.useSignalState(PlayerContextualMenuStore.getMenuData)
	local tokens = useTokens()
	local backgroundStyle2 = usePreferredBackgroundStyle(tokens.Color.OverMedia.OverMedia_100)

	local ref = React.useRef(current)
	if current ~= nil then
		ref.current = current
	end

	local slideOpenCloseAnimation = useSlideOpenCloseAnimation2(
		current ~= nil,
		MENU_SLIDE_CONFIG,
		if current then current.player.UserId else nil
	)

	local isInteractable = current ~= nil
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local contextActionServiceOverride = props.contextActionServiceOverride
	local v = if props.isGamepadOverride ~= nil then props.isGamepadOverride else isGamepad() -- inferred equivalent call
	React.useEffect(function()
		if not props.isSmallTouchDevice or not isInteractable then
			return function() end
		end

		local v = contextActionServiceOverride or ContextActionService
		v:BindCoreAction(
			"RbxPlayerListReskinGamepadMenuClose",
			function(_, userInputState, _)
				if userInputState ~= Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Pass
				end
				PlayerContextualMenuStore.closeContextMenu()
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.KeyCode.ButtonB
		)
		return function()
			v:UnbindCoreAction("RbxPlayerListReskinGamepadMenuClose")
		end
	end, { isInteractable, props.isSmallTouchDevice, contextActionServiceOverride })

	local userInputServiceOverride = props.userInputServiceOverride
	React.useEffect(function()
		if not isInteractable then
			return function() end
		end

		local inputBeganConnection = (userInputServiceOverride or UserInputService).InputBegan:Connect(function(input)
			local userInputType = input.UserInputType
			if userInputType ~= Enum.UserInputType.Touch and userInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			local current = ref2.current
			if current ~= nil and isPositionOnMenu(current, input.Position) then
				return
			end

			if not props.isSmallTouchDevice then
				local anchorRow = PlayerContextualMenuStore.getAnchorRow()
				if anchorRow ~= nil and isPositionOnRow(anchorRow, input.Position) then
					return
				end
			end
			PlayerContextualMenuStore.closeContextMenu()
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { isInteractable, userInputServiceOverride, props.isSmallTouchDevice })

	React.useEffect(function()
		if not props.isSmallTouchDevice or not isInteractable or not v then
			return function() end
		end
		if ref3.current then
			GuiService.SelectedCoreObject = ref3.current
		end
		return function() end
	end, { isInteractable, props.isSmallTouchDevice, v })

	local scale = React.useMemo(function()
		if not props.isSmallTouchDevice then
			return nil
		end
		return slideOpenCloseAnimation.offset:map(function(value: number)
			return 1 + (MENU_ZOOM_CLOSED_SCALE - 1) * value
		end)
	end, { props.isSmallTouchDevice, slideOpenCloseAnimation.offset })

	local transparency = React.useMemo(function()
		if not props.isSmallTouchDevice then
			return nil
		end
		local transparency = tokens.Color.Stroke.Default.Transparency
		return slideOpenCloseAnimation.offset:map(function(value: number)
			return transparency + (1 - transparency) * value
		end)
	end, { props.isSmallTouchDevice, slideOpenCloseAnimation.offset, tokens.Color.Stroke.Default.Transparency })

	if not slideOpenCloseAnimation.shouldMount then
		return nil
	end
	local refCurrent = ref.current
	if refCurrent == nil then
		return nil
	end

	local anchorPosition = refCurrent.anchorPosition
	local vector2 = Vector2.new(0.5, 0.5)
	local udim = UDim2.fromScale(0.5, 0.5)
	if not props.isSmallTouchDevice and anchorPosition ~= nil then
		vector2 = Vector2.new(1, 0)
		udim = UDim2.fromOffset(anchorPosition.X - 8, anchorPosition.Y)
	end

	local children = {
		Header = React.createElement(PlayerContextMenuHeader, {
			header = refCurrent.header,
			player = refCurrent.player,
			layoutOrder = 1,
		}),
		HeaderDivider = React.createElement(Divider, { LayoutOrder = 2 }),
	}

	for i, item in ipairs(refCurrent.items) do
		children[`Action_{tostring(item.key)}`] = React.createElement(MenuActionRow, {
			item = item,
			layoutOrder = 2 + i,
			isInteractable = isInteractable,
			rowRef = if i == 1 then ref3 else nil,
		})
	end

	local xOffset = Constants.CONTEXT_MENU_WIDTH * tokens.Config.UI.Scale

	local clone

	if props.isSmallTouchDevice then
		clone = table.clone(children)
		clone.UIScale = React.createElement("UIScale", { Scale = scale })
		clone.UIStroke = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = tokens.Color.Stroke.Default.Color3,
			Transparency = transparency,
			Thickness = tokens.Stroke.Standard,
		})
	else
		clone = {
			SlideOffset = React.createElement(View, {
				Position = slideOpenCloseAnimation.position,
				Size = UDim2.fromOffset(xOffset, 0),
				tag = "col align-x-left gap-xxsmall auto-y padding-small stroke-standard stroke-default radius-large",
				backgroundStyle = backgroundStyle2,
			}, children),
		}
	end

	return React.createElement(View, {
		ZIndex = 10,
		tag = "size-full",
		backgroundStyle = backgroundStyle,
		selection = Constants.NOT_SELECTABLE,
	}, {
		Backdrop = React.createElement(View, {
			tag = "size-full",
			ZIndex = 1,
			backgroundStyle = backgroundStyle,
			onActivated = if props.isSmallTouchDevice and isInteractable then fn else nil,
			stateLayer = stateLayer,
			selection = Constants.NOT_SELECTABLE,
		}),

		Menu = React.createElement(View, {
			AnchorPoint = vector2,
			Position = udim,
			Size = UDim2.fromOffset(xOffset, 0),
			ZIndex = 2,
			Visible = true,
			ref = ref2,
			GroupTransparency = if props.isSmallTouchDevice then slideOpenCloseAnimation.offset else nil,
			selectionGroup =
				if props.isSmallTouchDevice and isInteractable then Constants.CONSOLE_FOCUS_ISOLATE else nil,
			selection = Constants.NOT_SELECTABLE,
			tag = {
				["auto-y clip"] = not props.isSmallTouchDevice,
				["col align-x-left gap-xxsmall auto-y padding-small radius-large"] = props.isSmallTouchDevice,
			},
			backgroundStyle = if props.isSmallTouchDevice then backgroundStyle2 else nil,
			onActivated = if props.isSmallTouchDevice then nil else fn,
			stateLayer = if props.isSmallTouchDevice then nil else stateLayer,
			testId = "player-context-menu",
		}, clone),
	})
end

return React.memo(PlayerContextualMenuView)