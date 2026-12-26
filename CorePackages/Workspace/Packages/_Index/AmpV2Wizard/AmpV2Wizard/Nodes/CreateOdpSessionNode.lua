local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local Types = require(AmpV2Wizard.Types)
local WizardSpinner = require(AmpV2Wizard.WizardSpinner)
local OdpSessionApiContext = require(AmpV2Wizard.OdpSessionApiContext)

local function CreateOdpSessionNode(props)
	local report = props.report
	local props2 = props.props
	local odpSessionApi = React.useContext(OdpSessionApiContext)

	React.useEffect(function()
		local flag = false

		local v = {
			requestType = props2.requestType,
			requestDetails = props2.requestDetails,
			isOdpInitiatedRequest = props2.isOdpInitiated,
			odpProfileId = props2.odpProfileId,
		}

		odpSessionApi.startOdpSession(v)
			:andThen(function(p)
				if not flag then
					report("Success", { odpSessionId = p.odpSessionId })
				end
			end)
			:catch(function()
				if not flag then
					report("Error")
				end
			end)

		return function()
			flag = true
		end
	end, {})

	return React.createElement(WizardSpinner)
end

return CreateOdpSessionNode