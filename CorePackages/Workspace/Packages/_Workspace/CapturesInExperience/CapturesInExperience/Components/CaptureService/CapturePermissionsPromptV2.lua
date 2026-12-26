local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local usePinInputStateWhileOpen = require(Package.Hooks.usePinInputStateWhileOpen)

local EventNames = require(Package.Analytics.EventNames)
local PermissionPromptFinished = require(Package.Thunks.PermissionPromptFinished)

local FFlagCapturePermissionsPromptFreeMouse = require(Package.Flags.FFlagCapturePermissionsPromptFreeMouse)

local function CapturePermissionsPromptV2(player)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local localization = useLocalization({
		allow = "Feature.Captures.Action.Allow",
		allowAccessToCapturesBody = "Feature.Captures.Body.AllowAccessToCaptures",
		allowAccessToCapturesTitle = "Feature.Captures.Title.AllowAccessToCaptures",
		dontAllow = "Feature.Captures.Action.DontAllow",
	})

	usePinInputStateWhileOpen(FFlagCapturePermissionsPromptFreeMouse)

	React.useEffect(function()
		analytics.fireEvent(EventNames.CapturePermissionsPromptViewed)
	end, {})

	local onActivated = React.useCallback(function()
		analytics.fireEvent(EventNames.CapturePermissionsPromptAccepted)

		dispatch(PermissionPromptFinished(player.promptId, true))
	end, { player.promptId })

	local onActivated2 = React.useCallback(function()
		analytics.fireEvent(EventNames.CapturePermissionsPromptRejected)

		dispatch(PermissionPromptFinished(player.promptId, false))
	end, { player.promptId })

	return React.createElement(Dialog.Root, { size = DialogSize.Small }, {
		ModalFix = if FFlagCapturePermissionsPromptFreeMouse
			then React.createElement("ImageButton", {
				BackgroundTransparency = 1,
				Modal = true,
				Size = UDim2.new(0, 0, 0, 0),
			})
			else nil,

		DialogTitle = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col align-x-center align-y-center auto-y gap-small size-full-0 margin-top-small" },
			{
				DialogTitleText = React.createElement(Text, {
					Text = localization.allowAccessToCapturesTitle,
					tag = "auto-xy text-heading-small text-wrap",
				}),
			}
		),

		DialogContent = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col align-x-center align-y-center auto-y gap-small size-full-0 margin-none" },
			{
				DialogContentText = React.createElement(Text, {
					LayoutOrder = 1,
					Text = localization.allowAccessToCapturesBody,
					tag = "auto-xy text-body-small text-wrap padding-bottom-xsmall",
				}),

				Buttons = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "row align-x-center align-y-center auto-xy gap-medium" },
					{
						AcceptButton = React.createElement(Button, {
							text = localization.allow,
							variant = ButtonVariant.Emphasis,
							onActivated = onActivated,
							size = InputSize.Small,
							width = UDim.new(0.45, 0),
						}),

						RejectButton = React.createElement(Button, {
							text = localization.dontAllow,
							variant = ButtonVariant.Standard,
							onActivated = onActivated2,
							size = InputSize.Small,
							width = UDim.new(0.45, 0),
						}),
					}
				),
			}
		),
	})
end

return CapturePermissionsPromptV2