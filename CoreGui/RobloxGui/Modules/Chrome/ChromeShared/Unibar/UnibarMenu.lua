local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local React = require(CorePackages.Packages.React)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local GetFFlagDebugEnableUnibarDummyIntegrations = SharedFlags.GetFFlagDebugEnableUnibarDummyIntegrations
local GetFIntIconSelectionTimeout = SharedFlags.GetFIntIconSelectionTimeout
local GetFFlagChromeCentralizedConfiguration = SharedFlags.GetFFlagChromeCentralizedConfiguration
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagAddUILessMode = SharedFlags.FFlagAddUILessMode
local FIntAddUILessModeVariant = SharedFlags.FIntAddUILessModeVariant
local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab

local Flags = require(script.Parent.Parent.Parent.Flags)
local FFlagUnibarMenuOpenSubmenu = Flags.FFlagUnibarMenuOpenSubmenu

local ChromeSharedFlags = require(ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = ChromeSharedFlags.FFlagTokenizeUnibarConstantsWithStyleProvider
local FFlagEnablePlaytestModeUnibar = SharedFlags.FFlagEnablePlaytestModeUnibar
local UIBlox = require(CorePackages.Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local PlaytestModeThemeProvider = require(ChromeShared.Unibar.PlaytestModeThemeProvider)
local Service = require(ChromeShared.Service)
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

if not GetFFlagChromeCentralizedConfiguration() then
	local _Integrations = require(ChromeShared.Parent.Integrations)
end
local SubMenu = require(ChromeShared.Unibar.SubMenu)
local WindowManager = require(ChromeShared.Unibar.WindowManager)
local ShortcutBar = require(ChromeShared.Shortcuts.ShortcutBar)
local Constants = require(ChromeShared.Unibar.Constants)
local buildMenuOrder = require(ChromeShared.Unibar.buildMenuOrder)

local useChromeMenuItems = require(ChromeShared.Hooks.useChromeMenuItems)
local useObservableValue = require(ChromeShared.Hooks.useObservableValue)
local useMappedObservableValue = require(ChromeShared.Hooks.useMappedObservableValue)

local IconHost = require(ChromeShared.Unibar.ComponentHosts.IconHost)

local ReactOtter = require(CorePackages.Packages.ReactOtter)
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local FFlagReduceTopBarInsetsWhileHidden = SharedFlags.FFlagReduceTopBarInsetsWhileHidden

local Stores = require(CorePackages.Workspace.Packages.CoreGuiCommon).Stores
local Signals = require(CorePackages.Packages.Signals)
local createEffect = Signals.createEffect

local PartyConstants = require(ChromeShared.Parent.Integrations.Party.Constants)
local isConnectUnibarEnabled = require(ChromeShared.Parent.Integrations.Connect.isConnectUnibarEnabled)
local FFlagUnibarCapturesToggle = require(ChromeShared.Parent.Flags.FFlagUnibarCapturesToggle)
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

local GamepadConnector = if FFlagEnableConsoleExpControls
	then require(ChromeShared.Parent.Parent.TopBar.Components.GamepadConnector)
	else nil

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local Panel3DInSpatialUI
local panelType
local observableValue
if isInExperienceUIVREnabled then
	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	Panel3DInSpatialUI = VrSpatialUi.Panel3DInSpatialUI
	panelType = VrSpatialUi.Constants.PanelType
	local Observable = require(CorePackages.Workspace.Packages.Observable)
	observableValue = Observable.ObservableValue.new(true)
end

if not GetFFlagChromeCentralizedConfiguration() then
	function configureUnibar()
		local menuOrder = buildMenuOrder()

		local list = { "nine_dot", "chat", "toggle_mic_mute" }
		table.insert(list, 3, "join_voice")

		if GetFFlagDebugEnableUnibarDummyIntegrations() then
			table.insert(list, "dummy_window")
			table.insert(list, "dummy_window_2")
		end

		if isConnectUnibarEnabled() then
			table.insert(list, "party_entrypoint")
		end

		local index = table.find(list, "toggle_mic_mute")
		if index then
			table.insert(list, index, PartyConstants.TOGGLE_MIC_INTEGRATION_ID)
		end

		if FFlagAppNavMyStatsTab then
			table.insert(list, "assistant_build")
		end

		if FFlagUnibarCapturesToggle and not (isInExperienceUIVREnabled and isSpatial() or isPioneerLaunch()) then
			local index2 = table.find(list, "toggle_mic_mute")
			if index2 then
				table.insert(list, index2 + 1, "captures_unibar_toggle")
			end
		end

		if isInExperienceUIVREnabled and isSpatial() then
			local list2 = { "vr_toggle_button", "vr_safety_bubble" }
			Service:configureMenu({ list2, list })
		else
			Service:configureMenu({ list })
		end

		Service:configureSubMenu("nine_dot", menuOrder)
	end

	configureUnibar()

	if FFlagEnableConsoleExpControls then
		require(script.Parent.Parent.Shortcuts.ConfigureShortcuts)()
	end
end

function IconDivider(props)
	local style = useStyle()

	local ICON_DIVIDER_POSITION
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_DIVIDER_POSITION = UnibarStyle.use().ICON_DIVIDER_POSITION
	else
		ICON_DIVIDER_POSITION = Constants.ICON_DIVIDER_POSITION
	end

	return React.createElement("Frame", {
		Position = props.position,
		Size = UDim2.new(0, Constants.DIVIDER_CELL_WIDTH, 1, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		DividerBar = React.createElement("Frame", {
			Position = ICON_DIVIDER_POSITION,
			AnchorPoint = Vector2.new(0, 0.5),
			Size = Constants.ICON_DIVIDER_SIZE,
			BorderSizePixel = 0,
			BackgroundColor3 = style.Theme.Divider.Color,
			BackgroundTransparency = if props.toggleTransition
				then props.toggleTransition:map(function(value)
					return style.Theme.Divider.Transparency + (1 - value) * (1 - style.Theme.Divider.Transparency)
				end)
				else style.Theme.Divider.Transparency,
			Visible = props.visible or true,
		}),
	})
end

local function getSelectedChild(menuFrameRef, observableValue: string?): Instance? -- 2 equivalent calls inferred from this helper
	return menuFrameRef.current:FindFirstChild(Constants.ICON_NAME_PREFIX .. tostring(observableValue), true)
end

function AnimationStateHelper(data)
	local observableValue = useObservableValue(Service:currentSubMenu())

	local observableValue2 = useObservableValue(Service:selectedItem())
	local observableValue3 = useObservableValue(Service:inFocusNav())

	React.useEffect(function()
		if observableValue3 then
			if not FFlagEnableConsoleExpControls then
				ContextActionService:BindCoreAction(
					"RBXEscapeUnibar",
					function(_, userInputState, _)
						if FFlagEnableConsoleExpControls then
							if userInputState == Enum.UserInputState.End then
								Service:disableFocusNav()
								GuiService.SelectedCoreObject = nil
							end
						else
							Service:disableFocusNav()
						end
					end,
					false,
					Enum.KeyCode.ButtonB
				)
			end

			if FFlagEnableConsoleExpControls then
				if data.menuFrameRef.current then
					local selectedChild = getSelectedChild(data.menuFrameRef, observableValue2) -- inferred equivalent call
					if selectedChild then
						GuiService.SelectedCoreObject = selectedChild
					elseif FFlagUnibarMenuOpenSubmenu then
						if FFlagEnableConsoleExpControls then
							Service:selectedItem():set("nine_dot")
						end
						Service:toggleSubMenu("nine_dot")
					else
						GuiService:Select(data.menuFrameRef.current)
					end
				end
			elseif data.menuFrameRef.current then
				GuiService:Select(data.menuFrameRef.current)
			end
		else
			ContextActionService:UnbindCoreAction("RBXEscapeUnibar")

			if
				GuiService.SelectedCoreObject
				and data.menuFrameRef.current:IsAncestorOf(GuiService.SelectedCoreObject)
			then
				GuiService.SelectedCoreObject = nil
			end
		end
	end, { observableValue3 })

	React.useEffect(function()
		if observableValue == "nine_dot" then
			if FFlagUnibarMenuOpenSubmenu and observableValue3 then
				GuiService:Select(data.subMenuHostRef.current)
			end
			data.setToggleSubmenuTransition((ReactOtter.spring(1, Constants.MENU_ANIMATION_SPRING)))
		else
			data.setToggleSubmenuTransition((ReactOtter.spring(0, Constants.MENU_ANIMATION_SPRING)))
		end
	end, { observableValue })

	React.useEffect(function()
		if FFlagEnableConsoleExpControls and observableValue == observableValue2 then
			return
		end

		local thread = coroutine.create(function()
			local count = 0

			while count < GetFIntIconSelectionTimeout() do
				count += 1
				task.wait()
				if data.menuFrameRef.current and observableValue2 then
					local selectedChild
					if FFlagEnableConsoleExpControls then
						selectedChild = getSelectedChild(data.menuFrameRef, observableValue2) -- inferred equivalent call
					else
						selectedChild = data.menuFrameRef.current:FindFirstChild(
							"IconHitArea_" .. observableValue2,
							true
						)
					end

					if selectedChild then
						GuiService.SelectedCoreObject = selectedChild
						return
					end
				end
			end
		end)
		coroutine.resume(thread)
	end, { observableValue2, if FFlagEnableConsoleExpControls then observableValue else nil })

	return nil
end

function linearInterpolation(p: number, p2: number, t: number): number
	return p * (1 - t) + p2 * t
end

function IconPositionBinding(
	animatedBinding,
	p: number,
	sum: number,
	p2: number,
	animatedBinding2,
	animatedBinding3,
	flag: boolean,
	mappedObservableValue: boolean?,
	ref
)
	local UNIBAR_END_PADDING = if FFlagTokenizeUnibarConstantsWithStyleProvider
		then UnibarStyle.use().UNIBAR_END_PADDING
		else Constants.UNIBAR_END_PADDING

	return (React.joinBindings({ animatedBinding, animatedBinding2, animatedBinding3 }):map(function(list): UDim2
		local v
		if ref.current then
			v = linearInterpolation(sum, p, list[2])
		else
			v = linearInterpolation(p, sum, list[2])
		end

		local v2 = p2
		if mappedObservableValue and not flag then
			v2 = p2 - list[3]
		end
		local difference = v - v2

		return UDim2.new(0, UNIBAR_END_PADDING + v2 + difference * list[1], 0, 0)
	end))
end

local function onUnibarSelectionChanged(instance, _: boolean, _, descendant)
	if not instance:IsAncestorOf(descendant) then
		Service:disableFocusNav()
	end
end

function isLeft(horizontalAlignment): boolean
	return horizontalAlignment == Enum.HorizontalAlignment.Left
end

function Unibar(props)
	local ICON_CELL_WIDTH, UNIBAR_END_PADDING

	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		local result = UnibarStyle.use()
		ICON_CELL_WIDTH = result.ICON_CELL_WIDTH
		UNIBAR_END_PADDING = result.UNIBAR_END_PADDING
	else
		ICON_CELL_WIDTH = Constants.ICON_CELL_WIDTH
		UNIBAR_END_PADDING = Constants.UNIBAR_END_PADDING
	end
	local current = {}
	local ref = React.useRef({})
	local ref2 = React.useRef(Vector2.zero)

	local ref3 = React.useRef(Vector2.zero)

	local ref4
	if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and Stores.GetUILessStore then
		ref4 = React.useRef(Stores.GetUILessStore(false))
	end

	local v = false
	local refCurrent = ref.current or {}

	local chromeMenuItems = useChromeMenuItems()

	local animatedBinding, setToggleIconTransition = ReactOtter.useAnimatedBinding(1)
	local toggleTransition, setToggleWidthTransition = ReactOtter.useAnimatedBinding(1)
	local animatedBinding2, fn = ReactOtter.useAnimatedBinding(0)
	local ref5 = React.useRef(0)
	local animatedBinding3, fn2 = ReactOtter.useAnimatedBinding(1)
	local ref6 = React.useRef(false)
	local ref7 = React.useRef(0)

	local flag = Service:currentSubMenu():get() == "nine_dot"

	local toggleTransition2, setToggleSubmenuTransition = ReactOtter.useAnimatedBinding(if flag then 1 else 0)

	local children = {}
	local count = 0
	local sum = 0
	local sum2 = 0
	local v2 = 0

	local callback = React.useCallback(function(guiObject)
		local absolutePosition = Vector2.zero
		local absoluteSize = Vector2.zero
		if guiObject then
			absolutePosition = guiObject.AbsolutePosition
			absoluteSize = guiObject.AbsoluteSize
			if absolutePosition ~= ref2.current then
				ref2.current = absolutePosition
				Service:setMenuAbsolutePosition(absolutePosition)
			end
			if FFlagReduceTopBarInsetsWhileHidden and absoluteSize ~= ref3.current then
				ref3.current = absoluteSize
			end

			if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and ref4.current.getUILessModeEnabled(false) then
				if absolutePosition ~= ref2.current then
					ref2.current = absolutePosition
					Service:setMenuAbsolutePosition(absolutePosition)
				end
				if absoluteSize ~= ref3.current then
					ref3.current = absoluteSize
				end
			end
		end

		if FFlagReduceTopBarInsetsWhileHidden and GamepadConnector then
			if guiObject and props.onAreaChanged and GamepadConnector:getShowTopBar():get() then
				props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, absolutePosition, absoluteSize)
			end
		elseif FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and ref4.current.getUILessModeEnabled(false) then
			if guiObject and props.onAreaChanged and ref4.current.getUIVisible(false) then
				props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, absolutePosition, absoluteSize)
			end
		elseif guiObject and props.onAreaChanged then
			props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, absolutePosition, guiObject.AbsoluteSize)
		end
	end, {})

	local size = React.joinBindings({ toggleTransition, animatedBinding2 }):map(function(list)
		return UDim2.new(0, linearInterpolation(v2, list[2], list[1]), 0, ICON_CELL_WIDTH)
	end)

	local mappedObservableValue = useMappedObservableValue(Service:orderAlignment(), isLeft)

	for _, chromeMenuItem in chromeMenuItems do
		if chromeMenuItem.integration.availability:get() == Service.AvailabilitySignal.Pinned then
			count += 1
		end
	end

	local v3 = if mappedObservableValue then 1 else math.max(count - 1, 0)

	for k, integration in chromeMenuItems do
		if integration.isDivider then
			local sum3 = sum + ICON_CELL_WIDTH * v3

			local v4 = refCurrent[integration.id] or sum
			current[integration.id] = sum
			v = v or v4 ~= sum
			local position = IconPositionBinding(
				animatedBinding,
				v4,
				sum,
				sum3,
				animatedBinding3,
				animatedBinding2,
				false,
				mappedObservableValue,
				ref6
			)

			local visible = if mappedObservableValue
				then React.joinBindings({ position, size }):map(function(list): boolean
					local item = list[1]
					return item.X.Offset >= ICON_CELL_WIDTH * 0.5
				end)
				else React.joinBindings({ position, size }):map(function(list): boolean
					local item = list[1]
					local item2 = list[2]
					return item.X.Offset <= item2.X.Offset - ICON_CELL_WIDTH
				end)

			children[integration.id or "icon" .. k] = React.createElement(IconDivider, {
				position = position,
				visible = visible,
				toggleTransition = toggleTransition,
			})
			sum += Constants.DIVIDER_CELL_WIDTH
		elseif integration.integration then
			local visible = false
			local v4 = sum + ICON_CELL_WIDTH * v3
			if integration.integration.availability:get() == Service.AvailabilitySignal.Pinned then
				visible = true
				v4 = sum2
			end

			local v5 = if refCurrent[integration.id] == nil then sum else refCurrent[integration.id]
			current[integration.id] = sum
			v = v or v5 ~= sum
			local position = IconPositionBinding(
				animatedBinding,
				v5,
				sum,
				v4,
				animatedBinding3,
				animatedBinding2,
				visible,
				mappedObservableValue,
				ref6
			)

			local mapped = if mappedObservableValue
				then React.joinBindings({ position, size }):map(function(list): boolean
					local item = list[1]
					return item.X.Offset >= ICON_CELL_WIDTH * 0.5
				end)
				else React.joinBindings({ position, size }):map(function(list): boolean
					local item = list[1]
					local item2 = list[2]
					return item.X.Offset <= item2.X.Offset - ICON_CELL_WIDTH * 1.5
				end)

			children[integration.id or "icon" .. k] = React.createElement(IconHost, {
				position = position,
				visible = visible or mapped,
				toggleTransition = toggleTransition2,
				integration = integration,
			})
			sum += ICON_CELL_WIDTH
			if visible then
				sum2 += ICON_CELL_WIDTH
			end
		end
	end

	v2 = sum
	if props.onMinWidthChanged then
		props.onMinWidthChanged(v2)
	end
	local current2 = UNIBAR_END_PADDING * 2 + sum

	React.useEffect(function()
		local current = ref5.current

		if animatedBinding2:getValue() == 0 then
			fn((ReactOtter.instant(current2)))
			ref5.current = current2
		elseif current ~= current2 then
			fn(ReactOtter.spring(current2, Constants.MENU_ANIMATION_SPRING))
			ref5.current = current2
		end
		Service:setMenuAbsoluteSize(Vector2.new(current2, ICON_CELL_WIDTH))
	end, { current2 })

	if v then
		ref7.current = (ref7.current or 0) + 1
	end
	ref.current = current

	React.useEffect(function()
		if ref6.current then
			fn2(ReactOtter.spring(1, Constants.MENU_ANIMATION_SPRING))
			ref6.current = false
		else
			fn2(ReactOtter.spring(0, Constants.MENU_ANIMATION_SPRING))
			ref6.current = true
		end
	end, { ref7.current, ref6 })

	React.useEffect(function()
		if FFlagReduceTopBarInsetsWhileHidden and GamepadConnector then
			local showTopBar = GamepadConnector:getShowTopBar()
			showTopBar:connect(function()
				if showTopBar:get() then
					props.onAreaChanged(
						Constants.UNIBAR_KEEP_OUT_AREA_ID,
						ref2.current,
						ref3.current
					)
				else
					props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, Vector2.zero, Vector2.zero)
				end
			end)
			props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, Vector2.zero, Vector2.zero)
		end
	end, {})

	React.useEffect(function()
		local effect
		if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and ref4.current.getUILessModeEnabled(false) then
			effect = createEffect(function(p)
				if ref4.current.getUIVisible(p) then
					props.onAreaChanged(
						Constants.UNIBAR_KEEP_OUT_AREA_ID,
						ref2.current,
						ref3.current
					)
				else
					props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, Vector2.zero, Vector2.zero)
				end
			end)
			props.onAreaChanged(Constants.UNIBAR_KEEP_OUT_AREA_ID, Vector2.zero, Vector2.zero)
		end

		return function()
			if effect then
				effect()
			end
		end
	end, {})

	local style = useStyle()

	return React.createElement(
		"Frame",
		{
			Size = size,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			SelectionGroup = true,
			ref = props.menuFrameRef,
			[React.Change.AbsoluteSize] = callback,
			[React.Change.AbsolutePosition] = callback,
		},
		{
			React.createElement(AnimationStateHelper, {
				setToggleIconTransition = setToggleIconTransition,
				setToggleWidthTransition = setToggleWidthTransition,
				setToggleSubmenuTransition = setToggleSubmenuTransition,
				menuFrameRef = props.menuFrameRef,
				subMenuHostRef = if FFlagUnibarMenuOpenSubmenu then props.subMenuHostRef else nil,
			}),

			React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = style.Theme.BackgroundUIContrast.Color,
				BackgroundTransparency = style.Theme.BackgroundUIContrast.Transparency
					* style.Settings.PreferredTransparency,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),

			React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, children),
		}
	)
