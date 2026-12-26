-- 29 of 29 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)
local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local console = require(Packages.Shared).console

local ReactFiberSchedulerPriorities = require(script.Parent["ReactFiberSchedulerPriorities.roblox"])

local SafeFlags = require(Packages.SafeFlags)
local GetFFlagReactInlineMergeLanes = SafeFlags.createGetFFlag("ReactInlineMergeLanes")
local FFlagReactInlineMergeLanes = GetFFlagReactInlineMergeLanes()

local invariant = require(Packages.Shared).invariant

local ImmediateSchedulerPriority = ReactFiberSchedulerPriorities.ImmediatePriority
local UserBlockingSchedulerPriority = ReactFiberSchedulerPriorities.UserBlockingPriority
local NormalSchedulerPriority = ReactFiberSchedulerPriorities.NormalPriority
local LowSchedulerPriority = ReactFiberSchedulerPriorities.LowPriority
local IdleSchedulerPriority = ReactFiberSchedulerPriorities.IdlePriority
local NoSchedulerPriority = ReactFiberSchedulerPriorities.NoPriority

local exports = {}

exports.SyncLanePriority = 15

exports.SyncBatchedLanePriority = 14

exports.InputDiscreteLanePriority = 12

exports.InputContinuousLanePriority = 10

exports.DefaultLanePriority = 8

exports.TransitionPriority = 6

exports.NoLanePriority = 0

exports.NoLanes = 0

exports.NoLane = 0

exports.SyncLane = 1

exports.SyncBatchedLane = 2

exports.InputDiscreteHydrationLane = 4

exports.DefaultHydrationLane = 256

exports.DefaultLanes = 3584

exports.RetryLanes = 62914560

exports.SomeRetryLane = 33554432

exports.SelectiveHydrationLane = 67108864

exports.IdleHydrationLane = 134217728

exports.OffscreenLane = 1073741824

exports.NoTimestamp = -1

local currentUpdateLanePriority = exports.NoLanePriority

function exports.getCurrentUpdateLanePriority()
	return currentUpdateLanePriority
end

function exports.setCurrentUpdateLanePriority(currentUpdateLanePriority2)
	currentUpdateLanePriority = currentUpdateLanePriority2
end

local return_highestLanePriority = exports.DefaultLanePriority

local function getHighestPriorityLanes(lanes)
	if bit32.band(1, lanes) ~= 0 then
		return_highestLanePriority = 15
		return 1
	end
	if bit32.band(2, lanes) ~= 0 then
		return_highestLanePriority = 14
		return 2
	end
	if bit32.band(4, lanes) ~= 0 then
		return_highestLanePriority = 13
		return 4
	end
	local inputDiscreteLanes = bit32.band(24, lanes)
	if inputDiscreteLanes ~= 0 then
		return_highestLanePriority = 12
		return inputDiscreteLanes
	end
	if bit32.band(lanes, 32) ~= 0 then
		return_highestLanePriority = 11
		return 32
	end
	local inputContinuousLanes = bit32.band(192, lanes)
	if inputContinuousLanes ~= 0 then
		return_highestLanePriority = 10
		return inputContinuousLanes
	end
	if bit32.band(lanes, 256) ~= 0 then
		return_highestLanePriority = 9
		return 256
	end
	local defaultLanes = bit32.band(3584, lanes)
	if defaultLanes ~= 0 then
		return_highestLanePriority = 8
		return defaultLanes
	end
	if bit32.band(lanes, 4096) ~= 0 then
		return_highestLanePriority = 7
		return 4096
	end
	local transitionLanes = bit32.band(0x3FE000, lanes)
	if transitionLanes ~= 0 then
		return_highestLanePriority = 6
		return transitionLanes
	end
	local retryLanes = bit32.band(0x3C00000, lanes)
	if retryLanes ~= 0 then
		return_highestLanePriority = 5
		return retryLanes
	end
	if bit32.band(lanes, 0x4000000) ~= 0 then
		return_highestLanePriority = 4
		return 67108864
	end
	if bit32.band(lanes, 0x8000000) ~= 0 then
		return_highestLanePriority = 3
		return 134217728
	end
	local idleLanes = bit32.band(0x30000000, lanes)
	if idleLanes ~= 0 then
		return_highestLanePriority = 2
		return idleLanes
	end
	if bit32.band(0x40000000, lanes) ~= 0 then
		return_highestLanePriority = 1
		return 1073741824
	end
	if ReactGlobals.__DEV__ then
		console.error("Should have found matching lanes. This is a bug in React.")
	end

	return_highestLanePriority = 8
	return lanes
