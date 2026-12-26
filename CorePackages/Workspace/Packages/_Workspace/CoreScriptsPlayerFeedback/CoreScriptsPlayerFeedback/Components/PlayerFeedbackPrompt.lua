local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local CoreScriptsCommon = require(parent.CoreScriptsCommon)
local MouseIconOverrideService = CoreScriptsCommon.MouseIconOverrideService

local constants = require(CoreScriptsPlayerFeedback.constants)
local useEscapeDismiss = require(CoreScriptsPlayerFeedback.Hooks.useEscapeDismiss)

local useScreenSize = require(parent.CoreScriptsRoactCommon).useScreenSize
local useLastInputMethod = require(parent.FocusNavigationUtils).useLastInputMethod

local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local TelemetryService = game:GetService("TelemetryService")

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local component_assetscircle_21 = Images["component_assets/circle_21"]

local memo = React.memo(function(p)
	local screenSize = useScreenSize()
	local style = useStyle()
	local lastInputMethod = useLastInputMethod()
	local isRoactGamepadEnabled, setIsRoactGamepadEnabled = React.useState(false)

	React.useEffect(function()
		if not isRoactGamepadEnabled and (lastInputMethod == "Keyboard" or lastInputMethod == "Gamepad") then
			setIsRoactGamepadEnabled(true)
		end
	end, { isRoactGamepadEnabled, lastInputMethod })

	local localization = useLocalization({
		Title = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Title",
		Submit = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Submit",
		Submitting = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Submitting",
		Placeholder = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Placeholder",
		Intro = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Intro",
		Footer = "CoreScripts.FeedbackPrompt.FeedbackPrompt.Footer",
	})

	local text, setText = React.useState("")
	local isLoading, setIsLoading = React.useState(false)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if not isRoactGamepadEnabled then
			return
		end

		local current = ref.current
		if current then
			pcall(function()
				GuiService:Select(current)
			end)
		end
	end, { isRoactGamepadEnabled })

	local MIN_FEEDBACK_LENGTH = constants.MIN_FEEDBACK_LENGTH
	local MAX_FEEDBACK_LENGTH = constants.MAX_FEEDBACK_LENGTH
	local DELAYED_INPUT_ANIM_SEC = constants.DELAYED_INPUT_ANIM_SEC

	React.useEffect(function()
		MouseIconOverrideService.push("PlayerFeedbackPromptOverride", Enum.OverrideMouseIconBehavior.ForceShow)
		return function()
			MouseIconOverrideService.pop("PlayerFeedbackPromptOverride")
		end
	end, {})

	local onActivated = React.useCallback(function()
		if #text < MIN_FEEDBACK_LENGTH then
			return
		end
		if #text > MAX_FEEDBACK_LENGTH then
			return
		end
		setIsLoading(true)
		pcall(function()
			TelemetryService:LogCounter(
				{ eventName = "FeedbackPrompt_Submitted", backends = { "RobloxTelemetryCounter" } },
				{ customFields = {} },
				1
			)
		end)
		pcall(function()
			local SocialService = game:GetService("SocialService")
			if SocialService.SignalFeedbackSubmissionCompleted then
				SocialService:SignalFeedbackSubmissionCompleted(text)
			end
		end)
		p.closePrompt()
	end, { text })

	local onCloseClicked = React.useCallback(function()
		pcall(function()
			TelemetryService:LogCounter(
				{ eventName = "FeedbackPrompt_Cancelled", backends = { "RobloxTelemetryCounter" } },
				{ customFields = {} },
				1
			)
		end)
		pcall(function()
			local SocialService = game:GetService("SocialService")
			if SocialService.SignalFeedbackSubmissionPermissionDenied then
				SocialService:SignalFeedbackSubmissionPermissionDenied()
			end
		end)
		p.closePrompt()
	end, {})

	useEscapeDismiss("FeedbackPromptCancel", onCloseClicked)

	React.useEffect(function()
		ContextActionService:BindCoreActionAtPriority(
			"FeedbackPromptDisableGameControls",
			function(_, _, input)
				if input and input.KeyCode == Enum.KeyCode.Escape then
					return Enum.ContextActionResult.Pass
				end
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.ContextActionPriority.Low.Value,
			Enum.PlayerActions.CharacterForward,
			Enum.PlayerActions.CharacterBackward,
			Enum.PlayerActions.CharacterLeft,
			Enum.PlayerActions.CharacterRight,
			Enum.PlayerActions.CharacterJump
		)

		ContextActionService:BindCoreAction(
			"FeedbackPromptSubmit",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					local selectedCoreObject = GuiService.SelectedCoreObject
					if selectedCoreObject and selectedCoreObject:IsA("TextBox") then
						return Enum.ContextActionResult.Pass
					end
					onActivated()
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			Enum.KeyCode.ButtonA,
			Enum.KeyCode.Return
		)

		return function()
			ContextActionService:UnbindCoreAction("FeedbackPromptDisableGameControls")
			ContextActionService:UnbindCoreAction("FeedbackPromptSubmit")
		end
	end, { onActivated, onCloseClicked })

	React.useEffect(function()
		local function trySelect() -- 1 equivalent call inferred from this helper
			local current = ref.current
			if current then
				pcall(function()
					GuiService:Select(current)
				end)
			end
		end

		task.delay(0.05, trySelect)
		task.delay(0.1, trySelect)
		task.delay(0.15000000000000002, trySelect)
		task.delay(0.2, trySelect)
		task.delay(0.25, trySelect)

		local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
			:Connect(function()
				local selectedCoreObject = GuiService.SelectedCoreObject
				if selectedCoreObject == nil or selectedCoreObject and not selectedCoreObject.Parent then
					trySelect() -- inferred equivalent call
				end
			end)
		return function()
			selectedCoreObjectChangedConnection:Disconnect()
		end
	end, {})

	local title = localization.Title
	local localizationText = isLoading and localization.Submitting or localization.Submit
	local placeholder = localization.Placeholder

	local flag = MIN_FEEDBACK_LENGTH <= #text and MAX_FEEDBACK_LENGTH >= #text

	local callback = React.useCallback(function(guiObject)
		local text = guiObject.Text
		setText(text)
	end, {})

	local middleContent = React.useCallback(function()
		local body = style.Font.Body
		local baseSize = style.Font.BaseSize
		local textSize = math.floor(body.RelativeSize * baseSize)

		local y = math.clamp(screenSize.Y - 320, constants.MIN_TEXTBOX_HEIGHT, constants.MAX_TEXTBOX_HEIGHT)

		local yOffset = math.max(constants.MIN_TEXTBOX_HEIGHT, math.min(constants.MAX_TEXTBOX_HEIGHT, y))

		return React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, yOffset + 16 + 24),
			Selectable = false,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 16),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			}),
			Intro = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Text = localization.Intro,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = style.Theme.TextEmphasis.Color,
				TextTransparency = style.Theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				TextSize = textSize,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 0,
				Selectable = false,
			}),
			TextBoxFrame = React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, yOffset),
				LayoutOrder = 1,
				Selectable = false,
			}, {
				InputBg = React.createElement(ImageSetLabel, {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Image = component_assetscircle_21,
					ImageTransparency = style.Theme.UIMuted.Transparency,
					ImageColor3 = style.Theme.UIMuted.Color,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 9, 9),
					Selectable = false,
				}, {
					Padding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 12),
						PaddingBottom = UDim.new(0, 12),
						PaddingLeft = UDim.new(0, 12),
						PaddingRight = UDim.new(0, 12),
					}),
					TextBox = React.createElement("TextBox", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = text,
						PlaceholderText = placeholder,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						TextColor3 = style.Theme.TextEmphasis.Color,
						TextTransparency = style.Theme.TextEmphasis.Transparency,
						PlaceholderColor3 = style.Theme.TextMuted.Color,
						FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
						TextSize = textSize,
						ClearTextOnFocus = false,
						MultiLine = true,
						OverlayNativeInput = true,
						ref = ref,
						[React.Change.Text] = callback,
						[React.Tag] = "data-testid=feedbackTextBox",
					}),
				}),
			}),
		})
	end, { style, text, callback })

	local buttonStackInfo = React.useMemo(function()
		return {
			buttons = {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						onActivated = onActivated,
						text = localizationText,
						isDelayedInput = p.enableInputDelayed,
						enableInputDelayed = p.enableInputDelayed,
						delayInputSeconds = DELAYED_INPUT_ANIM_SEC,
						isDisabled = not flag,
						isLoading = isLoading,
					},
				},
			},
		}
	end, { onActivated, localizationText, p.enableInputDelayed, flag, isLoading })

	local footer = localization.Footer

	local footerContent = React.useCallback(function()
		local text = footer
		if type(text) == "string" and string.find(text, "Roblox Terms of Use", 1, true) then
			text = string.gsub(text, "Roblox Terms of Use", "<u>Roblox Terms of Use</u>", 1)
		end

		return React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			Pad = React.createElement("UIPadding", { PaddingTop = UDim.new(0, 12) }),
			Note = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Text = text,
				RichText = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextSize = math.floor(style.Font.CaptionHeader.RelativeSize * style.Font.BaseSize),
				FontFace = normalizeFontFace(style.Tokens.Typography.CaptionLarge.Font),
				TextColor3 = style.Theme.TextMuted.Color,
				TextTransparency = style.Theme.TextMuted.Transparency,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
				Selectable = false,
			}),
		})
	end, { style, footer })

	return React.createElement(InteractiveAlert, {
		title = title,
		onCloseClicked = onCloseClicked,
		buttonStackInfo = buttonStackInfo,
		isMiddleContentFocusable = true,
		middleContent = middleContent,
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = screenSize,
		defaultChildRef = if isRoactGamepadEnabled then ref else nil,
		isRoactGamepadEnabled = isRoactGamepadEnabled,
		footerContent = footerContent,
	})
end)

return memo