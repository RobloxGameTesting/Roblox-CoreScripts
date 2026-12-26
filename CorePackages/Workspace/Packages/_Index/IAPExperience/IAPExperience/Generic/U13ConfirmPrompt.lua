local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local UIBlox = require(parent3.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)

local U13ConfirmType = require(parent.U13ConfirmType)

local U13ConfirmPrompt = Roact.Component:extend(script.Name)

U13ConfirmPrompt.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	position = UDim2.new(0.5, 0, 0.5, 0),
}

function U13ConfirmPrompt:getMessage(data, modalType)
	if modalType == U13ConfirmType.U13PaymentModal then
		return data.u13PaymentModal
	elseif modalType == U13ConfirmType.U13MonthlyThreshold1Modal then
		return data.u13MonthlyThreshold1Modal
	elseif modalType == U13ConfirmType.U13MonthlyThreshold2Modal then
		return data.u13MonthlyThreshold2Modal
	elseif modalType == U13ConfirmType.ParentalConsentWarningPaymentModal13To17 then
		return data.parentalConsentWarningPaymentModal13To17
	end
end

function U13ConfirmPrompt:render()
	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			title = { key = "IAPExperience.U13Confirm.Title.Warning" },
			u13PaymentModal = { key = "IAPExperience.U13Confirm.Text.U13PaymentModal" },
			u13MonthlyThreshold1Modal = { key = "IAPExperience.U13Confirm.Text.U13MonthlyThreshold1Modal" },
			u13MonthlyThreshold2Modal = { key = "IAPExperience.U13Confirm.Text.U13MonthlyThreshold2Modal" },
			parentalConsentWarningPaymentModal13To17 = {
				key = "IAPExperience.U13Confirm.Text.ParentalConsentWarningPaymentModal13To17",
			},
			confirm = { key = "IAPExperience.U13Confirm.Action.Confirm" },
			cancel = { key = "IAPExperience.U13Confirm.Action.Cancel" },
		},

		render = function(data)
			return self:renderAlert(data)
		end,
	})
end

function U13ConfirmPrompt:renderAlert(data)
	local props = self.props

	return Roact.createElement(InteractiveAlert, {
		anchorPoint = props.anchorPoint,
		position = props.position,
		screenSize = props.screenSize,
		title = data.title,
		bodyText = self:getMessage(data, props.modalType),
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = props.cancelActivated,
						text = data.cancel,
						inputIcon = props.cancelControllerIcon,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.doneActivated,
						text = data.confirm,
						inputIcon = props.doneControllerIcon,
					},
				},
			},
		},
	})
end

return U13ConfirmPrompt