end

function exports.schedulerPriorityToLanePriority(schedulerPriorityLevel): number
	if schedulerPriorityLevel == ImmediateSchedulerPriority then
		return 15
	elseif schedulerPriorityLevel == UserBlockingSchedulerPriority then
		return 10
	elseif schedulerPriorityLevel == NormalSchedulerPriority or schedulerPriorityLevel == LowSchedulerPriority then
		return 8
	elseif schedulerPriorityLevel == IdleSchedulerPriority then
		return 2
	end
	return 0
end

function exports.lanePriorityToSchedulerPriority(lanePriority)
	if lanePriority == 15 or lanePriority == 14 then
		return ImmediateSchedulerPriority
	elseif lanePriority == 13 or lanePriority == 12 or lanePriority == 11 or lanePriority == 10 then
		return UserBlockingSchedulerPriority
	elseif
		lanePriority == 9
		or lanePriority == 8
		or lanePriority == 7
		or lanePriority == 6
		or lanePriority == 4
		or lanePriority == 5
	then
		return NormalSchedulerPriority
	elseif lanePriority == 3 or lanePriority == 2 or lanePriority == 1 then
		return IdleSchedulerPriority
	elseif lanePriority == 0 then
		return NoSchedulerPriority
	end
	invariant(
		false,
		"Invalid update priority: %s. This is a bug in React.",
		lanePriority
	)

	error("unreachable")
end

local pickArbitraryLaneIndex, getLowestPriorityLane

function exports.getNextLanes(root, wipLanes)
	local pendingLanes = root.pendingLanes
	if pendingLanes == 0 then
		return_highestLanePriority = 0
		return 0
	end

	local nextLanes = 0
	local nextLanePriority = 0

	local expiredLanes = root.expiredLanes
	local suspendedLanes = root.suspendedLanes
	local pingedLanes = root.pingedLanes

	if expiredLanes ~= 0 then
		nextLanes = expiredLanes
		return_highestLanePriority = 15
		nextLanePriority = 15
	else
		local nonIdlePendingLanes = bit32.band(pendingLanes, 0x7FFFFFF)
		if nonIdlePendingLanes ~= 0 then
			local nonIdleUnblockedLanes = bit32.band(nonIdlePendingLanes, bit32.bnot(suspendedLanes))
			if nonIdleUnblockedLanes ~= 0 then
				nextLanes = getHighestPriorityLanes(nonIdleUnblockedLanes)
				nextLanePriority = return_highestLanePriority
			else
				local nonIdlePingedLanes = bit32.band(nonIdlePendingLanes, pingedLanes)
				if nonIdlePingedLanes ~= 0 then
					nextLanes = getHighestPriorityLanes(nonIdlePingedLanes)
					nextLanePriority = return_highestLanePriority
				end
			end
		else
			local unblockedLanes = bit32.band(pendingLanes, bit32.bnot(suspendedLanes))
			if unblockedLanes ~= 0 then
				nextLanes = getHighestPriorityLanes(unblockedLanes)
				nextLanePriority = return_highestLanePriority
			elseif pingedLanes ~= 0 then
				nextLanes = getHighestPriorityLanes(pingedLanes)
				nextLanePriority = return_highestLanePriority
			end
		end
	end

	if nextLanes == 0 then
		return 0
	end

	nextLanes = bit32.band(pendingLanes, bit32.lshift(getLowestPriorityLane(nextLanes), 1) - 1)

	if wipLanes ~= 0 and wipLanes ~= nextLanes and bit32.band(wipLanes, suspendedLanes) == 0 then
		getHighestPriorityLanes(wipLanes)

		if nextLanePriority <= return_highestLanePriority then
			return wipLanes
		end
		return_highestLanePriority = nextLanePriority
	end

	local entangledLanes = root.entangledLanes
	if entangledLanes ~= 0 then
		local entanglements = root.entanglements
		local lanes = bit32.band(nextLanes, entangledLanes)
		while lanes > 0 do
			local index = pickArbitraryLaneIndex(lanes)
			local lane = bit32.lshift(1, index)

			nextLanes = bit32.bor(nextLanes, entanglements[index])

			lanes = bit32.band(lanes, bit32.bnot(lane))
		end
	end

	return nextLanes