end

local function UnibarPills(props)
	local style = useStyle()
	local UNIBAR_END_PADDING, MENU_SUBMENU_PADDING

	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		local result = UnibarStyle.use()
		UNIBAR_END_PADDING = result.UNIBAR_END_PADDING
		MENU_SUBMENU_PADDING = result.MENU_SUBMENU_PADDING
	else
		UNIBAR_END_PADDING = Constants.UNIBAR_END_PADDING
		MENU_SUBMENU_PADDING = Constants.MENU_SUBMENU_PADDING
	end

	local chromeMenuItems = useChromeMenuItems()

	local flag = Service:currentSubMenu():get() == "nine_dot"

	local toggleTransition, setToggleSubmenuTransition = ReactOtter.useAnimatedBinding(if flag then 1 else 0)

	assert(chromeMenuItems ~= nil, "Menu items should not be nil")
	local elements = {}
	local children = {}
	for k, integration in chromeMenuItems do
		if integration.integration and integration.isDivider == false then
			children["icon_host" .. k] = React.createElement(IconHost, {
				toggleTransition = toggleTransition,
				integration = integration,
			})
		end
		if integration.isDivider or k == #chromeMenuItems then
			local element = React.createElement("Frame", {
				Size = UDim2.new(0, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				BorderSizePixel = 0,
				BackgroundColor3 = style.Theme.BackgroundUIContrast.Color,
				BackgroundTransparency = style.Theme.BackgroundUIContrast.Transparency
					* style.Settings.PreferredTransparency,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Padding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, UNIBAR_END_PADDING),
					PaddingRight = UDim.new(0, UNIBAR_END_PADDING),
				}),
				PillsHorizontalList = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			}, children)
			elements["pill_" .. k] = element
			children = {}
		end
	end
	return React.createElement(
		"Frame",
		{
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			SelectionGroup = true,
			ref = props.menuFrameRef,
			AutomaticSize = Enum.AutomaticSize.XY,
		},
		{
			React.createElement(AnimationStateHelper, {
				setToggleSubmenuTransition = setToggleSubmenuTransition,
				menuFrameRef = props.menuFrameRef,
				subMenuHostRef = props.subMenuHostRef,
			}),
			React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, MENU_SUBMENU_PADDING),
			}),
		},
		elements
	)
