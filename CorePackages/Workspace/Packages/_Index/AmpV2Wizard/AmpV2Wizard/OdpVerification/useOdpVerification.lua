local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local Context = require(AmpV2Wizard.OdpVerification.Context)
local Types = require(AmpV2Wizard.OdpVerification.Types)
local resolveVerificationPresentation = require(AmpV2Wizard.OdpVerification.resolveVerificationPresentation)
local VerificationDiagnostics = require(AmpV2Wizard.OdpVerification.VerificationDiagnostics)
local FFlagAmpV2WizardVerificationDiagnostics = require(AmpV2Wizard.FFlagAmpV2WizardVerificationDiagnostics)

local VerificationPresentation = resolveVerificationPresentation.VerificationPresentation

local VendorFailure = Types.VendorFailure
local VendorOutcome = Types.VendorOutcome

local function useOdpVerification(data)
	local context = React.useContext(Context)

	local appPolicy = useAppPolicy(function(p)
		return p.getHasWebViewSupportForFAE()
	end)

	local ref = React.useRef(data.onSettled)
	ref.current = data.onSettled

	React.useEffect(function()
		local api = context.api
		local personaInquiryService = context.personaInquiryService
		local openWebView = context.openWebView
		local externalBrowser = context.externalBrowser

		local verificationPresentation = resolveVerificationPresentation.resolveVerificationPresentation(
			personaInquiryService.isAvailable(),
			appPolicy == true
		)

		local flag = false
		local done = false
		local webView
		local v
		local text = "start_request"
		local sessionIdentifier
		local now
		local currentFacialAgeEstimationResultType
		local v2

		if FFlagAmpV2WizardVerificationDiagnostics then
			local success, result = pcall(
				VerificationDiagnostics.beginAttempt,
				data.sessionId,
				data.method,
				verificationPresentation,
				data.flowId,
				data.analyticsSessionId
			)

			if success then
				v = result
			end
		end

		local function settle(outcome, failure)
			if done or flag then
				return
			end
			done = true
			local state = { outcome = outcome, failure = failure }
			if FFlagAmpV2WizardVerificationDiagnostics and outcome == VendorOutcome.Failed and v then
				local success, result = pcall(
					VerificationDiagnostics.completeFailure,
					v,
					text,
					sessionIdentifier,
					now,
					currentFacialAgeEstimationResultType,
					v2
				)

				if success then
					state.diagnostic = result
				end
			end
			ref.current(state)
		end

		local function startNative(sessionIdentifier2: string)
			if FFlagAmpV2WizardVerificationDiagnostics then
				sessionIdentifier = sessionIdentifier2
				now = os.clock()
				text = "inquiry_invocation"
			end

			personaInquiryService.startInquiry(sessionIdentifier2)
				:andThen(function(p)
					local facialAgeEstimationResultType = p
					if FFlagAmpV2WizardVerificationDiagnostics then
						if typeof(p) == "table" then
							facialAgeEstimationResultType = p.resultType
							v2 = p.debugMessage
						end
						currentFacialAgeEstimationResultType = facialAgeEstimationResultType
						text = "native_result"
					end
					if facialAgeEstimationResultType == Enum.FacialAgeEstimationResultType.Complete then
						settle(VendorOutcome.Submitted)
					elseif facialAgeEstimationResultType == Enum.FacialAgeEstimationResultType.Cancel then
						settle(VendorOutcome.Cancelled)
					else
						settle(VendorOutcome.Failed, VendorFailure.VendorError)
					end
				end)
				:catch(function(err)
					if FFlagAmpV2WizardVerificationDiagnostics then
						text = "inquiry_rejection"
						v2 = err
					end
					settle(VendorOutcome.Failed, VendorFailure.VendorError)
				end)
		end

		api.startOdpVerification({ sessionId = data.sessionId, verificationType = data.method }):andThen(function(p)
			if flag then
				return
			end
			if FFlagAmpV2WizardVerificationDiagnostics then
				text = "start_response"
				sessionIdentifier = p.sessionIdentifier
			end

			if verificationPresentation == VerificationPresentation.Native then
				if p.sessionIdentifier == nil then
					if FFlagAmpV2WizardVerificationDiagnostics then
						text = "missing_inquiry_id"
					end
					settle(VendorOutcome.Failed, VendorFailure.StartFailed)
					return
				end
				startNative(p.sessionIdentifier)
				return
			end

			if p.verificationLink == nil then
				if FFlagAmpV2WizardVerificationDiagnostics then
					text = "missing_verification_link"
				end
				settle(VendorOutcome.Failed, VendorFailure.StartFailed)
				return
			end

			if verificationPresentation == VerificationPresentation.InAppWebView then
				if FFlagAmpV2WizardVerificationDiagnostics then
					text = "webview_presentation"
				end
				webView = openWebView(p.verificationLink, "", function()
					settle(VendorOutcome.Submitted)
				end)
				return
			end

			if FFlagAmpV2WizardVerificationDiagnostics then
				text = "external_presentation"
			end
			externalBrowser.open(p.verificationLink)
			settle(VendorOutcome.Submitted)
		end)
			:catch(function(err)
				if FFlagAmpV2WizardVerificationDiagnostics then
					v2 = err
				end
				settle(VendorOutcome.Failed, VendorFailure.StartFailed)
			end)

		return function()
			flag = true
			if webView then
				webView()
			end
		end
	end, { data.sessionId, data.method, appPolicy })
end

return useOdpVerification