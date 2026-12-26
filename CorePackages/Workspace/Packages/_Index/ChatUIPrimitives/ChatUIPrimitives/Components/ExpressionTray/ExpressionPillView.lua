local TweenService = game:GetService("TweenService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local FFlagExpChatExpressionPillSelectableOnCooldown = require(ChatUIPrimitives.Flags.FFlagExpChatExpressionPillSelectableOnCooldown)

local function ExpressionPillView(props)
	local tokens = Foundation.Hooks.useTokens()
	local circle = tokens.Radius.Circle
	local cooldownEndsAt = props.cooldownEndsAt
	local cooldownDurationSeconds = props.cooldownDurationSeconds
	local flag = cooldownEndsAt ~= nil and os.clock() < cooldownEndsAt

	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if state == nil and guiObject and guiObject.AbsoluteSize.X > 0 then
			setState(guiObject.AbsoluteSize)
		end
	end, { state })

	local callback = React.useCallback(function()
		props.onActivated(props.content)
	end, { props.onActivated, props.content })

	local onActivated = callback
	if FFlagExpChatExpressionPillSelectableOnCooldown then
		onActivated = React.useCallback(function()
			if cooldownEndsAt ~= nil and cooldownEndsAt > os.clock() then
				return
			end
			callback()
		end, { cooldownEndsAt, callback })
	end

	React.useEffect(function()
		if cooldownEndsAt == nil or state == nil then
			return
		end
		local current = ref.current
		if current == nil then
			return
		end
		local timeLeft = cooldownEndsAt - os.clock()
		if timeLeft <= 0 then
			return
		end
		local clamped = math.clamp(timeLeft / cooldownDurationSeconds, 0, 1)
		current.Size = UDim2.fromOffset(state.X * clamped, state.Y)
		local tween = TweenService:Create(current, TweenInfo.new(timeLeft, Enum.EasingStyle.Linear), {
			Size = UDim2.fromOffset(0, state.Y),
		})
		tween:Play()
		return function()
			tween:Cancel()
			tween:Destroy()
		end
	end, { cooldownEndsAt, state, cooldownDurationSeconds })

	return React.createElement(Foundation.View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		LayoutOrder = props.layoutOrder or 0,
		tag = "size-0-800 auto-x radius-circle clip",
		backgroundStyle = tokens.Color.ActionStandard.Background,
		onActivated = onActivated,
		isDisabled = not FFlagExpChatExpressionPillSelectableOnCooldown and flag,
		cursor = {
			radius = UDim.new(0, circle),
			offset = math.floor(tokens.Stroke.Thicker) * 2,
			borderWidth = math.floor(tokens.Stroke.Thicker),
		},
		ref = props.buttonRef,
	}, {
		CooldownClipFrame = if flag and cooldownEndsAt ~= nil and state ~= nil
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

return React.memo(ExpressionPillView)