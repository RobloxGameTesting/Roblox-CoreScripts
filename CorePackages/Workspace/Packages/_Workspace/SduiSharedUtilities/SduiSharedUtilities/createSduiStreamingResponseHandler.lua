local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")

local SduiStreamingResponseUtils = require(SduiSharedUtilities.SduiStreamingResponseUtils)

local function createSduiStreamingResponseHandler(data)
	local count = 0
	local foundResult
	local value
	local text = ""

	local function processExtractedFrames(items)
		for _, item in items do
			local success, result = data.processFrame(item)
			if success then
				count += 1
				foundResult = result
			else
				value = result
				return
			end
		end
	end

	local function extractAndProcessFrames(text2: string) -- 2 equivalent calls inferred from this helper
		local success, result, v = pcall(SduiStreamingResponseUtils.extractFrames, text2)
		if not success then
			value = result
			return
		end

		text = v
		processExtractedFrames(result)
	end

	local function handleChunk(p: string)
		data.loadTimer.logUiStreamChunkReceived()

		if #p == 0 or value ~= nil then
			return
		end

		text ..= p
		extractAndProcessFrames(text) -- inferred equivalent call
	end

	local function finalize(p)
		if count == 0 and not SduiStreamingResponseUtils.isEmptyResponseBody(p) then
			local v = if typeof(p) == "buffer" then buffer.tostring(p) else p
			if typeof(v) == "string" and #v > 0 then
				text = v
				extractAndProcessFrames(text) -- inferred equivalent call
			end
		end

		if value ~= nil then
			return { ok = false, value = value }
		end

		if #text > 0 then
			return {
				ok = false,
				value = `Streaming response for {data.configKey} ended with {#text} undecoded bytes remaining`,
			}
		end

		if count > 0 then
			return { ok = true, value = foundResult }
		end

		return {
			ok = false,
			value = `Streaming request for {data.configKey} completed without receiving data`,
		}
	end

	return {
		handleChunk = handleChunk,
		finalize = finalize,
	}
end

return createSduiStreamingResponseHandler