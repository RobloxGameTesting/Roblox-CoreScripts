local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local AbuseReportBeduiContext = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiContext)
local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseReportBeduiContextStatus = AbuseReportBeduiTypes.AbuseReportBeduiContextStatus
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local fetchBeduiData = require(GenericAbuseReporting.Bedui.Provider.fetchBeduiData)
local validateBeduiData = require(GenericAbuseReporting.Bedui.Provider.validateBeduiData)

local function AbuseReportBeduiProvider(props)
	local state, setState = React.useState({ status = AbuseReportBeduiContextStatus.Loading })
	local roactService = useRoactService(RoactNetworking)

	React.useEffect(function()
		fetchBeduiData(roactService, props.abuseVector)
			:andThen(function(p)
				local success, result = validateBeduiData(p.responseBody)
				if success then
					setState({
						status = AbuseReportBeduiContextStatus.Success,
						beduiData = p.responseBody,
					})
				else
					warn("Invalid Bedui data:", result)

					fetchBeduiData(roactService, AbuseVector.Common)
						:andThen(function(p)
							local success, err = validateBeduiData(p.responseBody)
							if not success then
								warn("Invalid Bedui common data:", err)
								setState({
									status = AbuseReportBeduiContextStatus.Error,
									error = err,
								})
								return
							end
							setState({
								status = AbuseReportBeduiContextStatus.Success,
								beduiData = p.responseBody,
							})
						end)
						:catch(function(err)
							warn("Failed to get Bedui common data")
							setState({
								status = AbuseReportBeduiContextStatus.Error,
								error = err,
							})
						end)
				end
			end)
			:catch(function(err)
				warn("Failed to get Bedui data")
				setState({
					status = AbuseReportBeduiContextStatus.Error,
					error = err,
				})
			end)
	end, { props.abuseVector })

	return React.createElement(AbuseReportBeduiContext.Provider, { value = state }, props.children)
end

return AbuseReportBeduiProvider