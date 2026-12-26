local HttpService = game:GetService("HttpService")
local MessageBusService = game:GetService("MessageBusService")

local messageId = MessageBusService:GetMessageId("BuildExperience", "instanceSelectionRequest")
local messageId2 = MessageBusService:GetMessageId("BuildExperience", "instanceSelectionResult")

local function getActiveRequest()
	local last = MessageBusService:GetLast(messageId)

	if typeof(last) ~= "table" or last.active ~= true or typeof(last.requestId) ~= "string" or last.requestId == "" then
		return nil
	end
	return last
end

local function defaultDependencies()
	local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")
	return {
		canEnterCaptureMode = function()
			return not game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled")
				or ExperienceStateCaptureService:CanEnterCaptureMode()
		end,
		createRequestId = function(): string
			return HttpService:GenerateGUID(false)
		end,
		getActiveRequest = getActiveRequest,
		publishRequest = function(p)
			MessageBusService:Publish(messageId, p)
		end,
		publishResult = function(p)
			MessageBusService:Publish(messageId2, p)
		end,
		subscribeToResult = function(fn)
			return MessageBusService:Subscribe(messageId2, fn, false, false)
		end,
		subscribeToCaptureModeExit = function(callback)
			if not game:GetEngineFeature("ExperienceStateCaptureIsInBackground") then
				return nil
			end
			return ExperienceStateCaptureService:GetPropertyChangedSignal("IsInBackground"):Connect(function()
				if not ExperienceStateCaptureService.IsInBackground then
					callback()
				end
			end)
		end,
		toggleCaptureMode = function()
			ExperienceStateCaptureService:ToggleCaptureMode()
		end,
	}
end

local function beginSelection(callback, p)
	local v = p or defaultDependencies()
	if not v.canEnterCaptureMode() then
		return false
	end

	local requestId = v.createRequestId()
	local connection
	local connection2
	local function disconnect() -- 3 equivalent calls inferred from this helper
		connection:Disconnect()
		if connection2 ~= nil then
			connection2:Disconnect()
		end
	end

	connection = v.subscribeToResult(function(p)
		if typeof(p) ~= "table" or p.requestId ~= requestId then
			return
		end
		disconnect() -- inferred equivalent call
		callback(p)
	end)

	connection2 = v.subscribeToCaptureModeExit(function()
		local activeRequest = v.getActiveRequest()
		if activeRequest == nil or activeRequest.requestId ~= requestId then
			connection2:Disconnect()
			return
		end
		disconnect() -- inferred equivalent call
		v.publishRequest({
			active = false,
			requestId = requestId,
		})
		callback({
			requestId = requestId,
			status = "cancelled",
		})
	end)
	v.publishRequest({
		active = true,
		requestId = requestId,
	})

	local success = pcall(v.toggleCaptureMode)
	if not success then
		disconnect() -- inferred equivalent call
		v.publishRequest({
			active = false,
			requestId = requestId,
		})
	end
	return success
end

local function finishSelection(data, p): boolean
	local v = p or defaultDependencies()
	local activeRequest = v.getActiveRequest()
	if activeRequest == nil then
		return false
	end

	v.publishResult({
		requestId = activeRequest.requestId,
		status = data.status,
		path = data.path,
		displayName = data.displayName,
		className = data.className,
	})
	v.publishRequest({
		active = false,
		requestId = activeRequest.requestId,
	})
	v.toggleCaptureMode()
	return true
end

return {
	beginSelection = beginSelection,
	finishSelection = finishSelection,
	getActiveRequest = getActiveRequest,
}