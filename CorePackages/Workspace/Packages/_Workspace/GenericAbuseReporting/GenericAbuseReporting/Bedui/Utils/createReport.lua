local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)

local defineFastFlag = game:DefineFastFlag("UpdateAbuseReportRevampItemAbuseVector", false)
local FFlagLuaAppEnableReportBadge = require(parent.SharedFlags).FFlagLuaAppEnableReportBadge
local FFlagEnableReportingFlowForDevSubs = require(parent.SharedFlags).FFlagEnableReportingFlowForDevSubs

local FFlagEnableReportingFlowForExperienceShop = require(parent.SharedFlags).FFlagEnableReportingFlowForExperienceShop

local function createReport(data)
	local v = {}

	if data.abuseVector == AbuseVector.Looks then
		local targetId = data.targetId
		v.REPORT_TARGET_LOOK_ID = targetId.lookId
		v.REPORT_TARGET_LOOK_INCLUDED_ASSET_IDS = targetId.lookAssetsIds
	elseif data.abuseVector == AbuseVector.UgcBundle then
		local targetId = data.targetId
		v.UGC_BUNDLE_ID = targetId
	elseif data.abuseVector == AbuseVector.ContentPostScreenshot then
		local targetId = data.targetId
		v.CONTENT_POST_ID = targetId
	elseif data.abuseVector == AbuseVector.UserProfile then
		local targetId = data.targetId
		v.REPORT_TARGET_USER_ID = targetId
	elseif data.abuseVector == AbuseVector.Accessory then
		local targetId = data.targetId
		v.REPORT_TARGET_ASSET_ID = targetId
	elseif data.abuseVector == AbuseVector.Place then
		local targetId = data.targetId
		v.REPORT_TARGET_ASSET_ID = targetId
	elseif FFlagEnableReportingFlowForDevSubs and data.abuseVector == AbuseVector.Subscription then
		local targetId = data.targetId
		v.REPORT_TARGET_SUBSCRIPTION_TARGET_KEY = targetId.subscriptionTargetKey
		v.REPORT_TARGET_ASSET_ID = targetId.imageAssetId
	elseif FFlagEnableReportingFlowForExperienceShop and data.abuseVector == AbuseVector.DeveloperProduct then
		local targetId = data.targetId
		v.REPORT_TARGET_DEVELOPER_PRODUCT_ID = targetId
	elseif FFlagEnableReportingFlowForExperienceShop and data.abuseVector == AbuseVector.GamePass then
		local targetId = data.targetId
		v.REPORT_TARGET_GAME_PASS_ID = targetId
	elseif FFlagEnableReportingFlowForExperienceShop and data.abuseVector == AbuseVector.InExperienceShop then
		local targetId = data.targetId
		v.PLACE_ID = targetId
	elseif data.abuseVector == AbuseVector.Group then
		local targetId = data.targetId
		v.REPORT_TARGET_GROUP_ID = targetId
	elseif data.abuseVector == AbuseVector.Notifications then
		local targetId = data.targetId
		v.NOTIFICATION_ID = targetId
	elseif FFlagLuaAppEnableReportBadge and data.abuseVector == AbuseVector.Badge then
		local targetId = data.targetId
		v.REPORT_TARGET_BADGE_ID = targetId
	end

	v.ENTRY_POINT = "in-app"
	v.SUBMITTER_USER_ID = data.submitterId
	v.REPORTED_ABUSE_CATEGORY = data.abuseCategory
	v.REPORTER_COMMENT = data.comment or ""

	if defineFastFlag and data.abuseVector == AbuseVector.Accessory then
		v.REPORTED_ABUSE_VECTOR = data.custom and data.custom.assetTypeName or AbuseVector.Accessory
		if v.REPORTED_ABUSE_VECTOR == "EmoteAnimation" then
			v.REPORTED_ABUSE_VECTOR = AbuseVector.Accessory
		end
	else
		v.REPORTED_ABUSE_VECTOR = data.abuseVector
	end

	return v
end

return createReport