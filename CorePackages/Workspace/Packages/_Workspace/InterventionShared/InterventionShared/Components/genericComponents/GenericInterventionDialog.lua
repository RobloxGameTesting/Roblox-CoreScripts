local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local VRService = game:GetService("VRService")

local React = require(parent.React)
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local Constants = require(InterventionShared.Utils.Constants)
local Cryo = require(parent.Cryo)
local EvidenceField = require(InterventionShared.Components.genericComponents.EvidenceField)
local InterventionDialogFooter = require(InterventionShared.Components.genericComponents.InterventionDialogFooter)
local InterventionDialogLoadingSkeleton = require(InterventionShared.Components.genericComponents.InterventionDialogLoadingSkeleton)
local InterventionAnalytics = require(InterventionShared.InterventionAnalytics)
local LinkingProtocol = require(parent.LinkingProtocol).LinkingProtocol
local PostDismissIntervention = require(InterventionShared.Http.PostDismissIntervention)
local Responsive = require(parent.Responsive)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local Types = require(InterventionShared.Utils.Types)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local Foundation = require(parent.Foundation)
local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local Divider = Foundation.Divider
local IconName = Foundation.Enums.IconName
local IconPosition = Foundation.Enums.IconPosition
local IconVariant = Foundation.Enums.IconVariant
local Text = Foundation.Text
local View = Foundation.View
local FoundationImages = require(parent.FoundationImages)
local Images = FoundationImages.Images

local useInterventionFocusRoot = require(InterventionShared.Hooks.useInterventionFocusRoot)
local useInterventionPlacement = require(InterventionShared.Hooks.useInterventionPlacement)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local usePreferredInput = Responsive.usePreferredInput
local useSinkCoreShortcuts = require(InterventionShared.Hooks.useSinkCoreShortcuts)
local useTokens = Foundation.Hooks.useTokens
local useWebView = require(InterventionShared.Hooks.useWebView)

local FFlagInterventionDialogBlockExperienceInput = require(InterventionShared.Flags.FFlagInterventionDialogBlockExperienceInput)
local FFlagUFRSupportDisclaimerVariant = require(InterventionShared.Flags.FFlagUFRSupportDisclaimerVariant)

local iconsactionsaccept = Images["icons/actions/accept"]

local function getNonEmptyString(kind: string?): string? -- 7 equivalent calls inferred from this helper
	return if kind ~= "" then kind else nil
end

