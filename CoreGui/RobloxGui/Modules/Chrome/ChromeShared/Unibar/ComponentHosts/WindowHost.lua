local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VRService = game:GetService("VRService")

local ReactOtter = require(CorePackages.Packages.ReactOtter)
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)
local getUIScale = Display.GetDisplayStore(false).getUIScale

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local Interactable = UIBlox.Core.Control.Interactable
local useStyleSheet = Foundation.Hooks.useStyleSheet

local MouseIconOverrideService = require(CorePackages.Workspace.Packages.CoreScriptsCommon).MouseIconOverrideService
local Symbol = require(CorePackages.Workspace.Packages.AppCommonLib).Symbol
local SelfieViewCursorOverride = Symbol.named("SelfieViewCursorOverride")

local debounce = require(ChromeShared.Utility.debounce)
local Service = require(ChromeShared.Service)
local Constants = require(ChromeShared.Unibar.Constants)
local Chrome = require(CorePackages.Workspace.Packages.Chrome)
local ChromeAnalytics = require(ChromeShared.Analytics.ChromeAnalytics)
local shouldRejectMultiTouch = require(ChromeShared.Utility.shouldRejectMultiTouch)

local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen

local useSelector = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useSelector

local defineFastInt = game:DefineFastInt("ChromeWindowLayoutOrder", 2)

local defineFastFlag = game:DefineFastFlag("FixWindowDragError", false)
local defineFastFlag2 = game:DefineFastFlag("FixWindowDragStaleConnection", false)