end

function exports.getMostRecentEventTime(root, lanes)
	local eventTimes = root.eventTimes

	local mostRecentEventTime = -1
	while lanes > 0 do
		local index = pickArbitraryLaneIndex(lanes)
		local lane = bit32.lshift(1, index)

		local eventTime = eventTimes[index]
		if eventTime > mostRecentEventTime then
			mostRecentEventTime = eventTime
		end

		lanes = bit32.band(lanes, bit32.bnot(lane))
	end

	return mostRecentEventTime
end

local function computeExpirationTime(lane, currentTime: number): number -- 1 equivalent call inferred from this helper
	getHighestPriorityLanes(lane)
	local priority = return_highestLanePriority
	if priority >= 10 then
		return currentTime + 250
	elseif priority >= 6 then
		return currentTime + 5000
	end

	return -1
end

exports.computeExpirationTime = computeExpirationTime

function exports.markStarvedLanesAsExpired(root, currentTime: number)
	local pendingLanes = root.pendingLanes
	local suspendedLanes = root.suspendedLanes
	local pingedLanes = root.pingedLanes
	local expirationTimes = root.expirationTimes

	local lanes = pendingLanes
	while lanes > 0 do
		local index = pickArbitraryLaneIndex(lanes)
		local lane = bit32.lshift(1, index)

		local expirationTime = expirationTimes[index]
		if expirationTime == -1 then
			if bit32.band(lane, suspendedLanes) == 0 or bit32.band(lane, pingedLanes) ~= 0 then
				expirationTimes[index] = computeExpirationTime(lane, currentTime) -- inferred equivalent call
			end
		elseif expirationTime <= currentTime then
			root.expiredLanes = bit32.bor(root.expiredLanes, lane)
		end

		lanes = bit32.band(lanes, bit32.bnot(lane))
	end
end

function exports.getHighestPriorityPendingLanes(p)
	return getHighestPriorityLanes(p.pendingLanes)
end

function exports.getLanesToRetrySynchronouslyOnError(root): number
	local everythingButOffscreen = bit32.band(root.pendingLanes, 0xBFFFFFFF)
	if everythingButOffscreen ~= 0 then
		return everythingButOffscreen
	end
	if bit32.band(everythingButOffscreen, 0x40000000) ~= 0 then
		return 1073741824
	end
	return 0
end

function exports.returnNextLanesPriority()
	return return_highestLanePriority
end

function exports.includesNonIdleWork(p: number): boolean
	return bit32.band(p, 0x7FFFFFF) ~= 0
end

function exports.includesOnlyRetries(p: number): boolean
	return bit32.band(p, 0x3C00000) == p
end

function exports.includesOnlyTransitions(p: number): boolean
	return bit32.band(p, 0x3FE000) == p
end

local pickArbitraryLane

local function findUpdateLane(lanePriority, wipLanes)
	if lanePriority ~= 0 then
		if lanePriority == 15 then
			return 1
		elseif lanePriority == 14 then
			return 2
		elseif lanePriority == 12 then
			local lane = pickArbitraryLane(bit32.band(24, bit32.bnot(wipLanes)))
			if lane == 0 then
				return findUpdateLane(10, wipLanes)
			end
			return lane
		elseif lanePriority == 10 then
			local lane = pickArbitraryLane(bit32.band(192, bit32.bnot(wipLanes)))
			if lane == 0 then
				return findUpdateLane(8, wipLanes)
			end
			return lane
		elseif lanePriority == 8 then
			local lane = pickArbitraryLane(bit32.band(3584, bit32.bnot(wipLanes)))
			if lane == 0 then
				lane = pickArbitraryLane(bit32.band(0x3FE000, bit32.bnot(wipLanes)))
				if lane == 0 then
					lane = pickArbitraryLane(3584)
				end
			end

			return lane
		elseif lanePriority ~= 6 and lanePriority ~= 5 and lanePriority == 2 then
			local lane = pickArbitraryLane(bit32.band(0x30000000, bit32.bnot(wipLanes)))
			if lane == 0 then
				lane = pickArbitraryLane(805306368)
			end
			return lane
		end
	end

	invariant(false, "Invalid update priority: %s. This is a bug in React.", lanePriority)

	error("unreachable")
