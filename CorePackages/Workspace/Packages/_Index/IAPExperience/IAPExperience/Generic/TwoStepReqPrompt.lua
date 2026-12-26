local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local UIBlox = require(parent3.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)

local TwoStepReqPrompt = Roact.Component:extend(script.Name)

TwoStepReqPrompt.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	position = UDim2.new(0.5, 0, 0.5, 0),
}

function TwoStepReqPrompt:render()
	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			title = { key = "Authentication.TwoStepVerification.Title.VerificationRequired" },
			message = { key = "Authentication.TwoStepVerification.Label.TwoStepRequired" },
			cancel = { key = "Authentication.TwoStepVerification.Action.Cancel" },
			backToGame = { key = "IAPExperience.PurchaseSuccess.Action.BackToGame" },
			gotoSecurity = { key = "Authentication.TwoStepVerification.Action.GoToSecurity" },
		},

		render = function(data)
			return self:renderAlert(data)
		end,
	})
end

function TwoStepReqPrompt:renderAlert(data)
	local props = self.props

	local buttonStackInfo
	if props.openSecuritySettings then
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = props.closePrompt,
						text = data.cancel,
						inputIcon = props.cancelControllerIcon,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.openSecuritySettings,
						text = data.gotoSecurity,
						inputIcon = props.doneControllerIcon,
					},
				},
			},
		}
	else
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.closePrompt,
						text = data.backToGame,
						inputIcon = props.doneControllerIcon,
					},
				},
			},
		}
	end

	return Roact.createElement(InteractiveAlert, {
		anchorPoint = props.anchorPoint,
		position = props.position,
		screenSize = props.screenSize,

		title = data.title,
		titleIcon = Images["icons/status/error_large"],
		bodyText = data.message,
		buttonStackInfo = buttonStackInfo,
	})
end

return TwoStepReqPrompt