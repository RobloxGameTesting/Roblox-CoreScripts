local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useCurrentCamera = require(parent.RobloxAppHooks).useCurrentCamera

local BugReporterInExpBackdrop = require(script.Parent.BugReporterInExpBackdrop)

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local useStyle = UIBlox.Core.Style.useStyle
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local function BugReporterInExpResultModal(props)
	local tokens = useStyle().Tokens
	local currentCamera = useCurrentCamera()
	local localization = useLocalization({
		title = "Feature.InAppBugReporting.Message.Title",
		success = "Feature.InAppBugReporting.Message.ToastSuccess",
		failure = "Feature.InAppBugReporting.Message.ToastFailure",
		ok = "CommonUI.Controls.Action.OK",
	})
	local size_600 = tokens.Size.Size_600

	return React.createElement(BugReporterInExpBackdrop, nil, {
		Modal = React.createElement(PartialPageModal, {
			title = localization.title,
			screenSize = Vector2.new(math.floor(currentCamera.ViewportSize.X), math.floor(currentCamera.ViewportSize.Y)),
			buttonStackProps = {
				buttons = {
					{
						buttonType = ButtonType.PrimaryContextual,
						props = {
							onActivated = props.onClose,
							text = localization.ok,
						},
					},
				},
			},
			onCloseClicked = props.onClose,
			marginSize = 0,
		}, {
			Message = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
				TextSize = tokens.Typography.BodyLarge.FontSize,
				TextColor3 = tokens.Color.Content.Emphasis.Color3,
				TextTransparency = tokens.Color.Content.Emphasis.Transparency,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = if props.succeeded then localization.success else localization.failure,
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, size_600),
					PaddingBottom = UDim.new(0, size_600),
					PaddingLeft = UDim.new(0, size_600),
					PaddingRight = UDim.new(0, size_600),
				}),
			}),
		}),
	})
end

return BugReporterInExpResultModal