local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRef = React.useRef
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local Images = UIBlox.App.ImageSet.Images
local Cryo = require(parent.Cryo)
local PostUserOptIn = require(parent.VoiceChat).PostUserOptIn
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local ToastRodux = require(parent.ToastRodux)
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local PostUpsellTrialOptIn = require(PhoneUpsell.Http.Requests.PostUpsellTrialOptIn)

local v = {}

local function getButtonStackProps(text: string, buttonHeight: number, onActivated, text2: string, onActivated2)
	local buttons = {
		{
			buttonType = ButtonType.PrimarySystem,
			props = {
				onActivated = onActivated,
				text = text,
			},
		},
	}
	if text2 and text2 ~= "" then
		table.insert(buttons, 1, {
			buttonType = ButtonType.Secondary,
			props = {
				onActivated = onActivated2,
				text = text2,
			},
		})
	end
	return {
		buttonHeight = buttonHeight,
		buttons = buttons,
	}
end

local function VoiceTrialUpsell(p)
	local union = Cryo.Dictionary.union(v, p)
	local options = {
		titleKey = "Feature.VerificationUpsell.Heading.TryVoiceChat",
		descriptionKey = "Feature.VerificationUpsell.Description.VoiceLegalConsent2",
		buttonKey = "Feature.VerificationUpsell.Action.TurnOn",
		extraButtonKey = "Feature.VerificationUpsell.Action.NotNow.2",
	}

	local dispatch = useDispatch()
	local ref = useRef(nil)
	local style = useStyle()
	local baseSize = style.Font.BaseSize
	local localization = useLocalization(options)

	local roactService = useRoactService(RoactNetworking)

	local function handleTurnOn()
		union.onClose()
		PostUserOptIn(roactService, true, false)
			:andThen(function(_)
				return PostUpsellTrialOptIn(roactService, union.upsellCardType)
			end)
			:andThen(function()
				dispatch(SetCurrentToastMessage({
					toastMessage = "Feature.VerificationUpsell.Heading.VoiceChatTurnedOn",
					isLocalized = false,
					toastType = ToastRodux.Enums.ToastType.SuccessConfirmation,
					toastIcon = Images["icons/status/success_large"],
					toastIconColorStyle = { Color = style.Tokens.Color.System.Success.Color3 },
					slideIn = true,
				}))
				union.onCompletion()
			end)
			:catch(function()
				dispatch(SetCurrentToastMessage({
					toastMessage = "Feature.VerificationUpsell.Heading.VoiceChatJoinFailed",
					isLocalized = false,
					toastType = ToastRodux.Enums.ToastType.NetworkingError,
					toastIconColorStyle = { Color = style.Tokens.Color.System.Alert.Color3 },
					slideIn = true,
				}))
			end)
	end

	return React.createElement(FocusNavigableSurfaceWrapper, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = true,
		frameProps = { ref = ref },
	}, {
		Modal = React.createElement(InteractiveAlert, {
			title = localization.titleKey,
			screenSize = if ref and ref.current then ref.current.AbsoluteSize else Vector2.new(500, 500),
			buttonStackInfo = getButtonStackProps(
				localization.buttonKey,
				style.Tokens.Size.Size_1200,
				handleTurnOn,
				localization.extraButtonKey,
				union.onClose
			),
			onCloseClicked = union.onClose,
			middleContent = function()
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					BodyText = React.createElement("TextLabel", {
						LayoutOrder = 0,
						BackgroundTransparency = 1,
						Text = localization.descriptionKey,
						TextSize = baseSize,
						TextColor3 = style.Theme.TextDefault.Color,
						TextTransparency = style.Theme.TextDefault.Transparency,
						FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						RichText = true,
					}),
				})
			end,
		}),
	})
end

return VoiceTrialUpsell