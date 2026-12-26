local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local GetBuildPromptChipsStore = require(BuildExperience.Stores.GetBuildPromptChipsStore)
local promptChipsStatus = require(BuildExperience.Stores.GetBuildPromptChipsStore.promptChipsStatus)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local FIntBuildPromptChipEditDebounceMs = require(BuildExperience.Flags.FIntBuildPromptChipEditDebounceMs)

local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)

local FFlagBuildExperienceFTUXChipExhaustedTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipExhaustedTelemetry)
local FFlagBuildFTUXChipInfiniteScroll = require(BuildExperience.Flags.FFlagBuildFTUXChipInfiniteScroll)

local PROMPT_CHIPS_STATUS = promptChipsStatus.PROMPT_CHIPS_STATUS
local duration = FIntBuildPromptChipEditDebounceMs / 1000
local function getChipClickParameters(data, prompt: string, selectedChip)
	local chips = data.getChips()
	local index = table.find(chips, selectedChip)
	return {
		chipText = selectedChip.value,
		index = if index ~= nil then tostring(index) else nil,
		chipCount = tostring(#chips),
		hasPrompt = tostring(string.find(prompt, "%S") ~= nil),
	}
end

local function createChipLoadCallback(telemetryGranularity, flag: boolean) -- 2 equivalent calls inferred from this helper
	local startTime = os.clock()
	return function(succeeded)
		local elapsedMs = math.max(0, math.round((os.clock() - startTime) * 1000))
		sendBuildExperienceEvent("CHIP_LOAD", telemetryGranularity, {
			elapsedMs = tostring(elapsedMs),
			succeeded = tostring(succeeded),
			isContinuation = if FFlagBuildFTUXChipInfiniteScroll then tostring(flag) else nil,
		})
	end
end

local function useBuildPromptChipRequests(data, data2)
	local isActive = data2.isActive
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(isActive)
	local telemetryGranularity = data2.telemetryGranularity

	local callback = React.useCallback(
		function(p, callback)
			if FFlagBuildFTUXChipInfiniteScroll then
				data.requestChips(p, callback, createChipLoadCallback(telemetryGranularity, false)) -- inferred equivalent call
			else
				local startTime = os.clock()
				data.requestChips(p, callback, function(succeeded)
					local elapsedMs = math.max(0, math.round((os.clock() - startTime) * 1000))
					sendBuildExperienceEvent("CHIP_LOAD", telemetryGranularity, {
						elapsedMs = tostring(elapsedMs),
						succeeded = tostring(succeeded),
					})
				end)
			end
		end,
		{ data, telemetryGranularity }
	)

	local fn = if FFlagBuildFTUXChipInfiniteScroll
		then React.useCallback(function(callback)
			local chipLoadCallback = createChipLoadCallback(telemetryGranularity, true) -- inferred equivalent call
			data.requestNextPage(function(p)
				chipLoadCallback(p)
				callback(p)
			end)
		end, { data, telemetryGranularity })
		else nil

	local callback2 = React.useCallback(function()
		local current = ref.current
		if current ~= nil then
			task.cancel(current)
			ref.current = nil
		end
	end, {})

	React.useEffect(function()
		if isActive then
			ref5.current = true
			return
		end

		callback2()
		ref2.current = nil
		ref3.current = nil
		ref4.current = nil

		if ref5.current then
			ref5.current = false
			data.reset()
		end
	end, { data, isActive, callback2 })

	React.useEffect(
		function()
			if not isActive then
				return
			end

			if ref4.current ~= nil and ref4.current ~= data2.sessionKey then
				callback2()
				ref2.current = nil
				ref3.current = nil
				data.reset()
			end
			ref4.current = data2.sessionKey

			if not data2.shouldRequestInitialChips then
				return
			end

			if ref3.current == data2.sessionKey then
				return
			end

			callback2()
			ref3.current = data2.sessionKey
			ref2.current = ""
			callback({ prompt = "" })
		end,
		{
			data,
			isActive,
			data2.sessionKey,
			data2.shouldRequestInitialChips,
			callback2,
			callback,
		}
	)

	React.useEffect(function()
		return function()
			callback2()
			ref2.current = nil
			ref3.current = nil
			ref4.current = nil
			ref5.current = false
			data.reset()
		end
	end, { data, callback2 })

	local requestChipsForEdit = React.useCallback(function(text: string)
		if not isActive then
			return
		end

		callback2()

		local current = string.match(text, "^%s*(.-)%s*$") or ""

		if current == ref2.current then
			local status = data.getStatus()
			if status ~= PROMPT_CHIPS_STATUS.Idle and status ~= PROMPT_CHIPS_STATUS.Failed then
				return
			end
		end

		ref.current = task.delay(duration, function()
			ref.current = nil
			ref2.current = current

			sendBuildExperienceEvent("CHIP_PROMPT_EDIT", telemetryGranularity)
			callback({ prompt = current })
		end)
	end, { data, isActive, callback2, callback, telemetryGranularity })

	local requestChipsForSelection = React.useCallback(
		function(prompt: string, selectedChip, callback3)
			if not isActive then
				return
			end

			callback2()
			ref2.current = nil
			sendBuildExperienceEvent(
				"CHIP_CLICK",
				telemetryGranularity,
				if FFlagBuildExperienceEventContextTelemetry then getChipClickParameters(data, prompt, selectedChip) else nil
			)

			callback({
				prompt = prompt,
				selectedChip = selectedChip,
			}, callback3)
		end,
		{
			isActive,
			callback2,
			callback,
			telemetryGranularity,
			if FFlagBuildExperienceEventContextTelemetry then data else nil,
		}
	)

	local onChipExhausted = if FFlagBuildExperienceFTUXChipExhaustedTelemetry or FFlagBuildFTUXChipInfiniteScroll
		then React.useCallback(function(callback)
			if isActive then
				if FFlagBuildExperienceFTUXChipExhaustedTelemetry then
					sendBuildExperienceEvent("CHIP_EXHAUSTED", telemetryGranularity)
				end
				if FFlagBuildFTUXChipInfiniteScroll and fn ~= nil then
					fn(callback)
				end
			end
		end, { isActive, telemetryGranularity, fn })
		else nil

	return {
		requestChipsForEdit = requestChipsForEdit,
		requestChipsForSelection = requestChipsForSelection,
		onChipExhausted = onChipExhausted,
	}
end

return useBuildPromptChipRequests