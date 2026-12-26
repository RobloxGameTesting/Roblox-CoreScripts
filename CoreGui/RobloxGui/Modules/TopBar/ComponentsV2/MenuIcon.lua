local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")

local Package = script.Parent.Parent
local parent = Package.Parent
local chrome = parent.Chrome

local Service = require(chrome.Service)
local Constants = require(Package.Constants)
local InGameMenuConstants = require(parent.InGameMenuConstants)
local UnibarConstants = require(chrome.ChromeShared.Unibar.Constants)

local FocusUtils = require(CorePackages.Workspace.Packages.Chrome).FocusUtils
local Display = require(CorePackages.Workspace.Packages.Display)
local Foundation = require(CorePackages.Packages.Foundation)
local Motion = require(CorePackages.Packages.Motion)
local React = require(CorePackages.Packages.React)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local UIBlox = require(CorePackages.Packages.UIBlox)

local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local FFlagShowUnibarOnVirtualCursor = SharedFlags.FFlagShowUnibarOnVirtualCursor
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagEnablePlaytestModeUnibar = SharedFlags.FFlagEnablePlaytestModeUnibar

local View = Foundation.View
local Icon = Foundation.Icon
local ControlState = Foundation.Enums.ControlState
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor

local useIsPlaytestMode = require(chrome.ChromeShared.Hooks.useIsPlaytestMode)

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local getSideSheetVisibility = InExperienceSideSheet.getSideSheetVisibility

local menuIconHoveredSignal = require(Package.Components.Presentation.menuIconHoveredSignal)
local BadgeOver12 = require(Package.Components.Presentation.BadgeOver12)
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation

local TooltipCallout = UIBlox.App.Dialog.TooltipCallout
local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
local UIManager = VrSpatialUi.UIManager
local Panel3DInSpatialUI = VrSpatialUi.Panel3DInSpatialUI
local PanelType = VrSpatialUi.Constants.PanelType
local SPATIAL_TOOLTIP_SPACING = VrSpatialUi.Constants.SPATIAL_TOOLTIP_SPACING
local function fn(): boolean -- 3 equivalent calls inferred from this helper
	if isSpatial() then
		local result = Service:showTopBar()
		local bottomBarInteractionOnAnimationSupported = UIManager.getInstance():isBottomBarInteractionOnAnimationSupported()
		return not result and not bottomBarInteractionOnAnimationSupported
	end
	return false
end

local tokens =
	if FFlagEnablePlaytestModeUnibar then Foundation.Utility.getTokens(Foundation.Enums.ColorMode.Light) else nil

local hotkeyCodes = { Enum.KeyCode.Escape }

