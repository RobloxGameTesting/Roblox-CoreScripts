local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local CentralOverlay = require(parent.CentralOverlay)
local NotificationsUpsell = require(parent.NotificationsUpsell)
local Promise = require(parent.Promise)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SharedFlags = require(parent.SharedFlags)

local fetchPrompts = require(script.Parent.fetchPrompts)
local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)
local PromptStyle = require(script.Parent.PromptStyle)
local getEntryPointSurfaceConfig = require(script.Parent.PromptsHandler.getEntryPointSurfaceConfig)

local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer

local FFlagPromptsImpressionUsesTitle = SharedFlags.FFlagPromptsImpressionUsesTitle
local FFlagSduiAllowNoConfigsBuilt = SharedFlags.FFlagSduiAllowNoConfigsBuilt
local defineFastInt = game:DefineFastInt("FetchPromptsActionTimeoutMs", 2000)

local byEntryPoint = { [PromptsEntryPoint.AppEventRsvpGoing] = PromptsEntryPoint.AppEventRsvpGoing }

local SduiFetchPromptsAction = {}

function SduiFetchPromptsAction._buildPushPermissionClientAttributes()
	return NotificationsUpsell.PushPermissionClientAttributes.build()
end

local function reportInvalidParam(p, message: string, propName: string?) -- 4 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = "FetchPrompts",
		message = message,
		propName = propName,
	}, p.appPage)
end

local function readClientAttributes(clientAttributes)
	if clientAttributes == nil then
		return {}
	end
	if typeof(clientAttributes) ~= "table" then
		return nil
	end
	local texts = {}
	for k, clientAttribute in clientAttributes do
		local typeName = typeof(clientAttribute)
		if typeof(k) ~= "string" or typeName ~= "string" and typeName ~= "number" and typeName ~= "boolean" then
			return nil
		end
		texts[k] = tostring(clientAttribute)
	end
	return texts
end

local function getAttributes(clientAttributes, includePushPermissionClientAttributes: boolean) -- 1 equivalent call inferred from this helper
	if not includePushPermissionClientAttributes then
		return Promise.resolve(clientAttributes)
	end
	return SduiFetchPromptsAction._buildPushPermissionClientAttributes()
		:andThen(function(items)
			if next(items) == nil then
				return nil
			end
			local clone = table.clone(clientAttributes)
			for k, item in items do
				clone[k] = item
			end
			return clone
		end)
end

local function findStoredEntry(configKey: string, modalId: string)
	local data = getSduiApiStore().getData(configKey).data(false)
	if data == nil then
		return nil
	end
	for _, value in data do
		if typeof(value) == "table" and value.identifier == modalId then
			return value
		end
	end
	return nil
end

local function isPromptModalOpen(player, configKey: string) -- 1 equivalent call inferred from this helper
	local flag = false
	player.dependencies.dispatch(function(object)
		local centralOverlay = object:getState().CentralOverlay
		flag = centralOverlay ~= nil
			and centralOverlay.OverlayType == CentralOverlayType.SduiPromptModal
			and centralOverlay.Arguments ~= nil
			and centralOverlay.Arguments.configKey == configKey
	end)
	return flag
end

local function openModalIfNoOverlay(p, p2) -- 1 equivalent call inferred from this helper
	local modalIfNoOverlay = false
	p.dependencies.dispatch(function(object)
		local centralOverlay = object:getState().CentralOverlay
		if centralOverlay ~= nil and centralOverlay.OverlayType ~= nil then
			return
		end
		object:dispatch(SetCentralOverlay(CentralOverlayType.SduiPromptModal, p2))
		modalIfNoOverlay = true
	end)
	return modalIfNoOverlay
end

