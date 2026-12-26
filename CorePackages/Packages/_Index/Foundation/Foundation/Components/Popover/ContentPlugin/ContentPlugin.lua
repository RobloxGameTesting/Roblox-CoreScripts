local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)
local PluginPopoverParentContext = require(Foundation.Providers.StudioPanels.PluginPopoverParentContext)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverArrow = require(script.Parent.Parent.PopoverArrow)
local Content = require(script.Parent.Parent.Content)
local PopoverContext = require(script.Parent.Parent.PopoverContext)
local PopoverShadow = require(script.Parent.Parent.PopoverShadow)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local getPanelPosition = require(script.Parent.getPanelPosition)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local usePanel = require(Foundation.Providers.StudioPanels.usePanel)
local usePanelsContext = require(Foundation.Providers.StudioPanels.usePanelsContext)
local useStyleSheet = require(Foundation.Providers.Style.StyleSheetContext).useStyleSheet
local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)
local Logger = require(Foundation.Utility.Logger)
local Radius = require(Foundation.Enums.Radius)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local View = require(Foundation.Components.View)
local elevation = require(Foundation.Providers.Elevation.elevation)
local positioning = require(script.Parent.Parent.positioning)
local useArrowPosition = require(script.Parent.useArrowPosition)
local useElevation = require(Foundation.Providers.Elevation.useElevation)
local useFloating = require(Foundation.Components.Popover.useFloating)
local usePluginAnchor = require(script.Parent.usePluginAnchor)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local isPointInGuiObjectBounds = require(Foundation.Utility.isPointInGuiObjectBounds)

local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope

local Types = require(Foundation.Providers.StudioPanels.Types)

local shadowSize = if Flags.FoundationPluginShadowSize then Constants.PLUGIN_SHADOW_SIZE else Constants.SHADOW_SIZE

local v = {
	side = PopoverSide.Bottom,
	align = PopoverAlign.Center,
	hasArrow = true,
	radius = Radius.Medium,
}

local radiusTags = {
	[Radius.Small] = "radius-small",
	[Radius.Medium] = "radius-medium",
	[Radius.Circle] = "radius-circle",
}

