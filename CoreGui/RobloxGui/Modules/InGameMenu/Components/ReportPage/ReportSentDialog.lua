local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent
local Assets = require(Package.Resources.Assets)
local CloseReportSentDialog = require(Package.Actions.CloseReportSentDialog)
local Constants = require(Package.Resources.Constants)

local withLocalization = require(Package.Localization.withLocalization)

local InfoDialog = require(Package.Components.InfoDialog)

local FocusHandler = require(script.Parent.Parent.Connection.FocusHandler)

local validateProps = t.strictInterface({
	isReportSentOpen = t.boolean,
	onDismiss = t.callback,
	inputType = t.optional(t.string),
})

local ReportSentDialog = Roact.PureComponent:extend("ReportSentDialog")

ReportSentDialog.validateProps = validateProps

function ReportSentDialog:init()
	self.buttonRef = Roact.createRef()
end

function ReportSentDialog:renderFocusHandler()
	return Roact.createElement(FocusHandler, {
		isFocused = self.props.inputType == Constants.InputType.Gamepad and self.props.isReportSentOpen,
		didFocus = function()
			GuiService:RemoveSelectionGroup("ReportSentDialogGroup")
			GuiService:AddSelectionParent("ReportSentDialogGroup", self.buttonRef:getValue())
			GuiService.SelectedCoreObject = self.buttonRef:getValue()

			ContextActionService:BindCoreAction("ReporSentDialogSinkAction", function(_, _)
				return Enum.ContextActionResult.Sink
			end, false, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonX)
		end,
		didBlur = function()
			ContextActionService:UnbindCoreAction("ReporSentDialogSinkAction")
			GuiService:RemoveSelectionGroup("ReportSentDialogGroup")
		end,
	})
end

function ReportSentDialog:render()
	return withLocalization({
		titleText = "CoreScripts.InGameMenu.Report.ThanksForReport",
		bodyText = "CoreScripts.InGameMenu.Report.WillReviewBody",
		dismissText = "CoreScripts.InGameMenu.Ok",
	})(function(props)
		return Roact.createFragment({
			Dialog = Roact.createElement(InfoDialog, {
				titleText = props.titleText,
				bodyText = props.bodyText,
				dismissText = props.dismissText,
				iconImage = Assets.Images.SuccessTick,
				buttonRef = self.buttonRef,
				onDismiss = self.props.onDismiss,
				visible = self.props.isReportSentOpen,
			}),
			FocusHandler = self:renderFocusHandler(),
		})
	end)
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return {
		isReportSentOpen = p.report.reportSentOpen,
		inputType = p.displayOptions.inputType,
	}
end, function(callback)
	return {
		onDismiss = function()
			callback(CloseReportSentDialog())
		end,
	}
end)(ReportSentDialog)