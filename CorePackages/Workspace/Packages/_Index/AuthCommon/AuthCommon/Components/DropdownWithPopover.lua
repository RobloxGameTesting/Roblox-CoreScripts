local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useLastInputMode = FocusNavigationUtils.useLastInputMode
local Popover = Foundation.Popover
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local SideModalDropdownButton = require(AuthCommon.Components.SideModalDropdownButton)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local function selectScreenSize(p)
	return p.ScreenSize
end

local function DropdownWithPopover(props)
	local tokens = useTokens()
	local vector = useSelector(selectScreenSize)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState({})
	local state3, setState3 = React.useState(Vector2.new(0, 0))
	local state4, setState4 = React.useState(Vector2.new(0, 0))

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})

	local isFocus = useLastInputMode() == "Focus"
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

	React.useEffect(function()
		if props.value ~= nil then
			for _, cellData in ipairs(props.cellDatas) do
				if cellData.value == props.value then
					setState2(cellData)
					return
				end
			end
		else
			setState2({})
		end
	end, { props.value, props.cellDatas })

	local callback = React.useCallback(function()
		if focusGuiObject and isFocus then
			focusGuiObject(ref.current)
		end
		setState(false)
	end, { ref.current, isFocus, focusGuiObject })

	React.useEffect(function()
		if focusGuiObject and props.focusOnMount then
			focusGuiObject(ref.current)
		end
	end, { ref.current, focusGuiObject, props.focusOnMount })

	React.useEffect(function()
		if props.onDropdownOpened then
			props.onDropdownOpened(state)
		end
	end, { state, props.onDropdownOpened })

	React.useLayoutEffect(
		function()
			if not state or props.focusValueOnOpen ~= true or not isFocus or focusGuiObject == nil then
				return
			end
			local v = if props.value ~= nil then ref3.current[props.value] else nil
			if v == nil and props.value == nil then
				local cellData = props.cellDatas[1]
				v = if cellData ~= nil then ref3.current[cellData.value] else nil
			end
			if v ~= nil then
				focusGuiObject(v)
			end
		end,
		{
			state,
			props.focusValueOnOpen,
			props.value,
			props.cellDatas,
			isFocus,
			focusGuiObject,
		}
	)

	local children = React.useMemo(
		function()
			local children = {}
			for _, cellData in ipairs(props.cellDatas) do
				local function onActivated()
					props.onChange(cellData.value)
					callback()
				end

				table.insert(
					children,
					React.createElement(View, {
						onActivated = onActivated,
						ref = function(p)
							ref3.current[cellData.value] = p
						end,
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
		end,
		{ props.cellDatas, state2, props.onChange, callback }
	)

	local onActivated = React.useCallback(function()
		setState(not state)
	end, { state })

	return React.createElement(View, {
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
						text = if state2.text and #state2.text > 0
							then state2.text
							elseif props.placeholder then props.placeholder
							else "",

						isDropdownError = props.errorState,
						backgroundColorToken = props.backgroundColorToken,
						height = props.dropdownHeight,
						fixSizeToParent = props.fixSizeToParent,
						chevronInset = props.chevronInset,
					}),
				})
			),
			Content = React.createElement(Popover.Content, {
				align = PopoverAlign.Center,
				side = PopoverSide.Bottom,
				hasArrow = false,
				selection = {
					Selectable = props.focusValueOnOpen ~= true,
				},
			}, {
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
									handler = InputHandlers.onRelease(callback),
								},
							},
						}, {
							React.createElement(ScrollView, {
								Size = UDim2.new(
									0,
									math.min(vector.X, state4.X),
									0,
									math.min(500, vector.Y - (props.topOffset or 0), state4.Y)
								),
								scroll = {
									AutomaticCanvasSize = Enum.AutomaticSize.Y,
									CanvasSize = UDim2.new(1, 0, 0, 0),
									ScrollingDirection = Enum.ScrollingDirection.Y,
									scrollBarVisibility = ScrollBarVisibility.Always,
								},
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
			}),
		}),
	})
end

return React.memo(DropdownWithPopover)