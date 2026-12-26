local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage

local Types = require(AmpV2Wizard.Types)
local createUpsellNode = require(AmpV2Wizard.Nodes.createUpsellNode)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local VpcEntryAnalytics = require(AmpV2Wizard.VpcEntryAnalytics)
local FFlagLuaAppOdpRequestSentToast = require(parent.SharedFlags).FFlagLuaAppOdpRequestSentToast

local function createVpcNode(recourseAction: string)
	return createUpsellNode(function(p, data, data2, callback)
		local odpAnalytics = OdpAnalytics.createOdpAnalytics(data2.analyticsStrings)

		local function popThenReport(p2: string) -- 3 equivalent calls inferred from this helper
			p.navigation.pop()
			callback(p2)
		end
		p.navigation.push(AppPage.VPCUpsellContainer, {
			extraProps = {
				recourseAction = recourseAction,
				parentConsentTypes = if data.requestType then { data.requestType } else nil,
				recourseData = data.requestDetails,
				isInExperienceEntry = data.isInExperienceEntry,
				entryPointEventCtx = data2.analytics.flowId,
				analyticsSessionId = data2.analyticsSessionId,
				vpcEntryAnalytics = VpcEntryAnalytics.createVpcEntryAnalytics(
					data2.analyticsStrings,
					data2.analyticsSessionId,
					data2.analytics.surface,
					data.requestType
				),

				onRequestSent = if FFlagLuaAppOdpRequestSentToast
					then function(_: string?)
						odpAnalytics.remoteRequestSent(
							data2.odpEventContext,
							data2.analyticsSessionId,
							data2.launchProps
						)
					end
					else nil,

				onSuccess = function()
					popThenReport("Success") -- inferred equivalent call
				end,
				onCancel = function()
					popThenReport("Cancel") -- inferred equivalent call
				end,
				onRetryAmp = function()
					popThenReport("RetryAmp") -- inferred equivalent call
				end,
			},
		})
	end)
end

return createVpcNode