local function GenericInterventionDialog(props)
	local tokens = useTokens()

	local nonEmptyString = getNonEmptyString(props.interventionId) -- inferred equivalent call
	local nonEmptyString2 = getNonEmptyString(props.dsaMessage) -- inferred equivalent call
	local nonEmptyString3 = getNonEmptyString(props.evidence) -- inferred equivalent call
	local nonEmptyString4 = getNonEmptyString(props.formattedEndDate) -- inferred equivalent call
	local nonEmptyString5 = getNonEmptyString(props.userNote) -- inferred equivalent call
	local nonEmptyString6 = getNonEmptyString(props.violationReason) -- inferred equivalent call
	local nonEmptyString7 = getNonEmptyString(props.violationUid) -- inferred equivalent call

	local ref = useRef(DateTime.now().UnixTimestampMillis)
	local placement = useInterventionPlacement()
	local localization = useLocalization(Constants.localizationKeys)
	local isDirectional = usePreferredInput() == Responsive.Input.Directional

	local v = if nonEmptyString7
		then UrlBuilder.static.safetyDashboard.violation({ id = nonEmptyString7 })
		else UrlBuilder.static.safetyDashboard.violations()
	local webView = useWebView(v, localization.AccountStatusTitleText)
	local default = LinkingProtocol.default

	local ref2 = useInterventionFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ModerationOverlay,
		isAutoFocusRoot = true,
	})

	if FFlagInterventionDialogBlockExperienceInput then
		useSinkCoreShortcuts(placement == Constants.InterventionPlacementType.InExperience)
	end

	useEffect(function()
		InterventionAnalytics.sendAnalyticsEvent(InterventionAnalytics.TelemetryConfigs.DialogRendered, {
			eventType = InterventionAnalytics.Constants.EventTypes.ModalAppeared,
			interventionType = props.interventionTypeForAnalytics,
			placement = placement,
			renderedTimestamp = ref.current,
			eventId = props.eventId,
			evidence = props.evidence,
			duration = props.durationForAnalytics,
			acknowledgeable = props.acknowledgeable,
			abuseVector = props.abuseVectorForAnalytics,
		})
	end, { ref })

	local callback = useCallback(
		function()
			if props.acknowledgeable and nonEmptyString then
				local flag = false
				PostDismissIntervention(nonEmptyString):andThen(function(_)
					flag = true
					InterventionAnalytics.sendAnalyticsEvent(
						InterventionAnalytics.TelemetryConfigs.DialogInterventionDismissSuccess,
						{
							eventType = InterventionAnalytics.Constants.EventTypes.DialogInterventionDismissSuccess,
							interventionType = props.interventionTypeForAnalytics,
							placement = placement,
							renderedTimestamp = ref.current,
							eventId = props.eventId,
							acknowledgeable = props.acknowledgeable,
							abuseVector = props.abuseVectorForAnalytics,
						}
					)
					if props.onAcknowledgementSuccess then
						props.onAcknowledgementSuccess()
					end
				end):catch(function(err)
					InterventionAnalytics.sendAnalyticsEvent(
						InterventionAnalytics.TelemetryConfigs.DialogInterventionDismissFailed,
						{
							eventType = InterventionAnalytics.Constants.EventTypes.DialogInterventionDismissFailed,
							interventionType = props.interventionTypeForAnalytics,
							placement = placement,
							renderedTimestamp = ref.current,
							eventId = props.eventId,
							error = err.error,
							acknowledgeable = props.acknowledgeable,
							abuseVector = props.abuseVectorForAnalytics,
						}
					)
					if not flag and props.onAcknowledgementFailure then
						props.onAcknowledgementFailure()
					end
				end)
			end
		end,
		{
			props.acknowledgeable,
			nonEmptyString,
			props.interventionTypeForAnalytics,
			placement,
			ref.current,
			props.eventId,
			props.abuseVectorForAnalytics,
			props.onAcknowledgementSuccess,
			props.onAcknowledgementFailure,
		}
	)

	local callback2 = useCallback(
		function()
			InterventionAnalytics.sendAnalyticsEvent(InterventionAnalytics.TelemetryConfigs.DialogCtaClicked, {
				eventType = InterventionAnalytics.Constants.EventTypes.CtaClicked,
				interventionType = props.interventionTypeForAnalytics,
				placement = placement,
				renderedTimestamp = ref.current,
				eventId = props.eventId,
				acknowledgeable = props.acknowledgeable,
				abuseVector = props.abuseVectorForAnalytics,
			})
			callback()
			props.onDismiss()
		end,
		{
			props.onDismiss,
			props.interventionTypeForAnalytics,
			placement,
			ref.current,
			props.eventId,
			props.abuseVectorForAnalytics,
			props.acknowledgeable,
			nonEmptyString,
			callback,
			props.onAcknowledgementSuccess,
		}
	)

	local callback3 = useCallback(
		function()
			InterventionAnalytics.sendAnalyticsEvent(InterventionAnalytics.TelemetryConfigs.DialogAppealClicked, {
				eventType = InterventionAnalytics.Constants.EventTypes.AppealClicked,
				interventionType = props.interventionTypeForAnalytics,
				placement = placement,
				renderedTimestamp = ref.current,
				eventId = props.eventId,
				acknowledgeable = props.acknowledgeable,
				abuseVector = props.abuseVectorForAnalytics,
			})

			if props.useDetailedLayout and props.onAppeal then
				props.onAppeal()

				if not props.shouldOpenAppealsPortal then
					callback()
					props.onDismiss()

					NotificationModalsManager.SetUIBloxToast({
						iconImage = iconsactionsaccept,
						toastTitle = localization.TakeALookText,
						toastSubtitle = localization.FeedbackHelpsText,
						sequenceNumber = DateTime.now().UnixTimestamp,
						iconColorStyle = {
							Color = tokens.Color.System.Success.Color3,
							Transparency = 0,
						},
					})
					return
				end
			end

			if VRService.VREnabled or isDirectional then
				default:openURL(v)
			else
				webView()
			end
		end,
		{
			webView,
			default,
			VRService.VREnabled,
			isDirectional,
			props.interventionTypeForAnalytics,
			placement,
			ref.current,
			v,
			props.abuseVectorForAnalytics,
			props.acknowledgeable,
			nonEmptyString,
			props.eventId,
			localization.FeedbackHelpsText,
			localization.TakeALookText,
			props.onAppeal,
			props.shouldOpenAppealsPortal,
			props.onDismiss,
			props.useDetailedLayout,
			tokens.Color.System.Success.Color3,
			callback,
		}
	)

	local children = {}
	local useDetailedLayout = props.useDetailedLayout

	if props.bodyText and props.bodyText ~= "" then
		children.BodyText = React.createElement(Text, {
			Text = props.bodyText,
			tag = "auto-xy text-body-medium content-default text-align-x-left text-wrap",
			testId = "dialog-body-text",
			LayoutOrder = 1,
		})
	end

	if useDetailedLayout then
		local children2 = {}
		local v2 = nonEmptyString6 or nonEmptyString5 or nonEmptyString4

		if nonEmptyString3 then
			children2.EvidenceItem = React.createElement(
				View,
				{ tag = "size-full-0 auto-y padding-x-medium", testId = "dialog-evidence-item", LayoutOrder = 1 },
				{
					EvidenceText = React.createElement(Text, {
						Text = nonEmptyString3,
						tag = "auto-xy text-body-medium text-align-x-left text-wrap",
						RichText = true,
					}),
				}
			)

			if v2 then
				children2.DividerBelowEvidence = React.createElement(Divider, { LayoutOrder = 2 })
			end
		end

		if nonEmptyString6 then
			children2.ReasonItem = React.createElement(
				View,
				{ tag = "size-full-0 auto-y padding-x-medium", testId = "dialog-reason-item", LayoutOrder = 3 },
				{
					ReasonField = React.createElement(EvidenceField, {
						fieldLabel = localization.ReasonText,
						fieldValue = nonEmptyString6,
					}),
				}
			)
		end

		if nonEmptyString5 then
			children2.NoteItem = React.createElement(
				View,
				{ tag = "size-full-0 auto-y padding-x-medium", testId = "dialog-note-item", LayoutOrder = 4 },
				{
					NoteText = React.createElement(EvidenceField, {
						fieldLabel = localization.ModeratorNoteLabel,
						fieldValue = nonEmptyString5,
					}),
				}
			)
		end

		if nonEmptyString4 then
			children2.EndingOnItem = React.createElement(
				View,
				{
					tag = "size-full-0 auto-y row padding-x-medium align-y-center",
					testId = "dialog-ending-on-item",
					LayoutOrder = 5,
				},
				{
					EndingOnInfo = React.createElement(
						View,
						{ tag = "col fill auto-xy", LayoutOrder = 1 },
						{
							EvidenceField = React.createElement(EvidenceField, {
								fieldLabel = localization.EndsOnText,
								fieldValue = nonEmptyString4,
								hasColon = false,
							}),
						}
					),

					CountdownBadge = React.createElement(Badge, {
						text = props.countdownText or localization.CompleteText,
						variant = BadgeVariant.Neutral,
						icon = if props.countdownText
							then {
								name = IconName.Clock,
								position = IconPosition.Left,
								variant = IconVariant.Filled,
							}
							else nil,
						LayoutOrder = 2,
					}),
				}
			)
		end

		if not Cryo.isEmpty(children2) then
			children.DetailedList = React.createElement(
				View,
				{
					tag = "size-full-0 auto-y padding-top-xxsmall padding-x-xxsmall padding-bottom-medium",
					testId = "dialog-detailed-list",
					LayoutOrder = 2,
				},
				React.createElement(
					View,
					{
						tag = "col gap-medium size-full-0 auto-y padding-y-large stroke-standard stroke-default radius-large bg-shift-100",
					},
					children2
				)
			)
		end
	elseif nonEmptyString3 or nonEmptyString6 or props.isAppealable then
		children.Evidence = React.createElement(
			View,
			{ tag = "size-full-0 auto-y padding-xxsmall", LayoutOrder = 2 },
			{
				React.createElement(
					View,
					{
						tag = "size-full-0 auto-y col gap-small padding-medium radius-medium bg-surface-200 stroke-standard stroke-default",
					},
					{
						EvidenceText = nonEmptyString3 and React.createElement(Text, {
							Text = nonEmptyString3,
							tag = "auto-xy text-body-medium text-align-x-left text-wrap",
							RichText = true,
							LayoutOrder = 1,
						}),
						Reason = nonEmptyString6 and React.createElement(Text, {
							Text = `<b>{localization.ReasonText}:</b>\n{nonEmptyString6}`,
							tag = "auto-xy text-body-medium text-align-x-left text-wrap",
							RichText = true,
							LayoutOrder = 2,
						}),
						AppealButton = props.isAppealable and React.createElement(Button, {
							text = localization.ReportMistakeText,
							variant = ButtonVariant.Standard,
							size = ButtonSize.XSmall,
							width = UDim.new(1, 0),
							onActivated = callback3,
							LayoutOrder = 3,
						}),
					}
				),
			}
		)
	end

	if nonEmptyString2 and not useDetailedLayout then
		children.DsaMessage = React.createElement(Text, {
			Text = nonEmptyString2,
			tag = "auto-xy text-caption-small content-default text-align-x-left text-wrap",
			LayoutOrder = 3,
		})
	end

	local actions = {
		{
			variant = ButtonVariant.Emphasis,
			size = ButtonSize.Small,
			text = localization.OkText,
			onActivated = callback2,
		},
	}

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		hasCloseButton = false,
		ref = ref2,
		hasBackdrop = not VRService.VREnabled,

		disablePortal = placement ~= Constants.InterventionPlacementType.InExperience,
	}, {
		DialogTitle = not props.isLoading and React.createElement(Dialog.Title, {
			text = props.titleText,
		}),

		DialogContent = React.createElement(
			Dialog.Content,
			if useDetailedLayout then { LayoutOrder = 2 } else nil,
			if props.isLoading then React.createElement(InterventionDialogLoadingSkeleton) else React.createElement(
				View,
				{ tag = "size-full-0 auto-y col gap-medium" },
				children
			)
		),

		DialogFooter = not props.isLoading and useDetailedLayout and React.createElement(InterventionDialogFooter, {
			ctaText = localization.OkText,
			disclaimerVariant = if FFlagUFRSupportDisclaimerVariant then props.disclaimerVariant else nil,
			dsaMessage = props.dsaMessage,
			isAppealable = props.isAppealable,
			onAppealActivated = callback3,
			onCtaActivated = callback2,
		}),

		DialogActions = not props.isLoading
			and not useDetailedLayout
			and React.createElement(Dialog.Actions, { actions = actions }),
	})
end

return React.memo(GenericInterventionDialog)