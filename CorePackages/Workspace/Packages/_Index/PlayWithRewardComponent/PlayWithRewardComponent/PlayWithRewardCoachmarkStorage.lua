local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local PlayWithRewardComponent = script:FindFirstAncestor("PlayWithRewardComponent")
local parent = PlayWithRewardComponent.Parent
local SharedFlags = require(parent.SharedFlags)
local t = require(parent.t)

local FFlagPlayWithRewardCoachmarkOverlayFix = SharedFlags.FFlagPlayWithRewardCoachmarkOverlayFix
local defineFastFlag = game:DefineFastFlag("PlayWithRewardCoachmarkWindowResets", false)
local defineFastInt = game:DefineFastInt("PlayWithRewardCoachmarkMaxImpressions", 3)
local defineFastInt2 = game:DefineFastInt("PlayWithRewardCoachmarkMaxImpressions2", 3)
local defineFastInt3 = game:DefineFastInt("PlayWithRewardCoachmarkWindowDays", 30)
local playWithRewardCoachmarkStorageKey = game:GetEngineFeature("PlayWithRewardCoachmarkStorageKey")

local v = defineFastInt3 * 86400

local interface = t.interface({
	windowStartTime = t.number,
	impressionCount = t.number,
	isDismissed = t.boolean,
})

local function getDefaultState() -- 1 equivalent call inferred from this helper
	return { windowStartTime = 0, impressionCount = 0, isDismissed = false }
end

local function parseState(state) -- 1 equivalent call inferred from this helper
	local result = interface(state)
	if not result then
		return getDefaultState() -- inferred equivalent call
	end

	return state
end

local function readStateLookup()
	if not playWithRewardCoachmarkStorageKey then
		return nil
	end

	local success, result = pcall(function()
		return AppStorageService:GetItem("PlayWithRewardCoachmark")
	end)
	if not success or type(result) ~= "string" then
		return nil
	end

	if result == "" then
		return {}
	end

	local success2, result2 = pcall(function()
		return HttpService:JSONDecode(result)
	end)
	if not success2 or type(result2) ~= "table" then
		return {}
	end

	return result2
end

local function writeStateLookup(stateLookup)
	local success, result = pcall(function()
		return HttpService:JSONEncode(stateLookup)
	end)
	if not success or type(result) ~= "string" then
		return false
	end

	local success2 = pcall(function()
		AppStorageService:SetItem("PlayWithRewardCoachmark", result)
		AppStorageService:Flush()
	end)
	return success2
end

local function mutateStateLookup(p: number, callback) -- 2 equivalent calls inferred from this helper
	local stateLookup = readStateLookup()
	if stateLookup == nil then
		return false
	end

	local text = tostring(p)
	local result = callback(parseState(stateLookup[text])) -- inferred equivalent call
	if result == nil then
		return false
	end

	stateLookup[text] = result
	return writeStateLookup(stateLookup)
end

local function hasWindowExpired(state, now: number): boolean -- 1 equivalent call inferred from this helper
	return state.windowStartTime > 0 and now - state.windowStartTime >= v
end

local PlayWithRewardCoachmarkStorage = {}

function PlayWithRewardCoachmarkStorage.consumeImpressionIfEligible(p: number)
	local defineFastInt4 = if FFlagPlayWithRewardCoachmarkOverlayFix then defineFastInt2 else defineFastInt
	if not playWithRewardCoachmarkStorageKey or defineFastInt4 <= 0 or v <= 0 then
		return false
	end

	local now = os.time()
	local v2 = {
		windowStartTime = now,
		impressionCount = 1,
		isDismissed = false,
	}

	return mutateStateLookup(p, function(state) -- inferred equivalent call
		if state.windowStartTime == 0 then
			return v2
		end

		if hasWindowExpired(state, now) then -- inferred equivalent call
			return if defineFastFlag then v2 else nil
		end

		if state.isDismissed or state.impressionCount >= defineFastInt4 then
			return nil
		end

		state.impressionCount += 1
		return state
	end)
end

function PlayWithRewardCoachmarkStorage.dismissCurrentWindow(p: number)
	mutateStateLookup(p, function(state) -- inferred equivalent call
		if state.windowStartTime == 0 or state.isDismissed then
			return nil
		end

		state.isDismissed = true
		return state
	end)
end

return PlayWithRewardCoachmarkStorage