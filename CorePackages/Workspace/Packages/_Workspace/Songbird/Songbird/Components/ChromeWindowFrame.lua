local Songbird = script:FindFirstAncestor("Songbird")

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Cryo = require(Songbird.Parent.Cryo)
local Foundation = require(Songbird.Parent.Foundation)
local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)
local Responsive = require(Songbird.Parent.Responsive)
local CollapsibleFrame = require(Songbird.Components.CollapsibleFrame)
local constants = require(Songbird.constants)

local getFFlagSongbirdPopoverSubmenu = require(Songbird.Flags.getFFlagSongbirdPopoverSubmenu)

local GetFFlagChromeMusicWindowTopbarReappearsOnGamepad = require(Songbird.Parent.SharedFlags).GetFFlagChromeMusicWindowTopbarReappearsOnGamepad
local FFlagAlignSideSheetWindowCloseRight = require(Songbird.Parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight

local createNextOrder = ReactUtils.createNextOrder
local usePrevious = ReactUtils.usePrevious
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function useUnfocusKeybind(isFocused: boolean) -- 1 equivalent call inferred from this helper
	useEffect(function()
		if isFocused then
			local function unfocus(_: string, userInputState)
				if userInputState == Enum.UserInputState.End then
					GuiService.SelectedCoreObject = nil

					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end

			ContextActionService:BindCoreAction("UnfocusMusicWindow", unfocus, false, Enum.KeyCode.ButtonB)

			return function()
				ContextActionService:UnbindCoreAction("UnfocusMusicWindow")
			end
		end
		return nil
	end, { isFocused })
end

local v = {
	autoCollapseSeconds = 3,
	isSubMenuOpen = false,
	isFocused = false,
	onToggleSubMenu = function() end,
}

local function ChromeWindowFrame(p)
	local joined = Cryo.Dictionary.join(v, p)
	local tokens = Foundation.Hooks.useTokens()
	local ref = useRef(nil)
	local ref2 = useRef(nil)

	local lastInput = Responsive.useLastInput()
	local previous = if GetFFlagChromeMusicWindowTopbarReappearsOnGamepad() then usePrevious(lastInput) else nil

	local flag = true
	if
		not getFFlagSongbirdPopoverSubmenu()
		and typeof(joined.overflowButtonRef) == "table"
		and joined.overflowButtonRef.current
	then
		local absolutePosition = joined.overflowButtonRef.current.AbsolutePosition
		local position = absolutePosition + Vector2.new(tokens.Gap.Small + constants.SUBMENU_WIDTH, 0)
		local screenGui = joined.overflowButtonRef.current:FindFirstAncestorOfClass("ScreenGui")
		flag = position.X < screenGui.AbsoluteSize.X
	end

	local nextOrder = createNextOrder()

	local ref3 = useRef(nil)
	local state, setState = useState(true)

	local onActivated = useCallback(function()
		if joined.onClose then
			joined.onClose()
		end
	end, { joined.onClose })

	local onStateChanged = useCallback(
		function(p)
			ref3.current = nil
			setState(true)

			if p == Foundation.Enums.ControlState.Default then
				ref3.current = os.time()
			end
		end,
		{}
	)

	useEffect(function()
		if lastInput ~= Responsive.Input.Pointer then
			return
		end

		if joined.autoCollapseSeconds and joined.autoCollapseSeconds > 0 then
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				if ref3.current and os.time() - ref3.current >= joined.autoCollapseSeconds then
					setState(false)
				end
			end)

			return function()
				heartbeatConnection:Disconnect()
			end
		end
		return nil
	end, { joined.autoCollapseSeconds, lastInput })

	local state2, setState2 = useState(Vector2.new(math.huge, math.huge))
	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize)
	end, {})

	useEffect(function()
		local current = ref2.current

		if current then
			local function onSelectionChanged(_: boolean, _, descendant)
				if not current:IsAncestorOf(descendant) and joined.onUnfocus then
					joined.onUnfocus()
				end
			end

			local selectionChangedConnection = current.SelectionChanged:Connect(onSelectionChanged)

			return function()
				selectionChangedConnection:Disconnect()
			end
		end
		return nil
	end, { joined.onUnfocus })

	useEffect(function()
		if joined.isFocused then
			GuiService.SelectedCoreObject = ref.current
		end
	end, { joined.isFocused })

	useUnfocusKeybind(joined.isFocused) -- inferred equivalent call

	if GetFFlagChromeMusicWindowTopbarReappearsOnGamepad() then
		useEffect(function()
			if previous and lastInput ~= previous and lastInput ~= Responsive.Input.Pointer then
				setState(true)
			end
		end, { lastInput, previous })
	end

	local createElement = React.createElement
	local view = Foundation.View
	local props = {
		tag = "auto-xy",
		sizeConstraint = {
			MaxSize = if joined.maxSize then joined.maxSize else nil,
		},
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		selectionGroup = {
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		},
		onStateChanged = onStateChanged,
		ref = if getFFlagSongbirdPopoverSubmenu() then ref2 else nil,
	}
	local reactCreateElement = React.createElement
	local foundationView = Foundation.View
	local props2 = { tag = "size-full-0 auto-y bg-over-media-100 radius-medium col gap-xxsmall stroke-emphasis" }
	local createElement2 = React.createElement

	local props3 = {
		isCollapsed = not state,
		LayoutOrder = nextOrder(),
	}
	local children

	if FFlagAlignSideSheetWindowCloseRight then
		local layoutOrder = nextOrder()
		local layoutOrder2 = nextOrder()
		local layoutOrder3 = nextOrder()

		children = {
			TitleBar = React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y row flex-between items-center" },
				{
					Actions = React.createElement(Foundation.View, {
						tag = "auto-xy row",
						LayoutOrder = layoutOrder3,
						onAbsoluteSizeChanged = onAbsoluteSizeChanged,
					}, {
						CloseButton = React.createElement(Foundation.IconButton, {
							icon = Foundation.Enums.IconName.X,
							layoutOrder = layoutOrder2,
							size = Foundation.Enums.IconSize.Medium,
							onActivated = onActivated,
							ref = ref,
						}),
					}),

					CenterAlignedTitle = React.createElement(Foundation.View, {
						tag = "size-full-0 shrink auto-y",
						LayoutOrder = layoutOrder,
					}, {
						Title = React.createElement(Foundation.Text, {
							tag = "size-full-0 text-title-medium content-emphasis",
							Text = joined.title,
							fontStyle = tokens.Typography.TitleMedium,
							Position = UDim2.new(0, state2.X / 2, 0, 0),
						}),
					}),
				}
			),
		}
	else
		children = {
			TitleBar = React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y row flex-between items-center" },
				{
					Actions = React.createElement(Foundation.View, {
						tag = "auto-xy row",
						LayoutOrder = nextOrder(),
						onAbsoluteSizeChanged = onAbsoluteSizeChanged,
					}, {
						CloseButton = React.createElement(Foundation.IconButton, {
							icon = Foundation.Enums.IconName.X,
							layoutOrder = nextOrder(),
							size = Foundation.Enums.IconSize.Medium,
							onActivated = onActivated,
							ref = ref,
						}),
					}),

					CenterAlignedTitle = React.createElement(Foundation.View, {
						tag = "size-full-0 shrink auto-y",
						LayoutOrder = nextOrder(),
					}, {
						Title = React.createElement(Foundation.Text, {
							tag = "size-full-0 text-title-medium content-emphasis",
							Text = joined.title,
							fontStyle = tokens.Typography.TitleMedium,
							Position = UDim2.new(0, -state2.X / 2, 0, 0),
						}),
					}),
				}
			),
		}
	end

	local children2 = {
		CollapsibleTitleBar = createElement2(CollapsibleFrame, props3, children),

		Divider = if state
			then React.createElement(Foundation.View, {
				backgroundStyle = tokens.Color.Stroke.Emphasis,
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = nextOrder(),
			})
			else nil,

		Content = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y row flex-between items-center padding-left-small padding-y-small",
			LayoutOrder = nextOrder(),
		}, {
			Body = React.createElement(Foundation.View, {
				tag = "size-full-0 auto-y shrink clip",
				LayoutOrder = nextOrder(),
			}, joined.children),

			Actions = React.createElement(Foundation.View, {
				tag = "auto-xy row flex-between items-center",
				LayoutOrder = nextOrder(),
			}, {
				CustomActions = if joined.actions
					then React.createElement(Foundation.View, {
						tag = "row auto-xy",
						LayoutOrder = nextOrder(),
					}, joined.actions)
					else nil,

				OverflowButton = if getFFlagSongbirdPopoverSubmenu()
					then (if joined.menuItems and lastInput ~= Responsive.Input.Directional then React.createElement(Foundation.IconButton, {
						icon = "icons/common/overflow",
						size = Foundation.Enums.IconSize.Medium,
						onActivated = joined.onToggleSubMenu,
						LayoutOrder = nextOrder(),
					}) else nil)
					elseif joined.submenu and lastInput ~= Responsive.Input.Directional
					then React.createElement(Foundation.IconButton, {
						icon = "icons/common/overflow",
						size = Foundation.Enums.IconSize.Medium,
						onActivated = joined.onToggleSubMenu,
						LayoutOrder = nextOrder(),
						ref = joined.overflowButtonRef,
					})
					else nil,
			}),
		}),
	}
	local children3 = {
		WindowFrame = reactCreateElement(foundationView, props2, children2),

		SubMenu = if getFFlagSongbirdPopoverSubmenu() then nil
			elseif joined.submenu and joined.isSubMenuOpen
			then React.createElement(Foundation.View, {
				tag = "auto-xy bg-over-media-200 radius-medium padding-small",
				Position = if flag
					then UDim2.fromScale(1, 0) + UDim2.fromOffset(tokens.Gap.Small, 0)
					else UDim2.new(1, -constants.SUBMENU_WIDTH - constants.ICON_BUTTON_WIDTH / 2, 1, 0) + UDim2.fromOffset(tokens.Gap.Small / 2, tokens.Gap.Small),
			}, joined.submenu)
			else nil,

		OverflowMenu = if getFFlagSongbirdPopoverSubmenu() and joined.menuItems
			then React.createElement(Foundation.Menu, {
				isOpen = joined.isSubMenuOpen,
				items = joined.menuItems,
				side = Foundation.Enums.PopoverSide.Right,
				align = Foundation.Enums.PopoverAlign.Center,
				anchorRef = ref2,
				onPressedOutside = joined.onToggleSubMenu,
			})
			else nil,
	}
	return createElement(view, props, children3)
end

return ChromeWindowFrame