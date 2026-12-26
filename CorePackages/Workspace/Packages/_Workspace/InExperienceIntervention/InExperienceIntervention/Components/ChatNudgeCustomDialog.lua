local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local Players = game:GetService("Players")
local parent = InExperienceIntervention.Parent
local constants = require(parent.InterventionShared).Utils.Constants
local React = require(parent.React)
local InterventionContestFeedbackFooter = require(InExperienceIntervention.Components.InterventionContestFeedbackFooter)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local Text = Foundation.Text
local View = Foundation.View
local Button = Foundation.Button
local useTokens = Foundation.Hooks.useTokens

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useStyle = UIBlox.Core.Style.useStyle
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local LocalPlayer = Players.LocalPlayer
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local useProperty = require(parent.GuiObjectUtils).useProperty

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

function ChatNudgeCustomDialog(props)
	local ref = React.useRef(DateTime.now().UnixTimestampMillis)
	local ref2 = React.useRef(nil)
	local state, setState = React.useState(0)
	React.useEffect(function()
		InExperienceInterventionAnalytics.sendAnalyticsEvent(
			InExperienceInterventionAnalytics.Constants.EventTypes.ModalAppeared,
			InExperienceInterventionAnalytics.Constants.InterventionTypes.Nudge,
			ref.current,
			props.eventId,
			props.violatingChatLine,
			nil
		)
	end, { ref })
	local localization = useLocalization(constants.localizationKeys)
	local style = useStyle()
	local layerCollector = useLayerCollector()
	local tokens = useTokens()

	local property = useProperty(ref2, "AbsoluteSize")

	React.useEffect(function()
		local y = if property then property.Y else 0
		local min = math.min(
			layerCollector.absoluteSize.Y - constants.UNIBAR_HEIGHT - constants.DIALOG_HEADER_HEIGHT,
			y
		)

		setState(min)
	end, { layerCollector.absoluteSize.Y, property })

	local text = if LocalPlayer then `{LocalPlayer.DisplayName}: {props.violatingChatLine}` else props.violatingChatLine

	local onActivated = React.useCallback(function()
		InExperienceInterventionAnalytics.sendAnalyticsEvent(
			InExperienceInterventionAnalytics.Constants.EventTypes.CtaClicked,
			InExperienceInterventionAnalytics.Constants.InterventionTypes.Nudge,
			ref.current,
			props.eventId,
			props.violatingChatLine,
			nil
		)
		props.onDismiss()
	end, { ref })

	local middleContent
	if props.violatingChatLine then
		middleContent = React.createElement(View, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, constants.STANDARD_PADDING / 2),
			}),
			ChatIncludesTextFrame = React.createElement(View, {
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				ChatIncludesText = React.createElement(Text, {
					Text = localization.ChatIncludesText,
					fontStyle = tokens.Typography.BodySmall,
					TextXAlignment = Enum.TextXAlignment.Left,
					AnchorPoint = Vector2.new(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
				}),
			}),
			ViolatingTextFrame = React.createElement(View, {
				Size = UDim2.new(1, 0, 0, constants.VIOLATION_HEIGHT),
				LayoutOrder = 2,
				BackgroundTransparency = 0,
				BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
				tag = "col gap-small align-x-center align-y-center padding-x-large radius-medium stroke-default",
			}, {
				ViolationText = React.createElement(Text, {
					LayoutOrder = 2,
					Text = text,
					textStyle = style.Theme.TextMuted,
					fontStyle = style.Font.Body,
					Size = UDim2.new(1, 0, 0, 0),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
			}),
		})
	end

	return React.createElement(PartialPageModal, {
		title = localization.ChatBreaksRulesText,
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
							MiddleContent = middleContent,
							WarningText = React.createElement(Text, {
								LayoutOrder = 3,
								Text = localization.TextChatMayBeSuspendedText,
								textStyle = style.Theme.TextEmphasis,
								fontStyle = style.Font.Body,
								Size = UDim2.new(1, 0, 0, 0),
								TextXAlignment = Enum.TextXAlignment.Center,
								TextYAlignment = Enum.TextYAlignment.Center,
								AutomaticSize = Enum.AutomaticSize.Y,
								TextWrapped = true,
							}),
							UnderstandButtonFrame = React.createElement(View, {
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
								LayoutOrder = 4,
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
								LayoutOrder = 5,
							}, {
								FeedbackFooter = React.createElement(InterventionContestFeedbackFooter, {
									onDismiss = props.onDismiss,
									renderTimestamp = ref.current,
									interventionType = InExperienceInterventionAnalytics.Constants.InterventionTypes.Nudge,
									eventId = props.eventId,
									violatingChatLine = props.violatingChatLine,
									duration = nil,
								}),
							}),
						}),
					}),
				}
			),
		}),
	})
end

return ChatNudgeCustomDialog