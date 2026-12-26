local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local AuthCommon = require(parent.AuthCommon)
local TextInputBoxWithBorder = AuthCommon.Components.TextInputBoxWithBorder
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local getPartialPageModalMiddleContentWidth = UIBlox.App.Dialog.Modal.getPartialPageModalMiddleContentWidth
local ScrollablePartialPageModal = AuthCommon.Components.ScrollablePartialPageModal

local FFlagScrollVerificationUpsellModalContent = require(parent.SharedFlags).FFlagScrollVerificationUpsellModalContent
local partialPageModal =
	if FFlagScrollVerificationUpsellModalContent then ScrollablePartialPageModal else PartialPageModal
local LinkButton = UIBlox.App.Button.LinkButton

local GetFFlagDisableVerifyPhoneViewOnSuccess = require(PhoneUpsell.Flags.GetFFlagDisableVerifyPhoneViewOnSuccess)

local function VerifyPhoneView(props)
	local style = useStyle()
	local state = {
		titleKey = "Feature.VerificationUpsell.Heading.VerifyYourPhone",
		verificationCodeKey = "Feature.VerificationUpsell.Heading.VerificationCode",
		placeholderKey = "Feature.VerificationUpsell.Label.SixDigitCode",
		descriptionKey = "Feature.VerificationUpsell.Label.EnterCode",
		buttonKey = "Feature.VerificationUpsell.Action.ResendCode",
		buttonDisabledKey = "Feature.VerificationUpsell.Action.CodeResent",
		changePhoneNumberKey = "Feature.VerificationUpsell.Action.ChangePhoneNumber",
	}
	if props.extraButtonKey and props.extraButtonKey ~= "" then
		state.extraButtonKey = props.extraButtonKey
	end
	local localization = useLocalization(state)
	local isDisabled, setIsDisabled = React.useState(false)
	local state2, setState = React.useState(0)

	local function getButtonStackProps(
		buttonKey: string,
		buttonDisabledKey: string,
		p: number,
		onResendPhoneCode,
		text: string?,
		onActivated
	)
		local function handleButtonClick()
			onResendPhoneCode()
			setIsDisabled(true)
			setState(p)
			local startTime = tick()

			local function countDown()
				local elapsed = tick() - startTime
				local difference = p - elapsed

				if difference > 0 then
					setState(math.round(difference))
					task.delay(1, countDown)
				else
					setState(0)
					setIsDisabled(false)
				end
			end
			countDown()
		end

		local function getButtonText() -- 1 equivalent call inferred from this helper
			if isDisabled then
				return buttonDisabledKey .. " (" .. state2 .. ")"
			end
			return buttonKey
		end

		local buttons = {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = handleButtonClick,
					text = getButtonText(), -- inferred equivalent call
					isDisabled = isDisabled or GetFFlagDisableVerifyPhoneViewOnSuccess() and props.isDisabled,
				},
			},
		}

		if onActivated and text and text ~= "" then
			table.insert(buttons, 1, {
				buttonType = ButtonType.Secondary,
				props = {
					onActivated = onActivated,
					text = text,
					isDisabled = GetFFlagDisableVerifyPhoneViewOnSuccess() and props.isDisabled,
				},
			})
		end

		return {
			buttonHeight = 48,
			forcedFillDirection = Enum.FillDirection.Vertical,
			buttons = buttons,
		}
	end

	local function getBodyText(descriptionKey: string): (string, number) -- 1 equivalent call inferred from this helper
		return descriptionKey:gsub("{phoneNumber}", "+" .. props.prefix .. props.phoneNumber)
	end

	local partialPageModalMiddleContentWidth = getPartialPageModalMiddleContentWidth(props.screenSize.X)

	return React.createElement(partialPageModal, {
		title = localization.titleKey,
		screenSize = props.screenSize,
		buttonStackProps = getButtonStackProps(
			localization.buttonKey,
			localization.buttonDisabledKey,
			10,
			props.onResendPhoneCode,
			localization.extraButtonKey,
			props.onExtraButtonClick
		),
		onCloseClicked = props.onClose,
		position = props.isKeyboardShowing and UDim2.new(0.5, 0, 1, -props.keyboardHeight) or nil,
		anchorPoint = props.isKeyboardShowing and Vector2.new(0.5, 1) or nil,
	}, {
		Middle = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			ContentPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 24),
				PaddingBottom = UDim.new(0, 24),
			}),
			ListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, 12),
			}),
			BodyText = React.createElement("TextLabel", {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Text = getBodyText(localization.descriptionKey), -- inferred equivalent call
				TextSize = style.Font.BaseSize,
				TextColor3 = style.Theme.TextDefault.Color,
				TextTransparency = style.Theme.TextDefault.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				Size = UDim2.new(0, partialPageModalMiddleContentWidth, 0, 0),
			}),
			TextBox = React.createElement(TextInputBoxWithBorder, {
				text = props.code,
				textInputType = props.useOTPInputType and Enum.TextInputType.OneTimePassword
					or Enum.TextInputType.Number,
				textInputHeight = 36,
				layoutOrder = 2,
				placeholderText = localization.placeholderKey,
				errorText = props.errorMessage,
				onChangeTextCallback = props.onCodeTextChange,
				Size = UDim2.new(1, 0, 0, 0),
				onFocused = props.onCodeInputFocus,
				maxLength = 6,
			}),
			ChangePhoneButton = React.createElement(LinkButton, {
				text = localization.changePhoneNumberKey,
				onActivated = props.returnToAddPhone,
				layoutOrder = 3,
				fontStyle = "CaptionBody",
				minPaddingX = 0,
				minPaddingY = 0,
			}),
		}),
	})
end

return VerifyPhoneView