local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextField = UIBlox.App.Input.TextField
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local GetFFlagAddMorePhoneUpsellEvents = require(parent.SharedFlags).GetFFlagAddMorePhoneUpsellEvents

local function getButtonStackProps(text: string, onActivated, isDisabled: boolean, text2: string?, onActivated2)
	local buttons = {
		{
			buttonType = ButtonType.Secondary,
			props = {
				onActivated = onActivated,
				text = text,
				isDisabled = isDisabled,
			},
		},
	}

	if onActivated2 and text2 and text2 ~= "" then
		table.insert(buttons, 1, {
			buttonType = ButtonType.Secondary,
			props = {
				onActivated = onActivated2,
				text = text2,
				isDisabled = false,
			},
		})
	end

	return {
		buttonHeight = 48,
		forcedFillDirection = Enum.FillDirection.Horizontal,
		buttons = buttons,
	}
end

local function InGameVerifyPhoneView(props)
	local style = useStyle()
	local tokens = style.Tokens
	local state = {
		titleKey = "Feature.VerificationUpsell.Heading.VerifyYourPhone",
		verificationCodeKey = "Feature.VerificationUpsell.Heading.VerificationCode",
		placeholderKey = "Feature.VerificationUpsell.Label.SixDigitCode",
		descriptionKey = "Feature.VerificationUpsell.Label.EnterCode",
		buttonKey = "Feature.VerificationUpsell.Action.ResendCode",
		buttonDisabledKey = "Feature.VerificationUpsell.Action.CodeResent",
		changePhoneNumberKey = "Feature.VerificationUpsell.Action.ChangePhoneNumber",
		editPhoneDescriptionKey = "Feature.VerificationUpsell.Action.EditPhoneNumber",
	}
	if props.extraButtonKey and props.extraButtonKey ~= "" then
		state.extraButtonKey = props.extraButtonKey
	end
	local localization = useLocalization(state)
	local state2, setState = React.useState(0)
	local isDisabled = state2 ~= 0

	local function getBodyText(descriptionKey: string): (string, number) -- 1 equivalent call inferred from this helper
		return descriptionKey:gsub("{phoneNumber}", "+" .. props.prefix .. props.phoneNumber)
	end

	local function handleResendButtonClick()
		props.onResendPhoneCode()
		setState(10)
		local startTime = tick()

		local function countDown() -- 1 equivalent call inferred from this helper
			local elapsed = tick() - startTime
			local v = 10 - elapsed

			if v > 0 then
				setState(math.ceil(v))
				task.delay(1, countDown)
			else
				setState(0)
			end
		end
		countDown() -- inferred equivalent call
	end

	local text
	if isDisabled then
		text = localization.buttonDisabledKey .. " (" .. state2 .. ")"
	else
		text = localization.buttonKey
	end

	local err = props.errorMessage and props.errorMessage ~= ""

	return React.createElement(InteractiveAlert, {
		title = localization.titleKey,
		screenSize = props.screenSize,
		buttonStackInfo = getButtonStackProps(
			text,
			handleResendButtonClick,
			isDisabled,
			localization.editPhoneDescriptionKey,
			props.onExtraButtonClick
		),
		onCloseClicked = props.onClose,
		position = props.isKeyboardShowing and UDim2.new(0.5, 0, 1, -props.keyboardHeight) or nil,
		anchorPoint = props.isKeyboardShowing and Vector2.new(0.5, 1) or nil,
		middleContent = function()
			return React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				ListLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, tokens.Size.Size_200),
				}),
				React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 0,
				}, {
					ListLayout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						Padding = UDim.new(0, tokens.Size.Size_200),
					}),
					TextBox = React.createElement(TextField, {
						text = props.code,
						placeholder = "",
						required = true,
						onChange = function(text)
							props.onCodeTextChange({ Text = text })
						end,
						LayoutOrder = 1,
						width = UDim.new(1, 0),
						error = err,
						textInputType = if props.useOTPInputType
							then Enum.TextInputType.OneTimePassword
							else Enum.TextInputType.Number,
						onFocusGained = if GetFFlagAddMorePhoneUpsellEvents() then props.onCodeInputFocus else nil,
					}),
					ErrorText = err and React.createElement("TextLabel", {
						Text = props.errorMessage,
						TextTransparency = 0,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						TextWrapped = true,
						BackgroundTransparency = 1,
						TextColor3 = tokens.Color.System.Alert.Color3,
						FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
						TextSize = style.Font.BaseSize * style.Font.CaptionSmall.RelativeSize,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						LayoutOrder = 2,
					}),
				}),
				BodyText = React.createElement("TextLabel", {
					LayoutOrder = 3,
					BackgroundTransparency = 1,
					Text = getBodyText(localization.descriptionKey), -- inferred equivalent call
					TextSize = style.Font.BaseSize * style.Font.CaptionHeader.RelativeSize,
					TextColor3 = style.Theme.TextDefault.Color,
					TextTransparency = style.Theme.TextDefault.Transparency,
					FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					Size = UDim2.new(1, 0, 0, 0),
				}),
			})
		end,
	})
end

return InGameVerifyPhoneView