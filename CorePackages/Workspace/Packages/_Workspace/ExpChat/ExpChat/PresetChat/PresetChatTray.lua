local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Otter = require(parent.Otter)
local SignalsReact = require(parent.SignalsReact)

local FFlagExpChatPresetTrayDismissAnalytics = require(ExpChat.Flags.FFlagExpChatPresetTrayDismissAnalytics)
local Config = require(ExpChat.Config)
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local PresetChatContainer = require(script.Parent.PresetChatContainer)
local useAutoTrayHeight = require(script.Parent.useAutoTrayHeight)
local setIsPresetTrayOpen = require(script.Parent.Thunks.setIsPresetTrayOpen)
local CompactWidthThreshold = Config.PresetTray.CompactWidthThreshold
local SlideSpring = Config.PresetTray.SlideSpring

local function isCompactMode(): boolean -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	if currentCamera then
		return currentCamera.ViewportSize.X < CompactWidthThreshold
	end
	return false
end

local function PresetChatTray(props)
	local presetChatStore = GetPresetChatStore(false)
	local signalState = SignalsReact.useSignalState(presetChatStore.getIsTrayOpen)
	local compactMode = isCompactMode() -- inferred equivalent call
	local tokens = Foundation.Hooks.useTokens()

	local autoTrayHeight, fn = useAutoTrayHeight()

	local state, setState = React.useState(false)
	local state2, setState2 = React.useBinding(1)
	local ref = React.useRef(nil)
	local state3, setState3 = React.useState(0)
	local state4, setState4 = React.useState(0)
	local state5, setState5 = React.useState(GuiService.TopbarInset.Height)
	local clamped = math.max(0, state3 - state4 - state5)
	local yOffset = autoTrayHeight + clamped

	React.useEffect(function()
		local topbarInsetChangedConnection = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
			setState5(GuiService.TopbarInset.Height)
		end)
		return function()
			topbarInsetChangedConnection:Disconnect()
		end
	end, {})

	local state6, setState6 = React.useState(false)

	local callback = React.useCallback(function(guiObject)
		setState3(guiObject.AbsoluteSize.Y)
		setState6(guiObject.AbsoluteSize.Y > guiObject.AbsoluteSize.X)
	end, {})

	local callback2 = React.useCallback(function(guiObject)
		setState4(guiObject.AbsoluteSize.Y)
		fn(guiObject)
	end, { fn })

	local callback3 = React.useCallback(function()
		setIsPresetTrayOpen(presetChatStore, false)
	end, { presetChatStore })

	React.useEffect(function()
		if signalState then
			setState(true)
			if ref.current then
				ref.current:destroy()
			end
			local singleMotor = Otter.createSingleMotor(1)
			ref.current = singleMotor
			singleMotor:onStep(function(p)
				setState2(p)
			end)
			singleMotor:setGoal(Otter.spring(0, SlideSpring))
		elseif ref.current then
			ref.current:setGoal(Otter.spring(1, SlideSpring))
			ref.current:onComplete(function()
				setState(false)
			end)
		end
	end, { signalState })

	React.useEffect(function()
		return function()
			if ref.current then
				ref.current:destroy()
				ref.current = nil
			end
		end
	end, {})

	React.useEffect(function()
		if not signalState then
			return
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, _)
			if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
				setIsPresetTrayOpen(presetChatStore, false)
			end
		end)

		local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
			if FFlagExpChatPresetTrayDismissAnalytics then
				setIsPresetTrayOpen(presetChatStore, false)
			else
				presetChatStore.setIsTrayOpen(false)
			end
		end)

		return function()
			inputBeganConnection:Disconnect()
			menuOpenedConnection:Disconnect()
		end
	end, { signalState, presetChatStore, setIsPresetTrayOpen })

	if not state then
		return nil
	end

	return React.createElement(React.Fragment, nil, {
		OuterScreenGui = React.createElement("ScreenGui", {
			DisplayOrder = 9,
			ScreenInsets = Enum.ScreenInsets.None,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			SizeTracker = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				[React.Change.AbsoluteSize] = callback,
			}),
			FullFrame = if not state6
				then React.createElement(Foundation.View, {
					AnchorPoint = Vector2.new(0, 1),
					Position = state2:map(function(value)
						return UDim2.new(0, 0, 1, math.round(value * yOffset))
					end),
					Size = UDim2.new(1, 0, 0, yOffset),
					tag = "bg-surface-200",
				})
				else nil,
		}),

		InnerScreenGui = React.createElement("ScreenGui", {
			DisplayOrder = 10,
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			Backdrop = React.createElement("TextButton", {
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, 1),
				Text = "",
				ZIndex = 1,
				[React.Event.Activated] = callback3,
				[React.Change.AbsoluteSize] = callback2,
			}),
			Tray = React.createElement(Foundation.View, {
				AnchorPoint = Vector2.new(0, 1),
				Position = state2:map(function(value)
					return UDim2.new(0, 0, 1, math.round(value * autoTrayHeight))
				end),
				Size = UDim2.new(1, 0, 0, autoTrayHeight),
				tag = "stroke-standard stroke-default bg-surface-200",
				ClipsDescendants = true,
				ZIndex = 1,
			}, {
				Handle = React.createElement(Foundation.View, {
					Size = UDim2.new(0, Config.PresetTray.HandleWidth, 0, tokens.Padding.XSmall),
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, tokens.Padding.XSmall),
					ZIndex = 2,
					tag = "bg-divider radius-full",
				}),
				Content = React.createElement(Foundation.View, {
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromScale(0, 0),
					tag = "auto-xy",
				}, {
					Container = React.createElement(PresetChatContainer, {
						textChannel = props.textChannel,
						compact = compactMode,
						shouldShowKeyboardButton = true,
						onSendChat = props.onSendChat,
						onSendGlobalChat = props.onSendGlobalChat,
					}),
				}),
			}),
		}),
	})
end

return React.memo(PresetChatTray)