local function MenuIcon(data)
	local tokens2 = useTokens()

	local isPlaytestMode
	if FFlagEnablePlaytestModeUnibar then
		isPlaytestMode = useIsPlaytestMode()
	end

	local style = if FFlagEnablePlaytestModeUnibar and isPlaytestMode then tokens.Color.Content.Emphasis
		elseif isSideSheetEnabled then tokens2.Color.ActionEmphasis.Foreground
		else nil

	local overMedia_0 = if FFlagEnablePlaytestModeUnibar and isPlaytestMode
		then tokens.Color.OverMedia.OverMedia_0
		else tokens2.Color.OverMedia.OverMedia_0

	local signalState = SignalsReact.useSignalState(function(p)
		return Display.GetDisplayStore(p).getUIScale(p)
	end)
	local size = Constants.MENU_ICON_SIZE * signalState
	local result = React.useMemo(function()
		return {
			menuOpen = Motion.createState({
				size = size * Constants.MenuIconOpenScale,
			}),
			menuClosed = Motion.createState({ size = size }),
		}
	end, { signalState })
	local motion, fn2 = Motion.useMotion(result.menuClosed)

	local state, setState = React.useBinding(GuiService.PreferredTransparency)

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)

	local child

	if data.unibarMenuRef and data.unibarMenuRef.current then
		local entry = Service:menuList():get()[1]
		local childName = if entry then UnibarConstants.ICON_NAME_PREFIX .. entry.id else nil
		if data.unibarMenuRef.current and childName then
			child = data.unibarMenuRef.current:FindFirstChild(childName, true)
		else
			child = nil
		end
	end
	local active, setActive = React.useState(false)
	local state2, setState2 = React.useState(Vector2.zero)
	local state3, setState3 = React.useState(Vector2.zero)

	local selectionImageObject = useCursor(Foundation.Enums.CursorType.SkinToneCircle)

	local ref3 = React.useRef("Roblox Menu")
	local v = {
		textAlignment = Enum.TextXAlignment.Center,
		headerText = ref3.current,
		hotkeyCodes = hotkeyCodes,
	}

	local v2 = {
		active = active,
		guiTarget = CoreGui,
		preferredOrientation = TooltipOrientation.Bottom,
		DisplayOrder = 10,
	}

	React.useEffect(function()
		pcall(function()
			ref3.current = RobloxTranslator:FormatByKey("CoreScripts.TopBar.RobloxMenu")
		end)

		local preferredTransparencyChangedConnection = GuiService:GetPropertyChangedSignal("PreferredTransparency")
			:Connect(function()
				setState(GuiService.PreferredTransparency)
			end)
		local connection = SettingsShowSignal:connect(function(flag)
			fn2(if flag then result.menuOpen else result.menuClosed)
		end)

		local effect
		if isSideSheetEnabled then
			effect = Signals.createEffect(function(p)
				local sideSheetVisibility = getSideSheetVisibility(p)
				fn2(if sideSheetVisibility then result.menuOpen else result.menuClosed)
			end)
		end

		local connection2
		if data.menuIconRef then
			connection2 = Service:onTriggerMenuIcon():connect(function()
				GuiService.SelectedCoreObject = data.menuIconRef.current
				FocusUtils.MenuIconSelectedSignal:set(true)
			end)
		end

		return function()
			if isSideSheetEnabled and effect then
				effect()
			end
			preferredTransparencyChangedConnection:Disconnect()
			connection:Disconnect()
			if connection2 then
				connection2:disconnect()
			end
		end
	end, {})

	local ref4 = React.useRef(ControlState.Default)
	local callback = React.useCallback(function(current)
		if current == ControlState.Hover then
			if fn() then -- inferred equivalent call
				return
			end
			ref2.current = true
			menuIconHoveredSignal:fire(true)

			task.delay(0.65, function()
				if ref2.current and not ref.current then
					if fn() then -- inferred equivalent call
						return
					end
					setActive(true)
				end
			end)
		elseif current == ControlState.Selected then
			FocusUtils.MenuIconSelectedSignal:set(true)
		elseif current == ControlState.Default then
			if ref4.current == ControlState.Hover then
				setActive(false)
				ref2.current = false
				ref.current = false
			elseif ref4.current == ControlState.Selected then
				if
					(not FFlagShowUnibarOnVirtualCursor or not GamepadService.GamepadCursorEnabled)
					and GuiService.SelectedCoreObject
					and string.find(GuiService.SelectedCoreObject.Name, UnibarConstants.ICON_NAME_PREFIX)
				then
					Service:enableFocusNav()
				end
				FocusUtils.MenuIconSelectedSignal:set(false)
			end
		end

		ref4.current = current
	end, {})

	local callback2 = React.useCallback(function()
		setActive(false)
		ref.current = true
		if fn() then -- inferred equivalent call
			return
		end
		local SettingsHub = require(parent.Settings.SettingsHub)
		SettingsHub:ToggleVisibility(InGameMenuConstants.AnalyticsMenuOpenTypes.TopbarButton)
	end, {})

	local function renderWithTooltipCompat(p, p2, callback)
		if isSpatial() then
			local function fn3(guiObject)
				setState2(guiObject.AbsoluteSize)
				setState3(guiObject.AbsolutePosition)
			end
			local renderFunction = React.useCallback(function(vector2: Vector2)
				return React.createElement(TooltipCallout, {
					textAlignment = Enum.TextXAlignment.Center,
					headerText = p.headerText,
					orientation = TooltipOrientation.Top,
					distanceOffset = 0,
					triggerPointCenter = Vector2.new(
						state3.X + state2.X / 2,
						vector2.Y - SPATIAL_TOOLTIP_SPACING
					),
					contentOffsetVector = Vector2.zero,
					triggerPointRadius = Vector2.zero,
				})
			end, { p, state3, state2 })
			local createElement = React.createElement
			local fragment = React.Fragment

			local children = {}
			if p2.active and state2 and Panel3DInSpatialUI then
				children.VRSpatialTooltip = React.createElement(Panel3DInSpatialUI, {
					panelType = PanelType.ToolTipsContainer,
					renderFunction = renderFunction,
				})
			else
				children.VRSpatialTooltip = nil
			end

			children.MenuIconTriggerPoint = callback(fn3)
			return createElement(fragment, nil, children)
		end

		return withTooltip(p, p2, callback)
	end

	local callback3 = React.useCallback(function(p)
		return React.createElement(View, {
			tag = "radius-circle aspect-1-1",
			backgroundStyle = if not isSideSheetEnabled
				then state:map(function(amount)
					overMedia_0.Transparency *= amount
					return overMedia_0
				end)
				else nil,

			Size = if data.buttonSize then UDim2.fromOffset(data.buttonSize, data.buttonSize) else UDim2.fromScale(1, 1),
			NextSelectionRight = child,
			selection = if not isSideSheetEnabled
				then {
					Selectable = true,
					SelectionImageObject = selectionImageObject,
				}
				else { Selectable = false },
			selectionGroup = {
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
				SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			},
			ref = data.menuIconRef,
			onAbsoluteSizeChanged = p,
			onAbsolutePositionChanged = p,
			onActivated = if not isSideSheetEnabled then callback2 else nil,
			onStateChanged = if not isSideSheetEnabled then callback else nil,
		}, {
			BadgeOver12 = if data.showBadgeOver12 then React.createElement(BadgeOver12) else nil,
			Icon = React.createElement(Icon, {
				name = Foundation.Enums.IconName.Tilt,
				size = motion.size,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				style = style,
			}),
		})
	end, {
		state,
		child,
		selectionImageObject,
		callback2,
		callback,
		data.showBadgeOver12,
		style,
		overMedia_0,
		data.buttonSize,
	})

	return renderWithTooltipCompat(v, v2, callback3)
end
return MenuIcon