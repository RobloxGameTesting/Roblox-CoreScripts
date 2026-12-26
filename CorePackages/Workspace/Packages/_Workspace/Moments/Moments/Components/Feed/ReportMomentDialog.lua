local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Dialog = Foundation.Dialog
local RadioGroup = Foundation.RadioGroup
local Text = Foundation.Text
local View = Foundation.View

local useLocalization = Localization.Hooks.useLocalization

local options = {
	report = "Feature.Moments.Action.Report",
	cancel = "Feature.Moments.Action.Cancel",
	continue = "Feature.Moments.Action.Continue",
	reportDialogTitle = "Feature.Moments.Title.ReportPost",
	reportReasonBreaksRules = "Feature.Moments.Label.ReportReason.BreaksRules",
	reportReasonIntellectualProperty = "Feature.Moments.Label.ReportReason.IntellectualProperty",
	ipReportCodeLabel = "Feature.ReportAbuse.Label.YourReportCode",
	ipReportSubmittedBody = "Feature.ReportAbuse.Description.IpInfringementReportModal",
	ipReportSubmittedClose = "Feature.ReportAbuse.Action.Close",
	ipReportSubmittedTitle = "Feature.ReportAbuse.Title.SelectInSceneIpReport",
}

local function ReportMomentDialog(props)
	local localization = useLocalization(options)
	local state, setState = React.useState(false)
	local isDisabled, setIsDisabled = React.useState(false)
	local state2, onValueChanged = React.useState("Safety")
	local text, setText = React.useState("------")

	React.useEffect(function()
		if props.isOpen then
			onValueChanged("Safety")
			setState(false)
			setIsDisabled(false)
			setText("------")
		end
	end, { props.isOpen })

	local onActivated = React.useCallback(function()
		if isDisabled then
			return
		end

		local state = state2
		local isIntellectualProperty = state == "IntellectualProperty"
		setIsDisabled(true)

		if not isIntellectualProperty then
			setIsDisabled(false)
			props.onClose()
		end

		task.spawn(function()
			local result = props.onSubmitReport(state, isIntellectualProperty)
			if isIntellectualProperty then
				setText(if result and result ~= "" then result else "------")

				setState(true)
				setIsDisabled(false)
			end
		end)
	end, { isDisabled, state2, props.onClose, props.onSubmitReport })

	local callback = React.useCallback(function()
		if isDisabled then
			return
		end

		props.onClose()
	end, { isDisabled, props.onClose })

	local callback2 = React.useCallback(function()
		setState(false)
		props.onClose()
	end, { props.onClose })

	if state then
		return React.createElement(Dialog.Root, {
			disablePortal = false,
			hasBackdrop = true,
			onClose = callback2,
			size = Foundation.Enums.DialogSize.Medium,
		}, {
			DialogTitle = React.createElement(Dialog.Title, {
				text = localization.ipReportSubmittedTitle,
				LayoutOrder = 1,
			}),
			DialogContent = React.createElement(
				Dialog.Content,
				{ LayoutOrder = 2 },
				{
					ReportCodeContent = React.createElement(
						View,
						{ tag = "col align-x-center gap-small size-full-0 auto-y" },
						{
							ReportCodeLabel = React.createElement(Text, {
								Text = localization.ipReportCodeLabel,
								tag = "auto-xy text-title-medium text-align-x-center content-default",
								LayoutOrder = 1,
							}),
							ReportCode = React.createElement(Text, {
								Text = text,
								tag = "auto-xy text-heading-medium text-align-x-center content-emphasis",
								LayoutOrder = 2,
							}),
							ReportSubmittedBody = React.createElement(Text, {
								Text = localization.ipReportSubmittedBody,
								tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
								RichText = true,
								LayoutOrder = 3,
							}),
						}
					),
				}
			),
			DialogActions = React.createElement(Dialog.Actions, {
				LayoutOrder = 3,
				actions = {
					{
						text = localization.ipReportSubmittedClose,
						variant = Foundation.Enums.ButtonVariant.Emphasis,
						onActivated = callback2,
					},
				},
			}),
		})
	end

	if not props.isOpen then
		return nil
	end

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		hasBackdrop = true,
		onClose = callback,
		size = Foundation.Enums.DialogSize.Medium,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = localization.reportDialogTitle,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				ReportReasons = React.createElement(RadioGroup.Root, {
					value = state2,
					onValueChanged = onValueChanged,
				}, {
					BreaksRules = React.createElement(RadioGroup.Item, {
						value = "Safety",
						label = localization.reportReasonBreaksRules,
					}),
					IntellectualProperty = React.createElement(RadioGroup.Item, {
						value = "IntellectualProperty",
						label = localization.reportReasonIntellectualProperty,
					}),
				}),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = if state2 == "IntellectualProperty" then localization.continue else localization.report,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = onActivated,
					isDisabled = isDisabled,
				},
				{
					text = localization.cancel,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = callback,
					isDisabled = isDisabled,
				},
			},
		}),
	})
end

return ReportMomentDialog