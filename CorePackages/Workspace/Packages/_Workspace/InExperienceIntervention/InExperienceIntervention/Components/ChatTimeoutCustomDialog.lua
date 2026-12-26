local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local React = require(parent.React)
local InterventionContestFeedbackFooter = require(InExperienceIntervention.Components.InterventionContestFeedbackFooter)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useStyle = UIBlox.Core.Style.useStyle
local constants = require(parent.InterventionShared).Utils.Constants
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local View = Foundation.View
local Button = Foundation.Button
local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local useTokens = Foundation.Hooks.useTokens
local useProperty = require(parent.GuiObjectUtils).useProperty

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

function ChatTimeoutCustomDialog(props)
	local layerCollector = useLayerCollector()
	local ref = React.useRef(DateTime.now().UnixTimestampMillis)
	local ref2 = React.useRef(nil)
	local state, setState = React.useState(0)
	local tokens = useTokens()

	local style = useStyle()
	local localization = useLocalization(constants.localizationKeys)

	local property = useProperty(ref2, "AbsoluteSize")

	local onActivated = React.useCallback(function()
		InExperienceInterventionAnalytics.sendAnalyticsEvent(
			InExperienceInterventionAnalytics.Constants.EventTypes.CtaClicked,
			InExperienceInterventionAnalytics.Constants.InterventionTypes.Timeout,
			ref.current,
			props.eventId,
			props.violatingChatLine,
			props.duration
		)
		props.onDismiss()
	end, { ref })

	React.useEffect(function()
		InExperienceInterventionAnalytics.sendAnalyticsEvent(
			InExperienceInterventionAnalytics.Constants.EventTypes.ModalAppeared,
			InExperienceInterventionAnalytics.Constants.InterventionTypes.Timeout,
			ref.current,
			props.eventId,
			props.violatingChatLine,
			props.duration
		)
	end, { ref })

	React.useEffect(function()
		local y = if property then property.Y else 0
		local min = math.min(
			layerCollector.absoluteSize.Y - constants.UNIBAR_HEIGHT - constants.DIALOG_HEADER_HEIGHT,
			y
		)

		setState(min)
	end, { layerCollector.absoluteSize.Y, property })

	local text
	if props.duration <= 60 then
		text = localization.CannotSend1MinText
	else
		text = useLocalization({
			value = {
				constants.localizationKeys.CannotSendText,
				number = math.ceil(props.duration / 60),
			},
		}).value
	end

	return React.createElement(PartialPageModal, {
		title = localization.TextChatSuspensionText,
		screenSize = layerCollector.absoluteSize,
	}, {
		ScrollView = React.createElement(ScrollView, {
			Size = UDim2.new(1, 0, 0, state),
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(1, 0, 1, 0),
				scrollBarVisibility = ScrollBarVisibility.Always,
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
		}, {
			FocusNavigationCoreScriptsProvider = React.createElement(
				ReactFocusNavigation.FocusNavigationContext.Provider,
				{ value = focusNavigationService },
				{
					FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
						surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
						isIsolated = true,
						isAutoFocusRoot = true,
						frameProps = {
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
						},
					}, {
						InnerContent = React.createElement(View, {
							ref = ref2,
							Size = UDim2.new(1, -constants.SCROLL_BAR_WIDTH, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							tag = "col gap-large align-x-center align-y-center padding-x-small padding-top-large",
						}, {
							ChatDisabledText = React.createElement(Text, {
								LayoutOrder = 1,
								Text = text,
								textStyle = style.Theme.TextEmphasis,
								fontStyle = tokens.Typography.LabelLarge,
								Size = UDim2.new(1, 0, 0, 0),
								TextXAlignment = Enum.TextXAlignment.Center,
								TextYAlignment = Enum.TextYAlignment.Center,
								AutomaticSize = Enum.AutomaticSize.Y,
								TextWrapped = true,
							}),
							WarningTextLabel = React.createElement(Text, {
								LayoutOrder = 2,
								Text = localization.MayLoseAccessText,
								tag = "padding-small size-full-800 text-wrap",
								TextWrapped = true,
								AutomaticSize = Enum.AutomaticSize.Y,
							}),
							UnderstandButtonFrame = React.createElement(View, {
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
								LayoutOrder = 3,
							}, {
								UnderstandButton = React.createElement(Button, {
									text = localization.IUnderstandText,
									variant = ButtonVariant.Standard,
									onActivated = onActivated,
									fillBehavior = FillBehavior.Fill,
									FillDirection = Enum.FillDirection.Horizontal,
								}),
							}),
							FeedbackFrame = React.createElement(View, {
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
								LayoutOrder = 4,
							}, {
								FeedbackFooter = React.createElement(InterventionContestFeedbackFooter, {
									onDismiss = props.onDismiss,
									renderTimestamp = ref.current,
									interventionType = InExperienceInterventionAnalytics.Constants.InterventionTypes.Timeout,
									eventId = props.eventId,
									violatingChatLine = props.violatingChatLine,
									duration = props.duration,
								}),
							}),
						}),
					}),
				}
			),
		}),
	})
end

return ChatTimeoutCustomDialog