end

local function SubMenuWrapper(props)
	if isInExperienceUIVREnabled and isSpatial() and Panel3DInSpatialUI then
		local observableValue2 = useObservableValue(Service:currentSubMenu())
		observableValue:set(observableValue2 ~= nil)
	end
	local renderFunction = React.useCallback(function(panelSize: Vector2)
		return (React.createElement(SubMenu, {
			subMenuHostRef = props.subMenuHostRef,
			panelSize = panelSize,
		}))
	end, { props.subMenuHostRef })
	if isInExperienceUIVREnabled and isSpatial() and Panel3DInSpatialUI then
		return (React.createElement(Panel3DInSpatialUI, {
			panelType = panelType.ChromeSubMenu,
			renderFunction = renderFunction,
			visibilityObservable = observableValue,
		}))
	end
	return (React.createElement(SubMenu, { subMenuHostRef = props.subMenuHostRef }))
end

local function fn(props)
	local MENU_SUBMENU_PADDING
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		MENU_SUBMENU_PADDING = UnibarStyle.use().MENU_SUBMENU_PADDING
	else
		MENU_SUBMENU_PADDING = Constants.MENU_SUBMENU_PADDING
	end

	local ref = React.useRef(nil)
	if FFlagEnableConsoleExpControls and props.menuRef then
		ref = props.menuRef
	end
	local ref2 = React.useRef(nil)
	local ref3
	if FFlagUnibarMenuOpenSubmenu then
		ref3 = React.useRef(nil)
	end

	local function updateSize() -- 1 equivalent call inferred from this helper
		if ref2.current and ref.current then
			ref2.current.Size = ref.current.Size
		end
	end

	local mappedObservableValue = useMappedObservableValue(Service:orderAlignment(), isLeft)

	local state, setState
	local showTopBar

	if FFlagEnableConsoleExpControls and GamepadConnector then
		state, setState = React.useBinding(GamepadConnector:getShowTopBar():get())
		showTopBar = GamepadConnector:getShowTopBar()
	end

	local ref4
	if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and Stores.GetUILessStore then
		ref4 = React.useRef(Stores.GetUILessStore(false))

		if ref4.current.getUILessModeEnabled(false) then
			state, setState = React.useBinding(true)
		end
	end

	React.useEffect(function()
		local sizeChangedConnection
		if ref and ref.current then
			sizeChangedConnection = ref.current:GetPropertyChangedSignal("Size"):Connect(updateSize)
		end
		updateSize() -- inferred equivalent call

		if FFlagEnableConsoleExpControls then
			showTopBar:connect(function()
				setState(showTopBar:get())
			end)
		end

		return function()
			if sizeChangedConnection then
				sizeChangedConnection:disconnect()
			end
		end
	end)

	React.useEffect(function()
		local effect
		if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and ref4.current.getUILessModeEnabled(false) then
			effect = createEffect(function(p)
				setState(ref4.current.getUIVisible(p))
			end)
		end

		return function()
			if effect then
				effect()
			end
		end
	end, {})

	local unibar
	if isInExperienceUIVREnabled and isSpatial() then
		unibar = React.createElement(UnibarPills, {
			menuFrameRef = ref,
			subMenuHostRef = ref3,
		})
	else
		unibar = React.createElement(Unibar, {
			menuFrameRef = ref,
			subMenuHostRef = if FFlagUnibarMenuOpenSubmenu then ref3 else nil,
			onAreaChanged = props.onAreaChanged,
			onMinWidthChanged = props.onMinWidthChanged,
		})
	end

	if FFlagEnablePlaytestModeUnibar then
		unibar = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			PlaytestModeThemeProvider = React.createElement(PlaytestModeThemeProvider, nil, {
				Unibar = unibar,
			}),
		})
	end

	return {
		React.createElement(
			"Frame",
			{
				Name = "UnibarMenu",
				AutomaticSize = Enum.AutomaticSize.Y,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = props.layoutOrder,
				SelectionGroup = true,
				SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
				SelectionBehaviorLeft = if FFlagEnableConsoleExpControls then nil else Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
				ref = ref2,
				[React.Event.SelectionChanged] = if FFlagEnableConsoleExpControls then onUnibarSelectionChanged else nil,
				Visible = if FFlagEnableConsoleExpControls or FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and ref4.current.getUILessModeEnabled(false)
					then state
					else nil,
			},
			{
				React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment =
						if mappedObservableValue then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = UDim.new(0, MENU_SUBMENU_PADDING),
				}),
				unibar,
				if isInExperienceUIVREnabled
					then React.createElement(SubMenuWrapper, { subMenuHostRef = ref3 })
					else React.createElement(SubMenu, { subMenuHostRef = ref3 }),
				if FFlagEnableConsoleExpControls then React.createElement(ShortcutBar) else nil,
				(React.createElement(WindowManager)),
			}
		),
	}
end

return React.memo(fn, function(_, _)
	return true
end)