local Flags = require(ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local FFlagKeepSideSheetOpenBesideMenu = InExperienceSideSheet.Flags.FFlagKeepSideSheetOpenBesideMenu

local useWindowSize = require(ChromeShared.Hooks.useWindowSize)

local options = {
	dampingRatio = 1,
	frequency = 3,
}
local _ = {
	INTEGRATION = 1,
	CLOSE_BUTTON = 2,
	INPUT_SHIELD = 3,
	INPUT_WRAPPER = 4,
}

local flag = false

local function WindowHost(p)
	local windowSize = useWindowSize(p.integration.integration)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = if FFlagKeepSideSheetOpenBesideMenu then React.useRef(nil) else nil

	local visible, setVisible = React.useBinding(false)
	local v = 0
	local v2 = React.useMemo(function()
		return nil
	end, {})

	local state, setState = React.useBinding(false)
	local state2, setState2 = React.useBinding(false)

	local mapped = if FFlagTopBarSignalizeMenuOpen
		then React.joinBindings({ state, state2 }):map(function(list)
			return list[1] or list[2]
		end)
		else nil

	local v3 = if not FFlagTopBarSignalizeMenuOpen
		then useSelector(function(p)
			return p.displayOptions.menuOpen or p.displayOptions.inspectMenuOpen
		end)
		else nil

	local state3 = false

	local v4 = false
	if FFlagKeepSideSheetOpenBesideMenu then
		local setState3
		state3, setState3 = React.useState(function()
			return InExperienceSideSheet.isWindowBesideSideSheet(p.integration.integration.sideSheetOpenBehavior)
				and InExperienceSideSheet.getSideSheetVisibility(false)
				and InExperienceSideSheet.getHasRoomForPeoplePage()
		end)

		local state4, setState4 = React.useState(function()
			return InExperienceSideSheet.getSideSheetVisibility(false)
		end)

		React.useEffect(function()
			return Signals.createEffect(function(p)
				setState4(InExperienceSideSheet.getSideSheetVisibility(p))
				if not InExperienceSideSheet.getHasRoomForPeoplePage(p) then
					setState3(false)
				end
			end)
		end, {})

		v4 = state4 and not state3

		React.useEffect(function()
			if not state3 then
				return nil
			end
			local id = p.integration.id
			if InExperienceSideSheet.getWindowShownBesideSideSheet(false) ~= id then
				InExperienceSideSheet.registerInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()
				InExperienceSideSheet.setWindowShownBesideSideSheet(id)
				InExperienceSideSheet.registerInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
			end
			return function()
				local v = InExperienceSideSheet.getSideSheetVisibility(false)
					and not InExperienceSideSheet.getHasRoomForPeoplePage(false)
				if not v and InExperienceSideSheet.getWindowShownBesideSideSheet(false) == id then
					InExperienceSideSheet.setWindowShownBesideSideSheet(nil)
				end
			end
		end, { state3, p.integration.id })
	end

	local state4, setState3 = React.useBinding(false)

	local animatedBinding, callback = ReactOtter.useAnimatedBinding(windowSize.X.Offset)
	local animatedBinding2, callback2 = ReactOtter.useAnimatedBinding(windowSize.Y.Offset)

	local callback3 = React.useCallback(function()
		return Vector2.new(animatedBinding:getValue(), animatedBinding2:getValue())
			* (p.integration.integration.windowAnchorPoint or Vector2.zero)
	end, { animatedBinding, animatedBinding2, p.integration })

	local v5
	if FFlagKeepSideSheetOpenBesideMenu then
		v5 = { state3, windowSize.X.Offset }
	else
		v5 = { windowSize.X.Offset }
	end

	local v6
	if FFlagKeepSideSheetOpenBesideMenu then
		v6 = { state3, windowSize.Y.Offset }
	else
		v6 = { windowSize.Y.Offset }
	end

	React.useEffect(function()
		if FFlagKeepSideSheetOpenBesideMenu and state3 or animatedBinding:getValue() == 0 then
			callback((ReactOtter.instant(windowSize.X.Offset)))
		else
			callback(ReactOtter.spring(windowSize.X.Offset, options))
		end
	end, v5)

	React.useEffect(function()
		if FFlagKeepSideSheetOpenBesideMenu and state3 or animatedBinding2:getValue() == 0 then
			callback2((ReactOtter.instant(windowSize.Y.Offset)))
		else
			callback2(ReactOtter.spring(windowSize.Y.Offset, options))
		end
	end, v6)

	if FFlagTopBarSignalizeMenuOpen then
		React.useEffect(function()
			local effect = Signals.createEffect(function(p)
				local inspectAndBuyOpen = CoreGuiCommon.Stores.GetInspectAndBuyStore(p).getInspectAndBuyOpen(p)
				setState2(inspectAndBuyOpen)
			end)

			SettingsShowSignal:connect(function(p)
				setState(p)
			end)

			return function()
				effect()
			end
		end, {})
	end

	React.useEffect(function()
		local connection
		local inputObject
		local dragConnection = Service:dragConnection(p.integration.id)

		if dragConnection then
			connection = dragConnection.connection
			inputObject = dragConnection.inputObject
		end
		assert(ref.current ~= nil)
		assert(ref.current.Parent ~= nil)

		local current = ref.current
		local screenGui = ref.current:FindFirstAncestorWhichIsA("ScreenGui")
		local absoluteSize = screenGui.AbsoluteSize

		if connection ~= nil and (not FFlagKeepSideSheetOpenBesideMenu or not state3) then
			ref2 = connection
			if FFlagKeepSideSheetOpenBesideMenu and ref3 then
				ref3.current = connection
			end
			setVisible(true)

			if ref2 then
				callback((ReactOtter.instant(Constants.WINDOW_ICON_SIZE)))
				callback2((ReactOtter.instant(Constants.WINDOW_ICON_SIZE)))

				task.defer(callback, ReactOtter.spring(windowSize.X.Offset, options))
				task.defer(callback2, ReactOtter.spring(windowSize.Y.Offset, options))

				local vector3 = Vector3.new(ref.current.AbsolutePosition.X, ref.current.AbsolutePosition.Y, 0)

				ChromeAnalytics.default:setWindowDefaultPosition(
					p.integration.id,
					Vector2.new(vector3.X, vector3.Y)
				)

				ref2.current = UserInputService.InputChanged:Connect(function(input, _)
					local position = input.Position

					if shouldRejectMultiTouch(inputObject, input) then
						return
					end

					local difference = position - vector3
					local vector = {
						X = math.clamp((difference + vector3).X, 0, absoluteSize.X),
						Y = math.clamp((difference + vector3).Y, 0, absoluteSize.Y),
					}

					current.Position = UDim2.fromOffset(vector.X, vector.Y)
				end)
			end
		else
			if FFlagKeepSideSheetOpenBesideMenu and connection ~= nil then
				if connection.current then
					connection.current:Disconnect()
					connection.current = nil
				end
				Service:gesture(p.integration.id, nil)
			end

			local vector

			if FFlagTokenizeUnibarConstantsWithStyleProvider and p.position then
				local uiScale = getUIScale(false)
				local xOffset = uiScale * p.position.X.Offset
				local yOffset = uiScale * p.position.Y.Offset

				vector = UDim2.new(p.position.X.Scale, xOffset, p.position.Y.Scale, yOffset)
			else
				vector = p.position or UDim2.new()
			end
			if p.integration.integration.cachePosition then
				local windowPosition = Service:windowPosition(p.integration.id) or UDim2.new()
				local x = if windowPosition.X.Scale == 1 then absoluteSize.X else 0
				local udim = UDim2.new(0, x + windowPosition.X.Offset, 0, windowPosition.Y.Offset)
				current.Position = udim
			else
				local x = if vector.X.Scale == 1 then absoluteSize.X else 0
				current.Position = UDim2.new(0, x + vector.X.Offset, 0, vector.Y.Offset)
			end

			if FFlagKeepSideSheetOpenBesideMenu and state3 then
				local besideSideSheetWindowArea = InExperienceSideSheet.getBesideSideSheetWindowArea()
				if besideSideSheetWindowArea then
					current.Position = UDim2.fromOffset(
						besideSideSheetWindowArea.position.X,
						besideSideSheetWindowArea.position.Y
					)
				end
			end
		end
	end, {})

	if FFlagKeepSideSheetOpenBesideMenu then
		React.useEffect(function()
			if not state3 then
				return nil
			end
			return Signals.createEffect(function(p)
				local besideSideSheetWindowArea = InExperienceSideSheet.getBesideSideSheetWindowArea(p)
				if besideSideSheetWindowArea and ref.current then
					ref.current.Position = UDim2.fromOffset(
						besideSideSheetWindowArea.position.X,
						besideSideSheetWindowArea.position.Y
					)
				end
			end)
		end, { state3 })
	end

	local callback4 = React.useCallback(function(udim: UDim2)
		if p.integration.integration.cachePosition then
			Service:updateWindowPosition(p.integration.id, udim)
		end
	end, { p.integration })

	local callback5 = React.useCallback(function()
		if not VRService.VREnabled then
			flag = true
			MouseIconOverrideService.push(SelfieViewCursorOverride, Enum.OverrideMouseIconBehavior.ForceShow)
		end
	end)

	local callback6 = React.useCallback(function()
		if flag then
			flag = false
			MouseIconOverrideService.pop(SelfieViewCursorOverride)
		end
	end)

	local v7 = if FFlagKeepSideSheetOpenBesideMenu then { callback3, state3 } else { callback3 }
	local callback7 = React.useCallback(function(_, input)
		if FFlagKeepSideSheetOpenBesideMenu and state3 then
			return
		end

		assert(ref.current ~= nil)
		assert(ref.current.Parent ~= nil)

		local current = ref.current
		local screenGui = ref.current:FindFirstAncestorWhichIsA("ScreenGui")
		local absoluteSize = screenGui.AbsoluteSize

		local vector = callback3()

		local position = input.Position
		local vector3 = Vector3.new(
			ref.current.AbsolutePosition.X + vector.X,
			ref.current.AbsolutePosition.Y + vector.Y,
			0
		)

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			ChromeAnalytics.default:onWindowTouchBegan(
				p.integration.id,
				Vector2.new(ref.current.AbsolutePosition.X, ref.current.AbsolutePosition.Y)
			)

			if defineFastFlag2 and ref2.current then
				ref2.current:Disconnect()
				ref2.current = nil
				setVisible(false)
			end

			if (defineFastFlag2 or not ref2.current) and not state4:getValue() then
				local vector_2 = {
					X = math.clamp(
						vector3.X,
						0,
						if defineFastFlag then math.max(0, absoluteSize.X - (animatedBinding:getValue() - vector.X)) else absoluteSize.X - (animatedBinding:getValue() - vector.X)
					),

					Y = math.clamp(
						vector3.Y,
						0,
						if defineFastFlag then math.max(0, absoluteSize.Y - (animatedBinding2:getValue() - vector.Y)) else absoluteSize.Y - (animatedBinding2:getValue() - vector.Y)
					),
				}

				current.Position = UDim2.fromOffset(vector_2.X, vector_2.Y)
				ref2.current = UserInputService.InputChanged:Connect(function(input2, _)
					if shouldRejectMultiTouch(input, input2) then
						return
					end

					local inputPosition = input2.Position
					local offset = inputPosition - position

					v = if defineFastFlag2 then offset.Magnitude else v + offset.Magnitude

					if v > Constants.WINDOW_MIN_DRAG_DISTANCE then
						setVisible(true)

						local vector_3 = {
							X = math.clamp(
								(offset + vector3).X,
								vector.X,
								if defineFastFlag then math.max(
									vector.X,
									absoluteSize.X - (animatedBinding:getValue() - vector.X)
								) else absoluteSize.X - (animatedBinding:getValue() - vector.X)
							),

							Y = math.clamp(
								(offset + vector3).Y,
								vector.Y,
								if defineFastFlag then math.max(
									vector.Y,
									absoluteSize.Y - (animatedBinding2:getValue() - vector.Y)
								) else absoluteSize.Y - (animatedBinding2:getValue() - vector.Y)
							),
						}

						current.Position = UDim2.fromOffset(vector_3.X, vector_3.Y)
						ChromeAnalytics.default:onWindowDrag(p.integration.id, inputPosition)
					end
				end)
			end
		end
	end, v7)

	local function fn(current): boolean
		local parent = current.Parent

		local offset = current.Position.X.Offset
		local yOffset = current.Position.Y.Offset

		local vector = callback3()

		local absoluteSize = parent.AbsoluteSize

		return offset < vector.X
			or offset > absoluteSize.X - (animatedBinding:getValue() - vector.X)
			or yOffset < vector.Y
			or yOffset > absoluteSize.Y - (animatedBinding2:getValue() - vector.Y)
	end

	local v8
	if FFlagKeepSideSheetOpenBesideMenu then
		v8 = { callback3, state3, p.integration, windowSize }
	else
		v8 = { callback3 }
	end
	local callback8 = React.useCallback(function(flag: boolean?)
		if ref == nil or ref.current == nil then
			return
		end
		assert(ref.current ~= nil)
		assert(ref.current.Parent ~= nil)

		local current = ref.current

		if FFlagKeepSideSheetOpenBesideMenu and state3 then
			local besideSideSheetWindowArea = InExperienceSideSheet.getBesideSideSheetWindowArea()
			if besideSideSheetWindowArea then
				current.Position = UDim2.fromOffset(
					besideSideSheetWindowArea.position.X,
					besideSideSheetWindowArea.position.Y
				)
			end
			return
		end

		local offset = current.Position.X.Offset
		local yOffset = current.Position.Y.Offset

		if v2 and v2.PlaybackState == Enum.PlaybackState.Playing then
			v2:Cancel()
		end

		if fn(current) then
			if current == nil then
				return
			end

			local parent = ref.current.Parent

			local vector = callback3()

			local absoluteSize = parent.AbsoluteSize

			local xOffset = 0
			local yOffset2 = 0
			if absoluteSize.X > animatedBinding:getValue() then
				xOffset = math.clamp(
					offset,
					vector.X,
					absoluteSize.X - (animatedBinding:getValue() - vector.X)
				)
			end

			if absoluteSize.Y > animatedBinding2:getValue() then
				yOffset2 = math.clamp(
					yOffset,
					vector.Y,
					absoluteSize.Y - (animatedBinding2:getValue() - vector.Y)
				)
			end

			local udim = UDim2.new(0, xOffset, 0, yOffset2)

			callback4(udim)
			if flag then
				current.Position = udim
			else
				setState3(true)

				local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
				v2 = TweenService:Create(current, tweenInfo, { Position = udim })
				assert(v2 ~= nil)
				v2.Completed:Connect(function(_)
					setState3(false)
					v2 = nil
				end)
				v2:Play()
			end
		else
			callback4(UDim2.new(0, offset, 0, yOffset))
		end
	end, v8)

	local v9 = if FFlagKeepSideSheetOpenBesideMenu then { callback8 } else {}
	local callback9 = React.useCallback(function(_, input)
		v = 0

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if ref.current then
				ChromeAnalytics.default:onWindowTouchEnded(
					p.integration.id,
					Vector2.new(ref.current.AbsolutePosition.X, ref.current.AbsolutePosition.Y),
					fn(ref.current)
				)
			end

			local currentRef = ref2
			if FFlagKeepSideSheetOpenBesideMenu and ref3 and ref3.current then
				currentRef = ref3.current
			end
			if currentRef.current then
				currentRef.current:Disconnect()
				currentRef.current = nil
				setVisible(false)
				Service:gesture(p.integration.id, nil)
				callback8()
			end
		end
	end, v9)

	local currentDefineFastInt = defineFastInt
	if FFlagKeepSideSheetOpenBesideMenu and state3 then
		currentDefineFastInt = InExperienceSideSheet.Constants.WindowBesideSideSheetDisplayOrder
	end

	local styleSheet = useStyleSheet()

	return ReactRoblox.createPortal({
		Name = React.createElement("ScreenGui", {
			Name = Constants.WINDOW_HOST_GUI_NAME .. ":" .. p.integration.id,
			IgnoreGuiInset = if FFlagKeepSideSheetOpenBesideMenu then state3 else nil,
			Enabled = if FFlagKeepSideSheetOpenBesideMenu then not v4 else nil,

			[React.Change.AbsoluteSize] = debounce(function()
				callback8()
			end, 0.2),
			DisplayOrder = if FFlagTopBarSignalizeMenuOpen and mapped then mapped:map(function(value)
					return if value then -1 else currentDefineFastInt
				end)
				elseif v3 then -1
				else currentDefineFastInt,

			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			WindowFrame = React.createElement(
				"Frame",
				{
					Size = React.joinBindings({ animatedBinding, animatedBinding2 }):map(function(list): UDim2
						callback8(true)
						return UDim2.fromOffset(list[1], list[2])
					end),
					LayoutOrder = 1,
					ref = ref,
					BorderSizePixel = 0,
					AnchorPoint = if p.integration.integration.windowAnchorPoint
						then p.integration.integration.windowAnchorPoint
						else nil,
					BackgroundTransparency = 1,
				},
				{
					WindowWrapper = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					}, {
						Integration = p.integration.component(p) or nil,

						InputShield = React.createElement(Interactable, {
							ZIndex = 3,
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							Visible = visible,
						}),
						InputWrapper = React.createElement("Frame", {
							ZIndex = 4,
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							[React.Event.InputBegan] = callback7,
							[React.Event.InputEnded] = callback9,
							[React.Event.MouseEnter] = callback5,
							[React.Event.MouseLeave] = callback6,
							[React.Event.Destroying] = callback6,
						}),
					}),
				}
			),
			FoundationStyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet }),
		}),
	}, CoreGui)
end

return WindowHost