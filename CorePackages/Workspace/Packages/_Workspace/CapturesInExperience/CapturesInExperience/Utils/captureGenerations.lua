local parent = script.Parent.Parent

local Constants = require(parent.Constants)

local count = 0
local latestScreenshot

local v

local list = {}
local list2 = {}

local function dropLapsed(list)
	while #list > 0 and os.clock() - list[1].expectedAt > Constants.CaptureSaveTimeout do
		table.remove(list, 1)
	end
end

local function expectSave(list, captureGeneration: number?) -- 2 equivalent calls inferred from this helper
	dropLapsed(list)
	table.insert(list, {
		captureGeneration = captureGeneration,
		expectedAt = os.clock(),
	})
end

local CaptureGenerations = {}

function CaptureGenerations.startScreenshot()
	count += 1
	latestScreenshot = count
	expectSave(list, count) -- inferred equivalent call
	return count
end
function CaptureGenerations.getLatestScreenshot()
	return latestScreenshot
end
function CaptureGenerations.startRecording()
	count += 1
	v = count
	return count
end

function CaptureGenerations.endRecording()
	local captureGeneration = v
	v = nil
	expectSave(list2, captureGeneration) -- inferred equivalent call
	return captureGeneration
end
function CaptureGenerations.takeExpectedSave(flag: boolean)
	local list3 = if flag then list2 else list
	dropLapsed(list3)
	local v = table.remove(list3, 1)
	return if v then v.captureGeneration else nil
end

return CaptureGenerations