local yieldInterval = game:DefineFastInt("LuaAppSchedulerYieldInterval", -1)
local defineFastInt = game:DefineFastInt("LuaAppSchedulerDeferredWork", -1)
local defineFastInt2 = game:DefineFastInt("LuaAppSchedulerHeartbeatFrameMarker", -1)
local defineFastInt3 = game:DefineFastInt("LuaAppSchedulerTargetMsByHeartbeatDelta", -1)
local numberOfLookbackFrames = game:DefineFastInt("LuaAppSchedulerNumberOfLookbackFrames", -1)
local defineFastInt4 = game:DefineFastInt("LuaAppSchedulerLookbackUseRingBuffer", -1)
local desiredFrameRate = game:DefineFastInt("LuaAppSchedulerDesiredFrameRate", -1)
local minimumFrameRate = game:DefineFastInt("LuaAppSchedulerMinimumFrameRate", -1)

local yieldInterval2 = game:DefineFastInt("LuaInExpSchedulerYieldInterval", -1)
local defineFastInt5 = game:DefineFastInt("LuaInExpSchedulerDeferredWork", -1)
local defineFastInt6 = game:DefineFastInt("LuaInExpSchedulerHeartbeatFrameMarker", -1)

local defineFastInt7 = game:DefineFastInt("LuaInExpSchedulerTargetMsByHeartbeatDelta", -1)
local numberOfLookbackFrames2 = game:DefineFastInt("LuaInExpSchedulerNumberOfLookbackFrames", -1)
local defineFastInt8 = game:DefineFastInt("LuaInExpSchedulerLookbackUseRingBuffer", -1)
local desiredFrameRate2 = game:DefineFastInt("LuaInExpSchedulerDesiredFrameRate", -1)
local minimumFrameRate2 = game:DefineFastInt("LuaInExpSchedulerMinimumFrameRate", -1)

local function buildFlags(
	yieldInterval: number,
	defineFastInt: number,
	defineFastInt9: number,
	defineFastInt10: number,
	numberOfLookbackFrames: number,
	defineFastInt11: number,
	desiredFrameRate: number,
	minimumFrameRate: number
)
	local v = {}
	local flag = false

	if yieldInterval ~= -1 then
		v.yieldInterval = yieldInterval
		flag = true
	end
	if defineFastInt ~= -1 then
		v.deferredWork = defineFastInt == 1
		flag = true
	end
	if defineFastInt9 ~= -1 then
		v.heartbeatFrameMarker = defineFastInt9 == 1
		flag = true
	end
	if defineFastInt10 ~= -1 then
		v.targetMsByHeartbeatDelta = defineFastInt10 == 1
		flag = true
	end
	if numberOfLookbackFrames ~= -1 then
		v.numberOfLookbackFrames = numberOfLookbackFrames
		flag = true
	end
	if defineFastInt11 ~= -1 then
		v.lookbackUseRingBuffer = defineFastInt11 == 1
		flag = true
	end
	if desiredFrameRate ~= -1 then
		v.desiredFrameRate = desiredFrameRate
		flag = true
	end
	if minimumFrameRate ~= -1 then
		v.minimumFrameRate = minimumFrameRate
		flag = true
	end

	return if flag then v else nil
end

local GetSchedulerFlagOverrides = {}

function GetSchedulerFlagOverrides.getApp()
	return buildFlags(
		yieldInterval,
		defineFastInt,
		defineFastInt2,
		defineFastInt3,
		numberOfLookbackFrames,
		defineFastInt4,
		desiredFrameRate,
		minimumFrameRate
	)
end

function GetSchedulerFlagOverrides.getInExp()
	return buildFlags(
		yieldInterval2,
		defineFastInt5,
		defineFastInt6,
		defineFastInt7,
		numberOfLookbackFrames2,
		defineFastInt8,
		desiredFrameRate2,
		minimumFrameRate2
	)
end

return GetSchedulerFlagOverrides