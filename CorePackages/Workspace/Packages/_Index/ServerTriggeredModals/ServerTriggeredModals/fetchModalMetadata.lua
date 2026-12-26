local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local DeepLink = require(parent.DeepLink)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local t = require(parent.t)
local validateSduiComponentConfig = require(parent.ServerDrivenUi).validateSduiComponentConfig

local EntryPoint = require(ServerTriggeredModals.EntryPoint)
local logResponseStatus = require(ServerTriggeredModals.logResponseStatus)
local logResponseLatency = require(ServerTriggeredModals.logResponseLatency)
local createModalSignalStore = require(ServerTriggeredModals.SignalStores.createModalSignalStore)
local getModalSignalStore = require(ServerTriggeredModals.SignalStores.getModalSignalStore)

local FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals = SharedFlags.FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals
local FFlagEnableDeepLinkHistoryWithModalAPI = SharedFlags.FFlagEnableDeepLinkHistoryWithModalAPI

local interface = t.interface({
	modalId = t.string,
	modalType = t.string,
	sdui = if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then t.optional(t.table) else t.table,
	isCustomHandler = if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then t.optional(t.boolean) else nil,
})

local promisesByEntryPoint = {}

local function getModalMetadataUrl(entryPoint)
	local v
	if FFlagEnableDeepLinkHistoryWithModalAPI then
		local lastDetectedPostAuthUrl = DeepLink.DeepLinkLuaReceiverStatusStore(false).getLastDetectedPostAuthUrl(false)
		v = lastDetectedPostAuthUrl ~= nil and lastDetectedPostAuthUrl ~= ""
	end
	local urlBuilder = UrlBuilder.new({
		base = UrlBase.APIS,
		path = "modals-api/v1/modal",
		query = {
			entryPoint = entryPoint,
			hasDetectedDeepLink = if FFlagEnableDeepLinkHistoryWithModalAPI then tostring(v) else nil,
		},
	})

	return urlBuilder()
end

local function parseResponseToMetadata(responseBody)
	local success, errorMessage = interface(responseBody)
	if not success then
		return { metadata = nil, errorMessage = errorMessage }
	end

	local isCustomHandler
	if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then
		isCustomHandler = responseBody and responseBody.isCustomHandler
	else
		isCustomHandler = false
	end

	if not FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals or not isCustomHandler then
		local success2, result = validateSduiComponentConfig(responseBody.sdui)
		if not success2 then
			local message
			if result and result.message then
				message = result.message
			else
				message = "Invalid sdui config"
			end

			return { metadata = nil, errorMessage = message }
		end
	end

	return {
		metadata = {
			modalId = responseBody.modalId,
			modalType = responseBody.modalType,
			sduiConfig = responseBody.sdui,
			isCustomHandler =
				if FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals then responseBody.isCustomHandler else nil,
		},
		errorMessage = nil,
	}
end

return function(callback, entryPoint)
	local modalSignalStore = getModalSignalStore(false)
	local metadataGetter = modalSignalStore.getMetadataGetter(entryPoint)
	local result = metadataGetter(false)
	if result ~= nil then
		return Promise.resolve(result)
	end

	local promise = promisesByEntryPoint[entryPoint]
	if promise then
		return promise
	end
	local modalMetadataUrl = getModalMetadataUrl(entryPoint)

	local promise2 = Promise.new(function(resolve, reject, onCancel)
		local result = callback(modalMetadataUrl, "GET")

		result:andThen(function(data)
			local responseCode = data and data.responseCode or nil
			logResponseLatency("modals-api/v1/modal", data.responseTimeMs, responseCode)
			if responseCode ~= 200 then
				reject(`Unexpected responseCode when fetching metadata: {responseCode}`)
				return
			end

			local responseToMetadata = parseResponseToMetadata(data.responseBody)
			if not responseToMetadata.metadata then
				reject(`Failed to parse modal metadata response: {responseToMetadata.errorMessage}`)
				return
			end

			modalSignalStore.setMetadata(entryPoint, responseToMetadata.metadata)
			resolve(responseToMetadata)
		end)
			:catch(function(err)
				logResponseStatus("modals-api/v1/modal", err.StatusCode)
				reject(`Failed to fetch modal metadata: {err}`)
			end)

		onCancel(function()
			result:cancel()
		end)
	end)
	promisesByEntryPoint[entryPoint] = promise2

	promise2:finally(function()
		assert(promisesByEntryPoint[entryPoint] == promise2, "In-flight request promise mismatch")
		promisesByEntryPoint[entryPoint] = nil
	end)

	return promise2
end