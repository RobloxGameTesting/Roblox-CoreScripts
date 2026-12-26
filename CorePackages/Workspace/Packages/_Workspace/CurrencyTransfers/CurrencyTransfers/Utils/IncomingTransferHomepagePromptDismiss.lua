local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local setPromptDismissedInPageScope = require(parent.PromptsServerDrivenUi).setPromptDismissedInPageScope

local FFlagSduiDismissPromptPageScope = require(parent.SharedFlags).FFlagSduiDismissPromptPageScope

local list = {
	"HomeIncomingRobuxTransferParentalGateBanner",
	"HomeIncomingRobuxTransferAgeGateBanner",
}

local function dismissPromptTypes(dismissEntry, items)
	local set = {}
	local result = {}
	for _, item in items do
		local result2 = dismissEntry(item)
		for _, v in result2 do
			if not set[v] then
				set[v] = true
				table.insert(result, v)
			end
		end
	end
	return result
end

local fn
if FFlagSduiDismissPromptPageScope then
	fn = function(configKey: string?, items)
		if typeof(configKey) ~= "string" or configKey == "" then
			return
		end

		for _, item in items do
			setPromptDismissedInPageScope(configKey, item)
		end
	end
end

local function reportDismissForAllPromptTypes(reportPromptDismiss, networking, items, promptId: string?)
	local v
	for _, item in items do
		local result = reportPromptDismiss(networking, item, promptId)
		if v == nil then
			v = result
		else
			v = v:andThen(function()
				return result
			end)
		end
	end
	return v
end

local function createCallbacks(data)
	local promptId = data.promptId
	local onReportPromptDismissFailed = data.onReportPromptDismissFailed
	local items = list

	local function optimisticHide()
		local SduiSharedUtilities = require(parent.SduiSharedUtilities)
		local sduiApiStore = SduiSharedUtilities.getSduiApiStore()
		local dismissEntry = sduiApiStore.dismissEntry
		if not FFlagSduiDismissPromptPageScope and dismissEntry == nil then
			return
		end

		local optimisticHidePromptType = data.optimisticHidePromptType
		if typeof(optimisticHidePromptType) == "string" and optimisticHidePromptType ~= "" then
			if FFlagSduiDismissPromptPageScope then
				if dismissEntry ~= nil then
					dismissEntry(optimisticHidePromptType)
				end
				fn(data.configKey, { optimisticHidePromptType })
			else
				dismissEntry(optimisticHidePromptType)
			end
		elseif FFlagSduiDismissPromptPageScope then
			if dismissEntry ~= nil then
				dismissPromptTypes(dismissEntry, items)
			end
			fn(data.configKey, items)
		else
			dismissPromptTypes(dismissEntry, items)
		end
	end

	local function commitDismiss()
		local SduiSharedUtilities = require(parent.SduiSharedUtilities)
		local sduiApiStore = SduiSharedUtilities.getSduiApiStore()
		local dismissEntry = sduiApiStore.dismissEntry
		local configKeys = {}
		if FFlagSduiDismissPromptPageScope then
			fn(data.configKey, items)
		end
		if dismissEntry ~= nil then
			configKeys = dismissPromptTypes(dismissEntry, items)
		end

		local networking = data.networking
		if networking == nil then
			return
		end

		local reportPromptDismiss = require(parent.SduiSharedContent).reportPromptDismiss

		reportDismissForAllPromptTypes(reportPromptDismiss, networking, items, promptId)
			:andThen(function()
				if dismissEntry ~= nil then
					for _, configKey in configKeys do
						sduiApiStore.refreshFromApi({
							configKey = configKey,
							loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(configKey),
						})
					end
				end
			end)
			:catch(function(err)
				if onReportPromptDismissFailed then
					onReportPromptDismissFailed(err)
				end
			end)
	end

	return {
		optimisticHide = optimisticHide,
		commitDismiss = commitDismiss,
	}
end

return {
	createCallbacks = createCallbacks,
	INCOMING_TRANSFER_HOMEPAGE_BANNER_PROMPT_TYPES = list,
}