local function fetchAndOpen(entryPoint, data, clientAttributes, includePushPermissionClientAttributes: boolean, p)
	local configKey = data.configKey

	local promise = getAttributes(clientAttributes, includePushPermissionClientAttributes):andThen(function(clientAttributes) -- inferred equivalent call
		if clientAttributes == nil then
			return false
		end
		local identifier
		return fetchPrompts(
			{
				entryPoint = entryPoint,
				surfaceKey = data.surfaceKey,
				configKey = configKey,
				clearOnEmptyResponse = true,
				allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then true else nil,
				loadTimer = SduiLoadTimer.createLoadTimer(configKey),
				clientAttributes = clientAttributes,
				replaceOnFetch = nil,
				promptStyles = { PromptStyle.Modal },
			},
			true,
			function(items)
				for _, item in items do
					if item.category == PromptStyle.Modal and item.identifier ~= nil then
						identifier = item.identifier
						return
					end
				end
			end
		):andThen(function()
			local modalId = identifier
			if modalId == nil then
				return false
			end

			return Promise.new(function(resolve)
				task.defer(resolve)
			end):andThen(function()
				local storedEntry = findStoredEntry(configKey, modalId)

				if
					storedEntry == nil
					or storedEntry.robloxComponentType == nil
					or storedEntry.config == nil
					or storedEntry.title == nil
				then
					return false
				end
				return openModalIfNoOverlay(p, { -- inferred equivalent call
					configKey = configKey,
					appPage = p.appPage or data.appPage,
					modalId = modalId,
					modalType =
						if FFlagPromptsImpressionUsesTitle then storedEntry.title else storedEntry.robloxComponentType,
				})
			end)
		end)
	end)

	return Promise.race({
		promise:catch(function(err): boolean
			p.dependencies.logger.reportError(SduiErrorType.ActionNetworkRequestFailed, {
				name = "FetchPrompts",
				message = `Prompts request failed: {tostring(err)}`,
			}, p.appPage)
			return false
		end),
		Promise.new(function(resolve, _, onCancel)
			local thread = task.delay(defineFastInt / 1000, resolve, false)
			onCancel(function()
				task.cancel(thread)
			end)
		end),
	})
end

function SduiFetchPromptsAction.handler(request, _, p)
	local actionParams = request and request.actionParams or nil
	if actionParams == nil then
		reportInvalidParam(p, "Missing actionParams") -- inferred equivalent call
		return
	end
	assert(actionParams, "actionParams must exist")

	local onSettled = actionParams.onSettled
	local function settle(flag: boolean) -- 3 equivalent calls inferred from this helper
		if typeof(onSettled) == "function" then
			onSettled(flag)
		end
	end

	local entryPoint = actionParams.entryPoint
	local entryPoint2 = if typeof(entryPoint) == "string" then byEntryPoint[entryPoint] else nil

	if entryPoint2 == nil then
		reportInvalidParam(p, `Invalid entryPoint: {tostring(entryPoint)}`, "entryPoint") -- inferred equivalent call
		settle(false) -- inferred equivalent call
		return
	end
	local success, result = pcall(getEntryPointSurfaceConfig, entryPoint2)
	if not success then
		reportInvalidParam(p, `No surface config for entryPoint: {entryPoint2}`, "entryPoint") -- inferred equivalent call
		settle(false) -- inferred equivalent call
		return
	end

	local clientAttributes = readClientAttributes(actionParams.clientAttributes)
	if clientAttributes == nil then
		reportInvalidParam(p, "Invalid clientAttributes", "clientAttributes") -- inferred equivalent call
		settle(false) -- inferred equivalent call
		return
	end

	if getSduiApiStore().isInFlight(result.configKey) then
		return
	end

	if isPromptModalOpen(p, result.configKey) then -- inferred equivalent call
		return
	end

	local includePushPermissionClientAttributes = actionParams.includePushPermissionClientAttributes == true
	fetchAndOpen(entryPoint2, result, clientAttributes, includePushPermissionClientAttributes, p):andThen(settle)
end

return SduiFetchPromptsAction