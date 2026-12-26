local TweenService = game:GetService("TweenService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local PresetCooldownContext = require(script.Parent.PresetCooldownContext)

local v = ExpChatShared.Flags.FIntPresetChatCooldownLuaMs / 1000

local function PresetMessageButton(props)
	local tokens = Foundation.Hooks.useTokens()
	local circle = tokens.Radius.Circle
	local presetCooldown = React.useContext(PresetCooldownContext)
	local isCooldownActive = presetCooldown ~= nil and presetCooldown.isCooldownActive
	local endsAt = if presetCooldown ~= nil then presetCooldown.endsAt else nil

	local onActivated = React.useCallback(function()
		props.onActivated(props.presetId)
	end, { props.onActivated, props.presetId })

	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if state == nil and guiObject and guiObject.AbsoluteSize.X > 0 then
			setState(guiObject.AbsoluteSize)
		end
	end, { state })

	React.useEffect(function()
		if endsAt == nil or state == nil then
			return
		end
		local current = ref.current
		if current == nil then
			return
		end
		local timeLeft = endsAt - os.clock()
		if timeLeft <= 0 then
			return
		end
		local clamped = math.clamp(timeLeft / v, 0, 1)
		current.Size = UDim2.fromOffset(state.X * clamped, state.Y)
		local tween = TweenService:Create(current, TweenInfo.new(timeLeft, Enum.EasingStyle.Linear), {
			Size = UDim2.fromOffset(0, state.Y),
		})
		tween:Play()
		return function()
			tween:Cancel()
			tween:Destroy()
		end
	end, { endsAt, state })

	return React.createElement(Foundation.View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		LayoutOrder = props.layoutOrder or 0,
		tag = "size-0-800 auto-x radius-circle clip",
		backgroundStyle = tokens.Color.ActionStandard.Background,
		onActivated = onActivated,
		isDisabled = isCooldownActive,
		cursor = {
			radius = UDim.new(0, circle),
			offset = math.floor(tokens.Stroke.Thicker) * 2,
			borderWidth = math.floor(tokens.Stroke.Thicker),
		},
		ref = props.buttonRef,
	}, {
		CooldownClipFrame = if isCooldownActive and endsAt ~= nil and state ~= nil
			then React.createElement("Frame", {
				ref = ref,
				Size = UDim2.fromOffset(state.X, state.Y),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				CooldownOverlay = React.createElement("Frame", {
					Size = UDim2.new(0, state.X, 1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = tokens.Color.Shift.Shift_400.Color3,
					BackgroundTransparency = tokens.Color.Shift.Shift_400.Transparency,
					BorderSizePixel = 0,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, circle),
					}),
				}),
			})
			else nil,

		Text = React.createElement(Foundation.Text, {
			Text = props.text,
			textStyle = tokens.Color.ActionStandard.Foreground,
			tag = "size-0-full auto-x text-label-medium",
			padding = {
				left = UDim.new(0, tokens.Padding.Medium),
				right = UDim.new(0, tokens.Padding.Medium),
			},
			ZIndex = 2,
		}),
	})
end

return React.memo(PresetMessageButton)