local function PopoverContentPlugin(p, p2)
	local result = withDefaults(p, v)

	local panelsContext = usePanelsContext()
	local pluginPopoverParent = React.useContext(PluginPopoverParentContext)
	local id = pluginPopoverParent.id

	local popover = React.useContext(PopoverContext)
	local styleSheet = useStyleSheet()
	local tokens = useTokens()

	local owner = useElevation(ElevationLayer.Popover, { stackAboveOwner = true })
	local relativeIndex = elevation.getRelativeIndex(owner)

	local state, setState = React.useState(nil)
	local ref = if Flags.FoundationPopoverPluginSettleRenders then React.useRef(nil) else nil

	local v2 = if Flags.FoundationPopoverPluginSettleRenders
		then React.useCallback(function(current)
			ref.current = current
			setState(current)
		end, {})
		else nil

	React.useImperativeHandle(p2, function()
		return state
	end, { state })

	local overlay = useOverlay()

	local popoverPluginContainer = React.useMemo(function()
		local popoverPluginContainer = Instance.new("Frame")
		popoverPluginContainer.Name = "PopoverPluginContainer"
		popoverPluginContainer.BackgroundTransparency = 1
		popoverPluginContainer.BorderSizePixel = 0
		popoverPluginContainer.ClipsDescendants = false
		popoverPluginContainer.Position = UDim2.fromOffset(-10000, -10000)
		return popoverPluginContainer
	end, {})
	React.useEffect(function()
		return function()
			popoverPluginContainer:Destroy()
		end
	end, { popoverPluginContainer })

	local state2, setState2 = React.useBinding(UDim2.new())
	local contentSize, setContentSize = React.useBinding(UDim2.new())
	local state3, setState3 = React.useState(nil)

	local size_200 = tokens.Size.Size_200
	local v3 = size_200 * 1.4142135623730951 / 2
	local backgroundStyle = result.backgroundStyle or tokens.Color.Surface.Surface_100
	local v4 = if result.side then result.side else PopoverSide.Bottom
	local v5 = if result.align then result.align else PopoverAlign.Center
	local offset = if type(v4) == "table" then v4.offset else 0
	local offset2 = if type(v5) == "table" then v5.offset else 0
	local position = if type(v4) == "table" then v4.position else v4
	local position2 = if type(v5) == "table" then v5.position else v5

	local v6 = 0
	if position2 == PopoverAlign.Center then
		v6 = 0.5
	elseif position2 == PopoverAlign.End then
		v6 = 1
	end

	local anchorUri = popover.anchorUri
	local pluginAnchor = usePluginAnchor(popover.anchor, anchorUri)
	local hasArrow = not pluginAnchor.isVirtual and result.hasArrow

	local ready = popover.isOpen and pluginAnchor.isReady and pluginPopoverParent.ready
	local v7 = ready and overlay ~= nil
	local v8 = v7 and state3 == nil

	local v9 = false
	if Flags.FoundationPopoverPluginSettleRenders then
		local state4, setState4 = React.useState(false)
		if result.keepMounted and v7 and not state4 then
			setState4(true)
		end
		v9 = result.keepMounted == true and state4 and not v7
	end

	if Flags.FoundationPopoverPluginSettleRenders then
		React.useLayoutEffect(function()
			if not ready then
				setState3(nil)
			end
		end, { ready })
	else
		React.useEffect(function()
			if not ready then
				setState3(nil)
			end
		end, { ready })
	end

	local callback = React.useCallback(function(guiObject)
		if not Flags.FoundationPopoverRecomputeContentSize and not v8 then
			return
		end
		local absoluteSize = guiObject.AbsoluteSize
		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			setState3(absoluteSize)
		end
	end, { if Flags.FoundationPopoverRecomputeContentSize then nil else v8 })

	local position3 = if Flags.FoundationPopoverPluginSettleRenders
		then React.useMemo(function()
			return getPanelPosition(
				{ position = position, offset = offset },
				{ position = position2, offset = offset2 },
				nil,
				shadowSize,
				if hasArrow then v3 else 0
			)
		end, { position, offset, position2, offset2, hasArrow, v3 })
		else React.useMemo(
			function()
				return getPanelPosition(
					v4,
					result.align or PopoverAlign.Start,
					nil,
					shadowSize,
					if hasArrow then v3 else 0
				)
			end,
			{
				v4,
				result.align,
				hasArrow,
				v3,
			}
		)

	local registerPanelAsync = React.useCallback(
		function(p, p3, callback, p4: number?, p5: string?, flag: boolean?, vector2: Vector2?)
			return panelsContext.registerPopoverAsync(
				p,
				p3,
				callback,
				p4,
				p5,
				flag,
				if Flags.FoundationPopoverPluginPoolReclaim then vector2 else nil
			)
		end,
		{ panelsContext.registerPopoverAsync }
	)

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if not result.onPressedOutside and not ref2.current then
			ref2.current = true
			Logger:warning(
				"PopoverContent rendered in a plugin context without onPressedOutside. In Studio, the QWidget popup will close on focus loss, but the parent's isOpen state will not update. Provide onPressedOutside to stay in sync."
			)
		end
	end, { result.onPressedOutside })

	local onClose = React.useCallback(function()
		if result.onPressedOutside then
			if typeof(popover.anchor) == "Instance" and popover.anchor.GuiState ~= Enum.GuiState.Idle then
				return
			end

			result.onPressedOutside()
		end
	end, { result.onPressedOutside, popover.anchor })

	local depth = if relativeIndex ~= nil then relativeIndex else 0
	local sum
	if Flags.FoundationPopoverPluginPoolReclaim and state3 then
		local popoverBounds = positioning.calculatePopoverBounds(
			position,
			offset,
			offset2,
			if hasArrow then v3 else 0,
			state3
		)
		sum = popoverBounds + Vector2.new(shadowSize * 2, shadowSize * 2)
	end

	local panel = usePanel({
		isOpen = if Flags.FoundationPopoverPluginPoolReclaim then ready and sum ~= nil else ready,
		onClose = onClose,
		anchorUri = pluginAnchor.uri,
		registerPanelAsync = registerPanelAsync,
		position = position3,
		depth = depth,
		parentPopoverId = id,
		isFocusable = result.isFocusable,
		initialSize = if Flags.FoundationPopoverPluginPoolReclaim then sum else nil,
	})

	React.useEffect(function()
		if not panel or not panel.container or not result.onPressedOutside then
			return
		end
		local container = panel.container
		local inputBeganConnection = container.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			if not state then
				return
			end
			local vector2 = Vector2.new(input.Position.X, input.Position.Y)
			if not isPointInGuiObjectBounds(state, vector2) then
				result.onPressedOutside()
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { panel, state, result.onPressedOutside })
	if not Flags.FoundationPopoverPluginSettleRenders then
		React.useLayoutEffect(function()
			if not v8 or state == nil then
				return
			end

			local absoluteSize = state.AbsoluteSize
			if absoluteSize.X > 0 and absoluteSize.Y > 0 then
				setState3(absoluteSize)
			end
		end, { v8, state })
	end

	local v10 = if Flags.FoundationPopoverPluginPoolReclaim
		then nil
		else React.useMemo(function()
			if not state3 then
				return nil
			end

			local popoverBounds = positioning.calculatePopoverBounds(
				position,
				offset,
				offset2,
				if hasArrow then v3 else 0,
				state3
			)
			return popoverBounds + Vector2.new(shadowSize * 2, shadowSize * 2)
		end, { state3, position, offset, offset2, hasArrow, v3 })

	React.useLayoutEffect(
		function()
			local sizeAsync = if Flags.FoundationPopoverPluginPoolReclaim then sum else v10

			if state3 == nil or sizeAsync == nil then
				setContentSize(UDim2.new())
				setState2(UDim2.new())
				return
			end

			setContentSize(UDim2.fromOffset(state3.X, state3.Y))
			setState2(UDim2.fromOffset(sizeAsync.X, sizeAsync.Y))

			if panel then
				panel.setSizeAsync(sizeAsync)
			end
		end,
		{
			state3,
			if Flags.FoundationPopoverPluginPoolReclaim then sum else v10,
			panel,
		}
	)

	React.useLayoutEffect(
		function()
			if v9 and overlay then
				popoverPluginContainer.Visible = false
				popoverPluginContainer.Position = UDim2.fromOffset(-10000, -10000)
				popoverPluginContainer.Parent = overlay
				return
			end

			if not v7 then
				popoverPluginContainer.Parent = nil
				return
			end

			if Flags.FoundationPopoverPluginSettleRenders then
				popoverPluginContainer.Visible = true
			end

			local vector = if Flags.FoundationPopoverPluginPoolReclaim then sum else v10

			if panel and vector then
				popoverPluginContainer.AutomaticSize = Enum.AutomaticSize.None
				popoverPluginContainer.Size = UDim2.fromOffset(vector.X, vector.Y)
				popoverPluginContainer.Position = UDim2.new()
				popoverPluginContainer.Parent = panel.container
			else
				popoverPluginContainer.AutomaticSize = Enum.AutomaticSize.XY
				popoverPluginContainer.Size = UDim2.new()
				popoverPluginContainer.Position = UDim2.fromOffset(-10000, -10000)
				popoverPluginContainer.Parent = overlay
			end
		end,
		{
			v7,
			overlay,
			panel,
			if Flags.FoundationPopoverPluginPoolReclaim then sum else v10,
			popoverPluginContainer,
			v9,
			result.keepMounted,
		}
	)

	if Flags.FoundationPopoverPluginSettleRenders then
		React.useLayoutEffect(function()
			local current = ref.current
			if not v8 or current == nil then
				return
			end

			local absoluteSize = current.AbsoluteSize
			if absoluteSize.X > 0 and absoluteSize.Y > 0 then
				setState3(absoluteSize)
			end
		end, { v8, state })
	end

	local anchor
	if pluginAnchor.isVirtual or typeof(popover.anchor) ~= "Instance" then
		anchor = nil
	else
		anchor = popover.anchor
	end

	local position4 = useArrowPosition(contentSize, position, result.radius, v6, v3, anchor)

	local ready2 = panel ~= nil and (if Flags.FoundationPopoverPluginPoolReclaim then sum else v10) ~= nil
	local v11 = v7 or v9

	local value = React.useMemo(function()
		return {
			id = if panel then panel.popoverId else nil,
			ready = ready2,
		}
	end, { panel, ready2 })

	local portal
	if v11 and popoverPluginContainer then
		portal = ReactRoblox.createPortal(
			React.createElement(React.Fragment, nil, {
				StyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet }),

				Container = React.createElement(View, {
					AutomaticSize = if (if Flags.FoundationPopoverPluginPoolReclaim then sum else v10) == nil
						then Enum.AutomaticSize.XY
						else nil,

					Size =
						if (if Flags.FoundationPopoverPluginPoolReclaim then sum else v10) ~= nil then state2 else nil,

					testId = `{popover.testId}--container`,
				}, {
					Shadow = React.createElement(PopoverShadow, {
						contentSize = contentSize,
						position = UDim2.fromOffset(
							shadowSize / 2,
							shadowSize / 2 + (Flags.FoundationPluginShadowSize and 0 or 2)
						),
						radiusTag = radiusTags[result.radius],
						ZIndex = 1,
						testId = `{popover.testId}--shadow`,
					}),
					Arrow = if hasArrow
						then React.createElement(PopoverArrow, {
							size = size_200,
							position = position4,
							ZIndex = 2,
							backgroundStyle = backgroundStyle,
							testId = `{popover.testId}--arrow`,
						})
						else nil,

					Content = React.createElement(
						View,
						{
							tag = `auto-xy {radiusTags[result.radius]}`,
							Position = UDim2.fromOffset(shadowSize, shadowSize),
							ref = if Flags.FoundationPopoverPluginSettleRenders then v2 else setState,

							onAbsoluteSizeChanged = if not v9 then callback else nil,
							backgroundStyle = backgroundStyle,
							ZIndex = 3,
							testId = `{popover.testId}--content`,
						},
						React.createElement(PluginPopoverParentContext.Provider, { value = value }, {
							Nested = React.createElement(
								ElevationOwnerScope,
								{ owner = owner },
								result.children
							),
						})
					),
				}),
			}),
			popoverPluginContainer
		)
	end

	return React.createElement(React.Fragment, nil, {
		Anchor = pluginAnchor.element,
		Panel = portal,
	})
end

return React.forwardRef(PopoverContentPlugin)