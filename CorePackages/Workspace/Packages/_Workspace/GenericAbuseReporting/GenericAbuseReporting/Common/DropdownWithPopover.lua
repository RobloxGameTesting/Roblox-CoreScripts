local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local CoreGui = game:GetService("CoreGui")

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local UIBlox = require(parent.UIBlox)

local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local OverlayProvider = Foundation.OverlayProvider
local Popover = Foundation.Popover
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local SideModalDropdownButton = require(GenericAbuseReporting.Common.SideModalDropdownButton)
local useScrollbarOffset = require(GenericAbuseReporting.Common.useScrollbarOffset)

local function DropdownWithPopover(props)
	local layerCollector = useLayerCollector()
	local tokens = useTokens()
	local absoluteSize = layerCollector.absoluteSize
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState({})
	local state3, setState3 = React.useState(Vector2.new(0, 0))
	local state4, setState4 = React.useState(Vector2.new(0, 0))
	local state5, setState5 = React.useState(Vector2.new(0, 0))
	local state6, setState6 = React.useState(Vector2.new(0, 0))
	local scrollbarOffset = useScrollbarOffset(state5, state6)

	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local vrCentralOverlay = CoreGui:FindFirstChild("VRCentralOverlay")

	local centralOverlay_SurfaceGui =
		if vrCentralOverlay then vrCentralOverlay:FindFirstChild("CentralOverlay_SurfaceGui") else nil

	local onPressedOutside = React.useCallback(function()
		if not centralOverlay_SurfaceGui then
			focusGuiObject(ref.current)
		end
		setState(false)
	end, { ref.current, focusGuiObject, centralOverlay_SurfaceGui })

	local children = React.useMemo(function()
		local children = {}
		for _, cellData in ipairs(props.cellDatas) do
			local function onActivated()
				props.onChange(if cellData.value == nil then cellData.text else cellData.value)
				setState2(cellData)
				onPressedOutside()
			end

			table.insert(
				children,
				React.createElement(View, {
					onActivated = onActivated,
					selection = { Selectable = true },
					tag = {
						["size-full-0"] = true,
						["auto-y"] = true,
						["padding-small"] = true,
						["radius-medium"] = true,
						["bg-shift-200"] = state2 == cellData,
					},
				}, {
					TextContainer = React.createElement(
						View,
						{ tag = "size-full-0 auto-y" },
						{
							Text = React.createElement(Text, {
								Text = cellData.text,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextWrapped = true,
								tag = "auto-xy",
							}),
						}
					),
				})
			)
		end

		return children
	end, { props.cellDatas, state2, props.onChange, onPressedOutside })

	local onActivated = React.useCallback(function()
		setState(not state)
	end, { state })

	return React.createElement(OverlayProvider, { gui = centralOverlay_SurfaceGui }, {
		DropdownWithPopover = React.createElement(View, {
			tag = "size-full-0 auto-y",
			ref = ref,
			onAbsoluteSizeChanged = function(guiObject)
				setState3(guiObject.AbsoluteSize)
			end,
			LayoutOrder = props.layoutOrder,
		}, {
			Popover = React.createElement(Popover.Root, { isOpen = state }, {
				Anchor = React.createElement(
					Popover.Anchor,
					nil,
					React.createElement(View, {
						Size = UDim2.new(0, state3.X, 0, state3.Y),
					}, {
						DropdownButton = React.createElement(SideModalDropdownButton, {
							onActivated = onActivated,
							text = if state2.text and #state2.text > 0 then state2.text else props.placeholder,
							isDropdownError = props.errorState,
						}),
					})
				),
				Content = React.createElement(
					Popover.Content,
					{
						align = PopoverAlign.Center,
						side = PopoverSide.Bottom,
						hasArrow = false,
						onPressedOutside = onPressedOutside,
						selection = { Selectable = true },
					},
					{
						DropdownPopup = React.createElement(
							View,
							{ tag = "auto-xy" },
							{
								AppFocusRoot = React.createElement(AppFocusRoot, {
									surfaceIdentifier = if state
										then FocusNavigableSurfaceIdentifierEnum.ModerationOverlay
										else FocusNavigableSurfaceIdentifierEnum.PopUp,
									isIsolated = state,
									customEventHandlers = {
										[FocusNavigationEventNameEnum.NavigateBack] = {
											handler = InputHandlers.onRelease(onPressedOutside),
										},
									},
								}, {
									React.createElement(ScrollView, {
										Size = UDim2.new(
											0,
											math.min(absoluteSize.X, state4.X + scrollbarOffset),
											0,
											math.min(absoluteSize.Y, state4.Y)
										),
										scroll = {
											AutomaticCanvasSize = Enum.AutomaticSize.Y,
											CanvasSize = UDim2.new(1, 0, 0, 0),
											ScrollingDirection = Enum.ScrollingDirection.Y,
											scrollBarVisibility = ScrollBarVisibility.Always,
										},
										onAbsoluteCanvasSizeChanged = function(scrollingFrame)
											setState5(scrollingFrame.AbsoluteCanvasSize)
										end,
										onAbsoluteWindowSizeChanged = function(p)
											setState6(p.AbsoluteWindowSize)
										end,
										gradientHeight = 15,
									}, {
										BaseMenu = React.createElement(View, {
											Size = UDim2.new(0, state3.X + tokens.Stroke.Standard * 2, 0, 0),
											onAbsoluteSizeChanged = function(guiObject)
												setState4(guiObject.AbsoluteSize)
											end,
											tag = "auto-y col align-y-center gap-xsmall padding-xsmall",
											ref = ref2,
										}, children),
									}),
								}),
							}
						),
					}
				),
			}),
		}),
	})
end

return React.memo(DropdownWithPopover)