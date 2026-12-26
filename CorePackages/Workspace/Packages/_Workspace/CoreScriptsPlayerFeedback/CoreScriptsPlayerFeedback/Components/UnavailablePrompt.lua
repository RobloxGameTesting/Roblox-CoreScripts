local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useScreenSize = require(parent.CoreScriptsRoactCommon).useScreenSize
local useLastInputMethod = require(parent.FocusNavigationUtils).useLastInputMethod

local GuiService = game:GetService("GuiService")

local useEscapeDismiss = require(CoreScriptsPlayerFeedback.Hooks.useEscapeDismiss)

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local memo = React.memo(function(p)
	local screenSize = useScreenSize()
	local style = useStyle()
	local ref = React.useRef(nil)

	local lastInputMethod = useLastInputMethod()
	local state, setState = React.useState(false)

	React.useEffect(function()
		if not state and (lastInputMethod == "Keyboard" or lastInputMethod == "Gamepad") then
			setState(true)
		end
	end, { state, lastInputMethod })

	local localization = useLocalization({
		Title = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Title",
		HeaderUnder13 = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Header.Under13",
		HintUnder13 = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Hint.Under13",
		HeaderRateLimited = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Header.RateLimited",
		HintRateLimited = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Hint.RateLimited",
		HeaderDefault = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Header.Default",
		HintDefault = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.Hint.Default",
		OkayButton = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Unavailable.OkayButton",
	})

	local _title = localization.Title
	local text, text2

	if p.reason == "Under13" then
		text = localization.HeaderUnder13
		text2 = localization.HintUnder13
	elseif p.reason == "RateLimited" then
		text = localization.HeaderRateLimited
		text2 = localization.HintRateLimited
	else
		text = localization.HeaderDefault
		text2 = localization.HintDefault
	end

	local middleContent = React.useCallback(function()
		local body = style.Font.Body
		local header2 = style.Font.Header2 or style.Font.Body
		local baseSize = style.Font.BaseSize
		local textSize = math.floor(header2.RelativeSize * baseSize)
		local textSize2 = math.floor(body.RelativeSize * baseSize)
		return React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			}),
			Header = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Text = text,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = style.Theme.TextEmphasis.Color,
				TextTransparency = style.Theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
				TextSize = textSize,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
			}),
			Hint = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Text = text2,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = style.Theme.TextMuted.Color,
				TextTransparency = style.Theme.TextMuted.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				TextSize = textSize2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 2,
			}),
		})
	end, { style, text, text2 })

	local callback = React.useCallback(function()
		p.closePrompt()
	end, { p.closePrompt })

	useEscapeDismiss("UnavailablePromptCancel", callback)

	local buttonRef = React.useCallback(function(current)
		ref.current = current
		if state and current then
			pcall(function()
				GuiService:Select(current)
			end)
		end
	end, { state })

	React.useEffect(function()
		if not state then
			return
		end
		local current = ref.current
		if current then
			pcall(function()
				GuiService:Select(current)
			end)
		end
	end, { state })

	local buttonStackInfo = React.useMemo(function()
		return {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = callback,
						text = localization.OkayButton,
						isDelayedInput = false,
						enableInputDelayed = false,
						delayInputSeconds = 1,
						isDisabled = false,
						buttonRef = buttonRef,
					},
					isDefaultChild = state,
				},
			},
		}
	end, { callback, localization.OkayButton, state, buttonRef })

	return React.createElement(InteractiveAlert, {
		title = localization.Title,
		buttonStackInfo = buttonStackInfo,
		isMiddleContentFocusable = false,
		middleContent = middleContent,
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = screenSize,
		defaultChildRef = if state then ref else nil,
		isRoactGamepadEnabled = state,
		onCloseClicked = callback,
	})
end)

return memo