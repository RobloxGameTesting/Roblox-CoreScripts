local SessionService = game:GetService("SessionService")
local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Cryo = require(parent.Cryo)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)
local sendUnifiedEventLog = require(script.Parent.sendUnifiedEventLog)
local UnifiedEventPageStore = require(script.Parent.Store.UnifiedEventPageStore)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)

local isRunningInStudio = require(parent.AppCommonLib).isRunningInStudio

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents
local FFlagAXSendUnifiedEventLogWithInstance = AvatarExperienceFlags.FFlagAXSendUnifiedEventLogWithInstance
local FFlagAXUnifiedEventPageContext = AvatarExperienceFlags.FFlagAXUnifiedEventPageContext
local FFlagAXUnifiedEventCounters = AvatarExperienceFlags.FFlagAXUnifiedEventCounters
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local FFlagAllowCustomUnifiedEventFilter = require(script.Parent.FFlagAllowCustomUnifiedEventFilter)

local AXUnifiedEventFilter = require(script.Parent.AXUnifiedEventFilter)

local function sendUnifiedEventLogForInstance(instance, p, options)
	local level2a = SessionService:GetSessionTag("level2a")
	local attribute = instance:GetAttribute(UnifiedEventLogConstants.SESSION_TAG_NAME)
	if not FFlagAXUnifiedEventPageContext and level2a ~= attribute and not isRunningInStudio() then
		return
	end

	local options2 = options or {}
	local fieldsToSend = {}
	local attributes = instance:GetAttributes()

	if FFlagAXMISEnableMultiShoppingUnifiedEvents then
		fieldsToSend = UnifiedEventLoggingUtils.getFieldsToSendFromInstanceAttributes(attributes)
	else
		for k, attribute2 in attributes do
			if UnifiedEventLoggingUtils.isUnifiedLoggingAttribute(k) then
				local unifiedLoggingFieldName = UnifiedEventLoggingUtils.getUnifiedLoggingFieldName(k)
				fieldsToSend[unifiedLoggingFieldName] = attribute2
			end
		end
	end

	if options2.includeScreenSize then
		fieldsToSend = Cryo.Dictionary.join(fieldsToSend, UnifiedEventLoggingUtils.getScreenSize(instance))
	end

	if options2.includeElementSizeAndPosition then
		fieldsToSend = Cryo.Dictionary.join(fieldsToSend, UnifiedEventLoggingUtils.getElementSizeAndPosition(instance))
	end

	local joined = Cryo.Dictionary.join(fieldsToSend, p)

	if FFlagAXUnifiedEventPageContext then
		joined = Cryo.Dictionary.join(joined, {
			elementSessionTag =
				if attribute ~= nil and attribute ~= "" then attribute else UnifiedEventPageStore.UNKNOWN,
		})
	end

	local filter
	if FFlagAllowCustomUnifiedEventFilter and options2.filter then
		filter = options2.filter
	else
		filter = AXUnifiedEventFilter.filter
	end
	local filterPassed = filter(joined)
	local instance2 = if FFlagAXSendUnifiedEventLogWithInstance then instance else nil
	local v

	if FFlagAXUnifiedEventCounters then
		v = {
			filterPassed = filterPassed,
			skipConformanceCheck = if FFlagAXUnifiedEventStrictPayloads then options2.skipConformanceCheck else nil,
		}
	else
		v = nil
	end

	sendUnifiedEventLog(joined, instance2, v)
end

return sendUnifiedEventLogForInstance