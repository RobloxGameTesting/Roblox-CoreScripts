local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local FFlagSduiImageShareLinkFallback = require(parent.SharedFlags).FFlagSduiImageShareLinkFallback
local FFlagSduiImageShareFunnelTelemetry = require(parent.SharedFlags).FFlagSduiImageShareFunnelTelemetry
local Promise = require(parent.Promise)
local ImageShareError = require(script.Parent.ImageShareError)
local screenshotInFlight = require(script.Parent.screenshotInFlight)

local dict = {}

local flag = false

local function isImageShareInProgress() -- 1 equivalent call inferred from this helper
	return flag or screenshotInFlight.isInFlight()
end

local function registerHost(key: string, callback)
	local v = dict[key]
	if v == nil then
		v = {}
		dict[key] = v
	end
	local list = v
	table.insert(list, callback)

	return function()
		local index = table.find(list, callback)
		if index ~= nil then
			table.remove(list, index)
		end
		if #list == 0 and dict[key] == list then
			dict[key] = nil
		end
	end
end

local function requestTemplateImage(key: string, p: string, p2)
	if isImageShareInProgress() then -- inferred equivalent call
		return Promise.reject(
			if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
				ImageShareError.Reason.AlreadyInProgress,
				"An image share is already in progress"
			) else "An image share is already in progress"
		)
	end

	local entry = dict[key]
	local callback = if entry ~= nil then entry[#entry] else nil
	if callback == nil then
		local text = `No PageEntryImageShare is mounted for {key}`
		return Promise.reject(
			if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(ImageShareError.Reason.NoHost, text) else text
		)
	end

	flag = true
	local success, result

	if p2 == nil then
		success, result = pcall(callback, p)
	else
		success, result = pcall(callback, p, p2)
	end
	local done = false
	local function release() -- 6 equivalent calls inferred from this helper
		if done then
			return
		end
		done = true
		flag = false
	end
	if not success or typeof(result) ~= "table" or typeof(result.andThen) ~= "function" then
		release() -- inferred equivalent call
		return Promise.reject(success and "PageEntryImageShare host did not return a promise" or result)
	end

	return Promise.new(function(resolve, reject)
		local v = result
		if typeof(v.getStatus) == "function" then
			local success, result2 = pcall(v.getStatus, v)
			if success and result2 == Promise.Status.Cancelled then
				release() -- inferred equivalent call
				reject(
					if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
						ImageShareError.Reason.Cancelled,
						"PageEntryImageShare was cancelled"
					) else "PageEntryImageShare was cancelled"
				)

				return
			end
		end
		local success, result2 = pcall(v.andThen, v, function(p)
			release() -- inferred equivalent call
			resolve(p)
		end, function(result)
			release() -- inferred equivalent call
			reject(result)
		end)
		if not success then
			release() -- inferred equivalent call
			reject(result2)
			return
		end
		if typeof(result2) == "table" then
			if typeof(result2.catch) == "function" then
				pcall(result2.catch, result2, function() end)
			end
			if typeof(result2.finally) == "function" then
				pcall(result2.finally, result2, function()
					if not done then
						release() -- inferred equivalent call
						reject(
							if FFlagSduiImageShareLinkFallback or FFlagSduiImageShareFunnelTelemetry then ImageShareError.new(
								ImageShareError.Reason.Cancelled,
								"PageEntryImageShare was cancelled"
							) else "PageEntryImageShare was cancelled"
						)
					end
				end)
			end
		end
	end)
end

return {
	isImageShareInProgress = isImageShareInProgress,
	registerHost = registerHost,
	requestTemplateImage = requestTemplateImage,
}