end
exports.findUpdateLane = findUpdateLane

function exports.findTransitionLane(wipLanes, pendingLanes)
	local lane = pickArbitraryLane(bit32.band(0x3FE000, bit32.bnot(pendingLanes)))
	if lane == 0 then
		lane = pickArbitraryLane(bit32.band(0x3FE000, bit32.bnot(wipLanes)))
		if lane == 0 then
			lane = pickArbitraryLane(4186112)
		end
	end

	return lane
end

function exports.findRetryLane(wipLanes)
	local lane = pickArbitraryLane(bit32.band(0x3C00000, bit32.bnot(wipLanes)))
	if lane == 0 then
		lane = pickArbitraryLane(62914560)
	end
	return lane
end

local function getHighestPriorityLane(p: number): number -- 1 equivalent call inferred from this helper
	return bit32.band(p, -p)
end

function getLowestPriorityLane(lanes): number
	local index = 31 - bit32.countlz(lanes)
	if index < 0 then
		return 0
	end
	return bit32.lshift(1, index)
end

local function getEqualOrHigherPriorityLanes(lanes): number
	return bit32.lshift(getLowestPriorityLane(lanes), 1) - 1
end

function pickArbitraryLane(p)
	return getHighestPriorityLane(p) -- inferred equivalent call
end

exports.pickArbitraryLane = pickArbitraryLane

function pickArbitraryLaneIndex(lanes): number
	return 31 - bit32.countlz(lanes)
end

function exports.includesSomeLane(a, b): boolean
	return bit32.band(a, b) ~= 0
end

function exports.isSubsetOfLanes(set, subset): boolean
	return bit32.band(set, subset) == subset
end

local function mergeLanes(a, b): number
	return bit32.bor(a, b)
end

exports.mergeLanes = if FFlagReactInlineMergeLanes then bit32.bor else mergeLanes

function exports.removeLanes(set, subset): number
	return bit32.band(set, bit32.bnot(subset))
end

function exports.laneToLanes(p)
	return p
end

function exports.higherPriorityLane(a, b)
	if a ~= 0 and b ~= 0 then
		if a < b then
			return a
		end
		return b
	end
	if a ~= 0 then
		return a
	end
	return b
end

function exports.higherLanePriority(a, b)
	if a ~= 0 and a > b then
		return a
	end
	return b
end

function exports.createLaneMap(initial)
	return {
		[0] = initial,
		[1] = initial,
		[2] = initial,
		[3] = initial,
		[4] = initial,
		[5] = initial,
		[6] = initial,
		[7] = initial,
		[8] = initial,
		[9] = initial,
		[10] = initial,
		[11] = initial,
		[12] = initial,
		[13] = initial,
		[14] = initial,
		[15] = initial,
		[16] = initial,
		[17] = initial,
		[18] = initial,
		[19] = initial,
		[20] = initial,
		[21] = initial,
		[22] = initial,
		[23] = initial,
		[24] = initial,
		[25] = initial,
		[26] = initial,
		[27] = initial,
		[28] = initial,
		[29] = initial,
		[30] = initial,
		[31] = initial,
	}
end

function exports.markRootUpdated(root, updateLane, eventTime: number)
	root.pendingLanes = bit32.bor(root.pendingLanes, updateLane)

	local higherPriorityLanes = updateLane - 1

	root.suspendedLanes = bit32.band(root.suspendedLanes, higherPriorityLanes)
	root.pingedLanes = bit32.band(root.pingedLanes, higherPriorityLanes)

	local eventTimes = root.eventTimes

	local index = 31 - bit32.countlz(updateLane)

	eventTimes[index] = eventTime
