local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Types = require(AmpV2Wizard.Types)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local WizardSpinner = require(AmpV2Wizard.WizardSpinner)
local OdpVerificationTypes = require(AmpV2Wizard.OdpVerification.Types)
local useOdpVerification = require(AmpV2Wizard.OdpVerification.useOdpVerification)
local FFlagAmpV2WizardVerificationDiagnostics = require(AmpV2Wizard.FFlagAmpV2WizardVerificationDiagnostics)

local VendorOutcome = OdpVerificationTypes.VendorOutcome

local function createOdpVerificationNode(method)
	local function OdpVerificationNode(props)
		local props2 = props.props
		local report = props.report
		local odpAnalytics = OdpAnalytics.useOdpAnalytics(props.ctx)

		useOdpVerification({
			sessionId = props2.sessionId or "",
			method = method,
			flowId = if FFlagAmpV2WizardVerificationDiagnostics and props.ctx.analytics
				then props.ctx.analytics.flowId
				else nil,

			analyticsSessionId = if FFlagAmpV2WizardVerificationDiagnostics then props.ctx.analyticsSessionId else nil,
			onSettled = function(data)
				if data.outcome == VendorOutcome.Submitted then
					report("Submitted")
				elseif data.outcome == VendorOutcome.Cancelled then
					report("Cancel")
				else
					odpAnalytics.verificationFailed(method, data.failure)
					if FFlagAmpV2WizardVerificationDiagnostics then
						report("Failure", { reason = data.failure, diagnostic = data.diagnostic })
					else
						report("Failure", { reason = data.failure })
					end
				end
			end,
		})

		return React.createElement(WizardSpinner)
	end

	return OdpVerificationNode
end

return createOdpVerificationNode