end

function exports.markRootSuspended(root, suspendedLanes)
	root.suspendedLanes = bit32.bor(root.suspendedLanes, suspendedLanes)
	root.pingedLanes = bit32.band(root.pingedLanes, bit32.bnot(suspendedLanes))

	local expirationTimes = root.expirationTimes
	local lanes = suspendedLanes
	while lanes > 0 do
		local index = pickArbitraryLaneIndex(lanes)
		local lane = bit32.lshift(1, index)

		expirationTimes[index] = -1

		lanes = bit32.band(lanes, bit32.bnot(lane))
	end
end

function exports.markRootPinged(root, pingedLanes, eventTime: number)
	root.pingedLanes = bit32.bor(root.pingedLanes, bit32.band(root.suspendedLanes, pingedLanes))
end

function exports.markRootExpired(root, expiredLanes)
	root.expiredLanes = bit32.bor(root.expiredLanes, bit32.band(expiredLanes, root.pendingLanes))
end

function exports.markDiscreteUpdatesExpired(root)
	root.expiredLanes = bit32.bor(root.expiredLanes, bit32.band(24, root.pendingLanes))
end

function exports.hasDiscreteLanes(p: number): boolean
	return bit32.band(p, 24) ~= 0
end

function exports.markRootMutableRead(root, updateLane)
	root.mutableReadLanes = bit32.bor(root.mutableReadLanes, bit32.band(updateLane, root.pendingLanes))
end

function exports.markRootFinished(root, remainingLanes)
	local noLongerPendingLanes = bit32.band(root.pendingLanes, bit32.bnot(remainingLanes))

	root.pendingLanes = remainingLanes

	root.suspendedLanes = 0
	root.pingedLanes = 0

	root.expiredLanes = bit32.band(root.expiredLanes, remainingLanes)
	root.mutableReadLanes = bit32.band(root.mutableReadLanes, remainingLanes)

	root.entangledLanes = bit32.band(root.entangledLanes, remainingLanes)

	local entanglements = root.entanglements
	local eventTimes = root.eventTimes
	local expirationTimes = root.expirationTimes

	local lanes = noLongerPendingLanes
	while lanes > 0 do
		local index = pickArbitraryLaneIndex(lanes)
		local lane = bit32.lshift(1, index)

		entanglements[index] = 0
		eventTimes[index] = -1
		expirationTimes[index] = -1

		lanes = bit32.band(lanes, bit32.bnot(lane))
	end
end

function exports.markRootEntangled(root, entangledLanes)
	root.entangledLanes = bit32.bor(root.entangledLanes, entangledLanes)

	local entanglements = root.entanglements
	local lanes = entangledLanes
	while lanes > 0 do
		local index = pickArbitraryLaneIndex(lanes)
		local lane = bit32.lshift(1, index)

		entanglements[index] = bit32.bor(entanglements[index], entangledLanes)

		lanes = bit32.band(lanes, bit32.bnot(lane))
	end
end

function exports.getBumpedLaneForHydration(root, renderLanes)
	getHighestPriorityLanes(renderLanes)
	local highestLanePriority = return_highestLanePriority

	local lane

	if highestLanePriority == 15 or highestLanePriority == 14 then
		lane = 0
	elseif highestLanePriority == 13 or highestLanePriority == 12 then
		lane = 4
	elseif highestLanePriority == 11 or highestLanePriority == 10 then
		lane = 32
	elseif highestLanePriority == 9 or highestLanePriority == 8 then
		lane = 256
	elseif highestLanePriority == 7 or highestLanePriority == 6 or highestLanePriority == 5 then
		lane = 4096
	elseif highestLanePriority == 4 then
		lane = 67108864
	elseif highestLanePriority == 3 or highestLanePriority == 2 then
		lane = 134217728
	elseif highestLanePriority == 1 or highestLanePriority == 0 then
		lane = 0
	else
		invariant(false, "Invalid lane: %s. This is a bug in React.", tostring(lane))
	end

	if bit32.band(lane, bit32.bor(root.suspendedLanes, renderLanes)) ~= 0 then
		return 0
	end

	return lane
end

return exports